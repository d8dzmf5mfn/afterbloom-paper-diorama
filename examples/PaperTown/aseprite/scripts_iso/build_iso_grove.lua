-- The Alpine ridge, the north-facing fjord and the open Shield shore.
-- Keep the living trees separate from their distant landmark paintings.
local here=app.fs.filePath(debug.getinfo(1,"S").source:sub(2))
local L=dofile(here.."/iso_lib.lua")
local root,C=L.init()
local dir=here.."/woodland/"
local paint=dofile(dir.."paint.lua")(L,C,root)
local mountain=dofile(dir.."mountain.lua")
local upland=dofile(dir.."upland.lua")
local needles=dofile(dir.."needles.lua")
local pine={C.night_deep,C.jungle_deep,C.pine_deep,C.pine_shade,C.pine_mid,C.pine_sun,C.grass_mid,C.grass_sun}
local function tree(name,slots,ramp,stem,branches,crown)
  paint(name,64,slots,ramp,function(t)
    t.frame(stem,branches)
    if name=="slope" then

      t.patch(0,27,52,{"....431","...3421","...34221",".33432111","3433221111","2.2211"})
    else
      t.patch(0,28,53,{"...431","..3421","..42211",".4322111","32.21111"})
    end
    crown(t)
    needles(t)
  end)
end

tree("spire",4,pine,{{32,56,4},{32,43,3},{31,36,3},{32,27,2},{32,10}},{
  {{31,46,2},{24,47},{19,45}},{{32,42,2},{39,45},{46,43}},
  {{31,36},{24,34},{21,33}},{{32,29},{39,30},{43,29}},
  {{32,24},{27,23}},{{32,16},{37,16}}
},mountain)

tree("slope",3,pine,{{32,56,4},{32,46,3},{34,39,2},{34,32,2},{36,18}},{
  {{32,48},{28,46},{24,45}},{{33,41},{39,42},{43,40}},
  {{34,34},{29,34},{26,32}},{{34,31},{39,29}},{{35,23},{31,23}}
},upland.slope)
