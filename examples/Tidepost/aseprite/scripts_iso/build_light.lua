local here = app.fs.filePath(debug.getinfo(1, "S").source:sub(2))
local I = dofile(app.fs.joinPath(here, "harbor_ink.lua"))
local L,C,P,D=I.L,I.C,I.dot,I.line
local top,left,right=L.NORM_GROUND,L.NORM_WALL_SW,L.NORM_WALL_SE
local f,abs=math.floor,math.abs
local ink=C.ink
-- North Spit light. Octagonal skirt, tapering brick shaft, Fresnel gallery.
-- (40,120) is the centre at grade. Entrance is (-10,+9), facing SW.
I.start(80,140,40,120,{"granite","daymark","joinery","lantern","rail and vane"})
local function front(x,r) return f(math.min(r*.42,(r-abs(x))*.55+r*.13)) end
local function turn(x,r) return x < -r*.5 and 1 or x < r*.5 and 2 or 3 end
local normals={left,L.NORM_CAMERA,right}
local function ring(z,r,h,edge,ramp)
  for x=-r,r do
    local t=turn(x,r)
    local y=front(x,r)-z
    D(x,-front(x,r)-z,x,y,edge,top)
    for j=1,h do
      P(x,y+j,(j==h or abs(x)==r) and ink or ramp[t],normals[t])
    end
    if abs(x)==r then D(x,-front(x,r)-z,x,y,ink,normals[t]) end
  end
end
local pale={C.paper_ivory,C.plaster_sun,C.stone_mid}
local stripe={C.terra_sun,C.terra_mid,C.terra_deep}
local shade={C.stone_light,C.stone_mid,C.stone_mortar}
local iron={C.steel_dark,C.coal_mid,C.night_indigo}
local bronze={C.copper_hi,C.copper_mid,C.canyon_deep}
ring(4,24,5,C.stone_light,shade)
ring(8,22,5,C.stone_sun,shade)
for x=-21,21,7 do
  local r=22
  P(x,front(x,r)-6,C.stone_mortar,normals[turn(x,r)])
  P(x,front(x,r)-7,C.stone_mortar,normals[turn(x,r)])
end
I.layer("daymark")
for z=8,78 do
  local r=20-f((z-5)*7/74)
  local red=z>=28 and z<42 or z>=56 and z<69
  for x=-r,r do
    local y=front(x,r)-z
    local t=turn(x,r)
    local c=(red and stripe or pale)[t]
    if z>=74 or z<11 then c=shade[t] end
    if x==-f(r*.5) then c=red and C.koi_coral or C.paper_cream end
    if abs(x)==r then c=ink end
    if abs(x)<r-1 and z%4==0 and L.hash(f((x+z)/5),z,175)%8==0 then
      c=(red and {C.terra_mid,C.terra_shade,C.canyon_deep} or {C.stone_sun,C.plaster_mid,C.stone_shade})[t]
    end
    D(x,y-1,x,y+1,c,normals[t])
  end
end
I.layer("joinery")
-- Three ascending bronze-lined embrasures with inset muntins.
local function pane(x,y,side)
  local n=normals[side]
  for a=-3,3 do
    local offset=f((side==1 and a or side==3 and -a or 0)/2)
    local b=y+offset
    D(x+a,b-8,x+a,b,ink,n)
    P(x+a,b-9,side==3 and C.stone_shade or C.stone_light,n)
    P(x+a,b+1,C.stone_crown,top)
    P(x+a,b+2,C.slate_dark,n)
    if abs(a)<3 then
      D(x+a,b-7,x+a,b-1,C.timber_warm,n)
      if abs(a)<2 then
        D(x+a,b-7,x+a,b-2,a==-1 and C.glass_tint or C.window_glass,n,C.emit_gold)
        P(x+a,b-5,C.timber_dark,n)
      end
    end
  end
end
pane(12,-13,3)
pane(-7,-27,1)
pane(3,-42,2)
pane(10,-56,3)
-- Recessed oak hatch, weathered green storm doors and copper rain hood.
for x=-17,-5 do
  local y=8+f((x+10)/2)
  D(x,y-15,x,y,C.ink_deep,left)
  if x>-17 and x<-5 then
    D(x,y-13,x,y-1,x%3==0 and C.jungle_deep or C.jungle_shade,left)
    P(x,y-12,C.copper_patina,left)
    P(x,y-2,C.jungle_deep,left)
    if x~=-11 and x>-16 and x<-6 then
      D(x,y-11,x,y-9,C.glass_tint,left,C.emit_gold)
    end
  end
  if x==-9 then P(x,y-5,C.emit_gold,left) end
end
for x=-20,-6 do
  local y=10+f((x+12)/2)
  P(x,y,ink,left) P(x,y-1,C.stone_sun,top)
  P(x-2,y+1,C.stone_light,top) P(x-2,y+2,C.stone_mortar,left)
  P(x-2,y+3,ink,left)
  for j=0,4 do
    P(x+j,y-15-j,j==0 and ink or j==1 and C.copper_hi or x%3==0 and C.terra_shade or C.terra_mid,left)
  end
  P(x+4,y-20,ink,left)
