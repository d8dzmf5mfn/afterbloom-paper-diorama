-- A bench with a sliding footrest. Replace the design, keep the exporter.
local model={id='bench',footprint={3,2},steps=12,travel_ms=600,
  layers={'Posts','Frame','Seat','Footrest'}}
function model.draw(p,t)
  p.frame(1,2,23,10,19,2.7)
  p.stock(2,-22,9,22,11,15,19,5.0)
  p.boards(3,-28,-15,28,15,22,3)
  -- Paired skids and a foot board travel together. The rear stays under the seat.
  local front=11+12*t
  for _,s in ipairs({-13,13}) do
    p.stock(4,s-1,front-19,s+1,front,0,3,4)
  end
  p.stock(4,-15,front-6,15,front,3,5,5,34)
end
return model
