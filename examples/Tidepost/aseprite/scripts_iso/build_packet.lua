local here = app.fs.filePath(debug.getinfo(1, "S").source:sub(2))
local I = dofile(app.fs.joinPath(here, "harbor_ink.lua"))
local L,C,P,D=I.L,I.C,I.dot,I.line
local top,left,right=L.NORM_GROUND,L.NORM_WALL_SW,L.NORM_WALL_SE
local f,abs=math.floor,math.abs
local ink=C.ink
-- Double-ended paddle ferry. Screen-horizontal passage across two diagonal grids.
-- Both rudders remain in the water. The wheel's crank follows its spoke phase.
local pi=math.pi
I.start(80*8,56,40,43,{"hull","saloon","chimney and flags","wheel","spray"})
for frame=0,7 do
  I.offset(40+80*frame,43)
  I.layer("hull")
  for x=-31,31 do
    local a=abs(x)
    local r=math.max(0,a-20)
    local b=4-f(r*r*.065)
    local t=-6-f(r*.38)
    local n=L.packNormal(x/38,.08,1-abs(x)/55)
    D(x,t,x,b,ink,n)
    D(x,t+1,x,-4-f(r*.26),C.ochre_light,top)
    if a<31 then
      D(x,-4-f(r*.26),x,b-1,x<-20 and C.tunic_cobalt or x>23 and C.night_indigo or C.tunic_navy,n)
      P(x,-4-f(r*.26),C.stone_crown,n)
      if a<29 then P(x,-3-f(r*.14),C.terra_sun,n) end
      if a<28 then P(x,b-1,C.night_indigo,n) end
      if a>12 and a<22 and a%4==1 then
        P(x,-1,C.coal_deep,n)
        P(x-1,-1,C.copper_hi,n)
      end
    end
  end
  I.layer("saloon")
  for x=-20,20 do
    local a=abs(x)
    local n=a<18 and L.NORM_CAMERA or (x<0 and left or right)
    local y=a<18 and -6 or -6-f((a-17)*.5)
    D(x,y-11,x,y,ink,n)
    if a<20 then
      D(x,y-10,x,y-1,a<18 and C.plaster_sun or C.stone_mid,n)
      P(x,y-2,C.ochre_mid,n)
      if a<17 and (x+2)%6<5 then
        D(x,y-9,x,y-4,C.timber_dark,n)
        if (x+2)%6<4 and (x+2)%6>0 then
          D(x,y-8,x,y-5,(x+2)%6==1 and C.glass_tint or C.tunic_navy,n,C.emit_gold)
          P(x,y-8,C.window_glass,n,C.amber)
        end
      end
    end
  end
  for x=-22,22 do
    local a=abs(x)
    local rx=f(math.max(0,a-17)*.5)
    D(x,-22+rx,x,-16-rx,ink)
    if a<22 then D(x,-21+rx,x,-18-rx,a%9==0 and C.terra_sun or C.terra_mid,top) end
    if rx==0 then P(x,-17,C.terra_deep) end
  end
  I.layer("chimney and flags")
  for x=-3,3 do
    D(x,-34,x,-20,ink)
    if abs(x)<3 then
      local c=x<0 and C.ochre_light or x==0 and C.amber or C.copper_mid
      D(x,-30,x,-22,c)
      D(x,-27,x,-25,C.terra_deep)
      D(x,-33,x,-31,x<0 and C.steel_dark or C.night_indigo)
    end
  end
  -- Exhaust escapes from the whistle pipe on the starboard shoulder.
  D(-5,-21,-5,-29,C.timber_dark)
  D(-6,-29,-5,-29,C.ochre_light)
  D(-5,-27,-5,-26,C.copper_hi)
  D(-4,-34,4,-34,ink) D(-3,-35,3,-35,C.steel_dark,top)
  D(-3,-21,3,-21,C.coal_mid)
  for _,s in ipairs({-1,1}) do
    local x=s*13
    D(x,-28,x,-21,ink)
    P(x,-29,C.ochre_light,top)
    for i=1,6 do
      local y=-28+f(math.sin((frame-i)*pi*.25)*.85+.5)
      D(x+i,y,x+i,y+(i<4 and 2 or 1),s==1 and C.terra_mid or C.paper_edge)
    end
    D(s*29,-14,s*29,-9,ink)
    P(s*29,-15,C.copper_mid,top)
    P(s*29,-14,C.emit_gold,left,C.emit_core)
    D(s*28,-11,s*21,-9,C.timber_mid)
    D(s*24,-10,s*24,-6,C.timber_dark)
    D(s*28,-10,s*28,-7,C.timber_dark)
  end
  I.layer("wheel")
  for x=-9,9 do
    for y=-9,7 do
      local d=x*x+y*y
      if d<86 then
        local c=d>=70 and ink or d>=54 and C.ochre_light or C.night_indigo
        if y>3 and d>54 then c=C.water_deep end
        P(x,y-3,c)
      end
    end
  end
  for k=0,7 do
    local ang=(k*.25+frame*.03125)*pi
    local x,y=f(7*math.cos(ang)+.5),f(7*math.sin(ang)+.5)
    D(0,-3,x,y-3,C.copper_mid)
    P(x,y-3,C.terra_sun) P(x,y-4,C.terra_mid)
  end
  for y=-1,1 do D(-2,y-3,2,y-3,C.timber_dark) end
  D(-1,-4,1,-4,C.ochre_light) D(-1,-3,1,-3,C.copper_hi)
  P(0,-3,C.emit_core)
  local u,v=f(3*math.cos(frame*pi*.25)+.5),f(3*math.sin(frame*pi*.25)+.5)
  D(0,-3,u,v-3,C.ochre_light)
  P(u,v-3,C.emit_core)
  for x=-10,10 do
    local y=-5-f(math.sqrt(100-x*x)*.86)
    P(x,y-1,ink) P(x,y,C.terra_deep) P(x,y+1,C.terra_sun)
  end
  I.layer("spray")
  for _,s in ipairs({-1,1}) do
    for x=1,12 do
      local phase=(x+frame+s)%8
      local y=4+(phase<3 and 1 or 0)
      P(x*s,y,C.water_sun,top)
      if phase<4 then P(x*s,y-1,C.water_foam,top) end
    end
  end
end
I.export("packet")
