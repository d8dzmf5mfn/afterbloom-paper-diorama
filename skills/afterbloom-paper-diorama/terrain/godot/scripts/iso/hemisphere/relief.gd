extends RefCounted

## Render each complete lot once into a private page. Only the map viewport
## excludes the originals. The city's shadows, water and sort order stay live.
const ReliefShader := preload("res://shaders/iso/hemisphere/relief.gdshader")
const SIDE := 2048
const LIFTED := 1 << 17
enum Kind { HOUSE, TOWER, RUIN, PIER, STATION, SPAN, TRAIN, AIR, TREE }

var stage: SubViewport
var camera: Camera3D
var materials: Array[ShaderMaterial] = []
var _tile := PlaneMesh.new()
var _tree := PlaneMesh.new()
var _paint: SubViewport
var _next := Vector2i.ONE
var _line_height := 0
var _masks := {}
var _moving: Array[Dictionary] = []
var _stamp: Array
var _trees := {}

func _page() -> void:
	_next = Vector2i.ONE
	_line_height = 0
	_paint = SubViewport.new()
	_paint.world_2d = World2D.new()
	_paint.disable_3d = true
	_paint.size = Vector2i(SIDE, SIDE)
	_paint.transparent_bg = true
	_paint.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_paint.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	stage.add_child(_paint)
	var ink := ShaderMaterial.new()
	ink.shader = ReliefShader
	ink.set_shader_parameter("paint", _paint.get_texture())
	materials.append(ink)

func _exclude(node: CanvasItem) -> void:
	if not _masks.has(node):
		_masks[node] = node.visibility_layer
		node.visibility_layer = LIFTED

func _bind(mesh: GeometryInstance3D, slot: Dictionary) -> void:
	mesh.material_override = slot.ink
	mesh.extra_cull_margin = 16000.0
	stage.add_child(mesh)
	mesh.set_instance_shader_parameter("clip", slot.clip)
	mesh.set_instance_shader_parameter("slot", slot.pin)
	mesh.set_instance_shader_parameter("params", slot.params)

# A canopy shares a texture and material with the rest of its species.
# The transform stores that tree's own ground position and sorting layer.
func _grove(slot: Dictionary) -> void:
	var group := MultiMeshInstance3D.new()
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = _tree
	batch.instance_count = slot.positions.size()
	for i in batch.instance_count:
		batch.set_instance_transform(i, Transform3D(Basis.IDENTITY, slot.positions[i]))
	group.multimesh = batch
	_bind(group, slot)

func _place(src: Node2D, where: Vector2, slot: Dictionary) -> MeshInstance3D:
	_exclude(src)
	if slot.kind == Kind.TREE:
		slot.positions.append(Vector3(where.x, where.y, src.z_index))
		return null
	var mesh := MeshInstance3D.new()
	mesh.mesh = _tile
	_bind(mesh, slot)
	mesh.set_instance_shader_parameter("order", float(src.z_index))
	mesh.position = Vector3(where.x, where.y, 0)
	return mesh

func _add(src: Node2D, where: Vector2, bounds: Rect2, depth: float, height: float,
		kind: Kind, base := 0.0, flora = null) -> Dictionary:
	var start := bounds.position.floor()
	var size := Vector2i(bounds.end.ceil() - start)
	if _next.x + size.x + 2 >= SIDE:
		_next = Vector2i(1, _next.y + _line_height + 3)
		_line_height = 0
	if materials.is_empty() or _next.y + size.y + 2 >= SIDE:
		_page()
	# Clip moving sails, canopies and tower attachments to their own atlas cell.
	var cell := Control.new()
	cell.clip_contents = true
	cell.position = _next
	cell.size = size
	_paint.add_child(cell)
	var copy: Node2D
	if flora == null:
		copy = src.duplicate(0)
	else:
		copy = flora.create_clump_tree_node(src.sheet_name, src.species_col, -start, src.anchor_offset, src.flip_h, src.species_key)
		copy.set_winter_bare(src.is_winter_bare)
	copy.position = -start
	copy.z_index = 0
	copy.visible = true
	copy.self_modulate = Color.WHITE
	cell.add_child(copy)
	var slot := {
		"clip": Vector4(start.x, start.y, size.x, size.y),
		"pin": Vector2(_next) - start, "ink": materials.back(), "kind": kind, "copy": copy,
		"params": Vector4(depth, height, float(kind), base),
	}
	if kind == Kind.TREE:
		slot.positions = PackedVector3Array()
	slot.mesh = _place(src, where, slot)
	_line_height = maxi(_line_height, size.y)
	_next.x += size.x + 3
	return slot

