extends SceneTree
## Derive a portable, unlit UV sphere from the same projection and coast mask.
## The unsurveyed side is ocean. Clouds and atmosphere belong to the live shader.
const SIZE := Vector2i(4096,2048)
const Earth = preload("res://earth.gd")
func _initialize() -> void:
	export_sphere.call_deferred()

func export_sphere() -> void:
	var buffer := SubViewport.new()
	buffer.disable_3d = true
	buffer.size = SIZE
	buffer.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(buffer)
	var quad := ColorRect.new()
	quad.size = SIZE
	var shader := Shader.new()
	var base := FileAccess.get_file_as_string("res://globe.gdshader")
	shader.code = base.left(base.find("void fragment()")) + """
void fragment(){
	float lon=(UV.x-.5)*TAU,lat=(.5-UV.y)*PI;
	vec3 n=vec3(sin(lon)*cos(lat),-sin(lat),cos(lon)*cos(lat));
	float theta=acos(clamp(n.z,-1.,1.));
	vec2 tangent=n.xy/max(.000001,length(n.xy));
	vec2 surface=tangent*curve*tan(min(1.48,theta/curve));
	vec2 m=surface*vec2(933.,933./yscale)*world_scale;
	vec4 beach=texture(coast,m/world_scale/vec2(4096.,2304.)+.5);
	float edge=dot(abs(m)/world_scale,vec2(1./1536.,1./768.));
	vec3 land=sample_ground(m,vec2(1.));
	float d=fbm(n.xy*6.+n.z*3.);
	vec3 ocean=vec3(.087,.252,.412)+vec3(.089,.173,.168)*pigment(d,8.,0.);
	vec3 shelf=mix(beach.rgb,ocean,smoothstep(.94,1.15,edge));
	vec3 rgb=mix(land,shelf,max(beach.a,smoothstep(.97,1.,edge)));
	COLOR=vec4(mix(rgb,ocean,smoothstep(1.42,1.56,theta)),1.);
}"""
	var material := ShaderMaterial.new()
	material.shader=shader
	material.set_shader_parameter("ground_map",Earth.texture("plate.png"))
	material.set_shader_parameter("coast",Earth.texture("coast.png"))
	material.set_shader_parameter("source_offset",Vector2(1600,864))
	material.set_shader_parameter("ground_density",0.25)
	material.set_shader_parameter("curve",1.85)
	material.set_shader_parameter("yscale",1.52)
	material.set_shader_parameter("world_scale",4.0)
	quad.material=material
	buffer.add_child(quad)
	for i in 4: await RenderingServer.frame_post_draw
	var image := buffer.get_texture().get_image()
	var surface := StandardMaterial3D.new()
	surface.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	surface.albedo_texture=ImageTexture.create_from_image(image)
	surface.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	var mesh := ArrayMesh.new()
	var points := PackedVector3Array()
	var coords := PackedVector2Array()
	var indices := PackedInt32Array()
	const X := 192
	const Y := 96
	for j in Y+1:
		var v:=float(j)/Y
		var lat:=(0.5-v)*PI
		for i in X+1:
			var u:=float(i)/X
			var lon:=(u-0.5)*TAU
			points.append(Vector3(sin(lon)*cos(lat),sin(lat),cos(lon)*cos(lat)))
			coords.append(Vector2(u,v))
			if i<X and j<Y:
				var k:=j*(X+1)+i
				if j!=0: indices.append_array([k,k+1,k+X+1])
				if j!=Y-1: indices.append_array([k+1,k+X+2,k+X+1])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=points
	arrays[Mesh.ARRAY_NORMAL]=points
	arrays[Mesh.ARRAY_TEX_UV]=coords
	arrays[Mesh.ARRAY_INDEX]=indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	mesh.surface_set_material(0,surface)
	var model:=MeshInstance3D.new()
	model.name="Atlantic"
	model.mesh=mesh
	var doc:=GLTFDocument.new()
	var state:=GLTFState.new()
	var err:=doc.append_from_scene(model,state)
	if err==OK: err=doc.write_to_filesystem(state,ProjectSettings.globalize_path("res://Atlantic.glb"))
	print("Atlantic GLB: ",indices.size()/3," triangles, ",image.get_size()," error ",err)
	model.free()
	buffer.queue_free()
	await process_frame
	quit(err)