end
D(-20,-10,-20,0,C.timber_dark,left)
D(-19,-9,-19,0,C.ochre_mid,left)
D(-6,-3,-6,8,C.timber_dark,left)
D(-7,-3,-7,8,C.ochre_mid,left)
for x=0,4 do
  local xx=x-4
  D(xx,0,xx,4,ink)
  if x>0 and x<4 then D(xx,1,xx,3,C.ochre_light,left,C.emit_core) end
end
D(-3,-1,-1,-1,ink)
D(-2,-2,-2,-1,ink)
-- Bell pull and narrow iron service ladder on the sheltered return.
for i=0,47 do
  local x=17-f(i*.091)
  local y=-5-i
  P(x,y,C.coal_mid,right)
  P(x+3,y-1,ink,right)
  if i%4==0 then
    P(x+1,y,C.steel_mid,right)
    P(x+2,y-1,C.steel_mid,right)
    P(x+3,y-1,C.steel_dark,right)
  end
end
-- Pot of dwarf nasturtiums against the warm wall.
for x=0,7 do
  D(x,2,x,7,ink,left)
  if x>0 and x<7 then D(x,3,x,6,x<3 and C.terra_sun or C.terra_shade,left) end
  P(x,3,C.copper_hi,left)
  local h=2+L.hash(x,19,5)%4
  D(x,2,x,2-h,x%4==0 and C.jungle_deep or C.pine_mid,left)
  P(x,2-h,x%3==2 and C.terra_mid or C.grass_sun,top)
  if x%3==2 then P(x-1,2-h,C.emit_gold,top) end
end
I.layer("lantern")
for k=-1,1 do
  local x=k*11
  D(x,-69,x+k*3,-74,C.coal_mid)
  D(x+1,-69,x+k*3+1,-74,ink)
end
ring(78,16,5,C.steel_mid,iron)
ring(81,21,4,C.steel_light,iron)
ring(84,13,4,C.steel_dark,bronze)
for x=-11,11 do
  local b=-84+front(x,12)
  local t=turn(x,12)
  local n=normals[t]
  for j=0,14 do
    local c,e
    local dist=(x+2)^2*.63+(j-8)^2
    if x==-11 or x==-6 or x==0 or x==6 or x==11 or j==0 or j==14 then
      c=ink
    elseif j==1 or j==13 then c=bronze[t]
    elseif j==4 then c=C.coal_mid
    else
      c=dist<11 and C.paper_cream or dist<26 and C.emit_core or x<0 and C.crystal_mid or C.window_glass
      e=dist<15 and C.emit_core or dist<50 and C.emit_gold or C.amber
    end
    P(x,b-j,c,n,e)
  end
end
ring(100,14,4,C.copper_mid,iron)
for z=100,110 do
  local r=15-f((z-100)*1.28)
  for x=-r,r do
    local y=front(x,r)-z
    local t=turn(x,r)
    local c=({C.copper_patina,C.steel_dark,C.night_indigo})[t]
    if abs(x)==f(r*.5) or x==0 then c=x<=0 and C.steel_light or C.steel_mid end
    if abs(x)==r then c=ink end
    D(x,y-2,x,y,c,L.packNormal((t-2)*.6,.72,.6))
  end
end
for k=0,11 do
  local r=15-f(k*1.28)
  for _,s in ipairs({-1,1}) do
    D(s*r,front(r,r)-100-k,s*r,front(r,r)-103-k,ink)
  end
end
I.layer("rail and vane")
D(0,-117,0,-110,ink)
D(-1,-113,1,-113,C.timber_dark)
D(-1,-114,0,-114,C.ochre_light)
-- Split-tail pennant threaded through the brass finial.
for x=1,15 do
  local y=-117+f(math.sin(x*.54)*1.2)
  if x>10 then
    P(x,y,C.terra_shade) P(x,y+1,C.terra_mid) P(x,y+4,C.terra_shade) P(x,y+3,C.terra_mid)
  else
    D(x,y,x,y+4,x<5 and C.terra_mid or C.terra_shade)
    P(x,y+2,x<=7 and C.emit_core or C.terra_mid)
  end
end
for x=-21,21 do
  local y=front(x,21)-81
  local t=turn(x,21)
  if x%7==0 or x==-11 or x==11 then
    D(x,y-7,x,y,ink,normals[t])
    P(x,y-8,C.copper_hi,top)
  end
  P(x,y-7,ink,normals[t])
  if x<-3 then P(x,y-8,x%4==1 and C.paper_cream or C.ochre_mid,top) end
  P(x,y-3,C.coal_mid,normals[t])
  if abs(x)<20 and x%7~=0 then P(x,y-1,C.steel_mid,top) end
end
I.export("north_light")
