-- Cottage writing desk: a warm oak desk with one working drawer, knee bay,
-- and a carved maker's leaf on the rear gallery. Keep this source editable.
local model={id='cottage_writing_desk',footprint={4,2},steps=16,travel_ms=800,
  layers={'Posts','Frame','Top','Drawer','Hardware','MakerMark','DeskProps'},
  visible={[6]=16},knee={36,29}}

function model.draw(p,t)
  -- Broad four-legged casework: the open front is the sitter's knee bay.
  p.frame(1,2,32,12,36,2.8)

  -- A slightly overhanging planked writing surface and inset leather blotter.
  local blotter=p.stamp({
    '...............',
    '...##.....##...',
    '..#..#...#..#..',
    '..#..#####..#..',
    '...#..###..#...',
    '....#.....#....',
    '.....##.##.....',
    '.......#.......',
  },{['#']=24},0,0,1)
  p.boards(3,-35,-14,35,14,40,4)
  p.inset(7,-15,-5,13,7,40,{67,60,24,83,35},blotter)

  -- The left-hand drawer has cheeks, an interior floor, brass bail and real travel.
  p.tray(4,5,-17,11,23,15,10,7,7,t)

  -- A bound folio and blue glazed inkwell explain the desk's everyday use.
  p.folio(7,4,0,40.3,15,10,60)
  p.vessel(7,17,-2,40,3.2,7,{{11,-3,1,35},{9,2,-1,38}})

  -- Distinctive maker's detail: a carved leaf-and-stem crest, visible from every side.
  local function leaf(x,h,side)
    local dx=x/8
    local dy=(h-45.2)/3.0
    local leafshape=(dx*dx + dy*dy < 1.0) and (dy > -0.75)
    local stem=(math.abs(x)<.75 and h>41.0 and h<46.0)
    if leafshape then return side>0 and 24 or 83 end
    if stem then return 35 end
    if math.abs(x)>9 and h>42 and h<43 then return 33 end
  end
  p.crest(6,-19,19,-12,40,49,5,leaf)
end
return model