func _buildings(w) -> void:
	for id in w._building_visuals:
		var b: Dictionary = w._building_visuals[id]
		if not is_instance_valid(b.body) or not w.sim.state.buildings.has(id):
			continue
		var area: Rect2 = b.body.transform * b.body.get_rect()
		var footprint: Vector2i = w.sim.state.buildings[id].footprint
		var depth := float(footprint.x + footprint.y) * 3.25
		var height := maxf(3.0, -area.position.y - depth - 9.0)
		var kind := Kind.HOUSE
		var tower: Dictionary = b.get("tower_stack", {})
		if b.btype == "mixed_tower" and is_instance_valid(tower.get("roof_node")):
			height = -tower.roof_y_offset + 12
			area = area.merge(tower.roof_node.transform * tower.roof_node.get_rect())
			kind = Kind.TOWER
		elif b.btype in ["meadow_farm", "garden_plaza", "power_solar", "hover_pad"]:
			height = 5.0
		elif b.btype == "transit_terminal":
			height = 73.0
		elif b.btype in ["wind_turbine", "windmill"]:
			area = area.grow(24)
		elif b.btype == "cottage":
			height = 36.0
		var body := _add(b.root, b.root.position, area.grow(2), depth, height, kind)
		for c in b.root.get_children():
			if c is Sprite2D and c != b.body and c.name.to_lower().contains("sail"):
				_moving.append({"source": c, "copy": body.copy.get_node(NodePath(c.name))})

# This terrain host can supply optional building sprites and has no transit service.
func _signature(w) -> Array:
	return [w.trees.nodes.size(), w.winter, w._building_visuals.size()]

func changed(w) -> bool:
	return _stamp != _signature(w)

func install(w) -> void:
	stage = SubViewport.new()
	stage.own_world_3d = true
	stage.transparent_bg = true
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	w.add_child(stage)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.position = Vector3(0, 0, 4500)
	camera.near = 1
	camera.far = 9000
	stage.add_child(camera)
	_tree.subdivide_width = 3
	_tree.subdivide_depth = 6
	_tree.orientation = PlaneMesh.FACE_Z
	_tile.subdivide_width = 43
	_tile.subdivide_depth = 47
	_tile.orientation = PlaneMesh.FACE_Z
	for overlay in [w._chunk_renderer._layer_parchment, w._chunk_renderer._layer_border,
			w._chunk_renderer._layer_unlock_fx]:
		if is_instance_valid(overlay):
			_exclude(overlay)
	_stamp = _signature(w)
	_buildings(w)
	for node in w.trees.nodes:
		if not is_instance_valid(node) or not node.is_visible_in_tree():
			continue
		var key: String = node.species_key + str(node.flip_h)
		if _trees.has(key):
			_place(node, node.world_pos, _trees[key])
		else:
			_trees[key] = _add(node, node.world_pos, Rect2(node.anchor_offset, node.cell_size).grow(3),
					0, 0, Kind.TREE, 0, w.trees.grove)
	for slot in _trees.values():
		_grove(slot)

func sync() -> void:
	for record in _moving:
		if not is_instance_valid(record.source):
			continue
		var src: Sprite2D = record.source
		var other: Sprite2D = record.copy
		other.visible = src.visible
		other.flip_h = src.flip_h
		other.rotation = src.rotation
		other.region_rect = src.region_rect
		other.material = src.material
		other.position = src.position

func release() -> void:
	for item in _masks:
		if is_instance_valid(item):
			item.visibility_layer = _masks[item]
	for ink in materials:
		ink.set_shader_parameter("paint", null)
	stage.queue_free()
