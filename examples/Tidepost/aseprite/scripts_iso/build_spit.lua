local here = app.fs.filePath(debug.getinfo(1, "S").source:sub(2))
local I = dofile(app.fs.joinPath(here, "harbor_ink.lua"))
local L,C,P,D=I.L,I.C,I.dot,I.line
local top,left,right=L.NORM_GROUND,L.NORM_WALL_SW,L.NORM_WALL_SE
local f,abs=math.floor,math.abs
local ink=C.ink
-- Headlands and inlet. 15 x 15 cells, centre (256,144), no texture repeats.
local out=app.fs.joinPath(I.root,"godot","assets","iso","tiles")
local s=L.newSprite(512,320,{"river_bed","ground_day","shore plants","river_mask","island_clip","ground_n","depth"})
local function cel(key) return L.getLayerImage(s,key,1) end
local bed,land,plant,water,clip,norm,depth=cel("river_bed"),cel("ground_day"),cel("shore plants"),cel("river_mask"),cel("island_clip"),cel("ground_n"),cel("depth")
local white=app.pixelColor.rgba(255,255,255,255)
local function plot(layer,x,y,c) L.px(layer,x+256,y+144,c) end
local function paint(x,y,c,n) plot(land,x,y,c) plot(norm,x,y,n) end
local shore={{-240,0},{-225,5},{-201,11},{-186,8},{-154,6},{-137,16},{-118,15},{-106,9},{-102,3},{-82,-2},{-72,-13},{-53,-14},{-38,-20},{-31,-38},{-18,-42},{-11,-60},{9,-48},{12,-25},{18,-11},{11,4},{28,11},{47,17},{62,15},{71,9},{100,8},{119,16},{136,15},{153,20},{176,10},{179,3},{207,1},{220,5},{240,0}}
local function shoreY(x)
  for i=2,#shore do
    local a,b=shore[i-1],shore[i]
    if x<=b[1] then
      local t=(x-a[1])/(b[1]-a[1])
      return f(a[2]*(1-t)+b[2]*t+6*(L.valueNoise2D(x/11,1,435)-.5)+3*(L.valueNoise2D(x/3,2,142)-.5))
    end
  end
end
local roads={
  {{-143,-8},{-153,-3},{-133,11},{-104,26}},
  {{-141,3},{-97,-19},{-78,-23},{-66,-34},{-54,-40}},
  {{46,-11},{23,1},{71,25}},
  {{39,9},{70,-6},{97,-8},{116,-18},{143,-5},{159,-6}}
}
local function distance(x,y)
  local best=500
  for _,path in ipairs(roads) do
    for j=2,#path do
      local a,b=path[j-1],path[j]
      local dx,dy=b[1]-a[1],2*(b[2]-a[2])
      local u,v=x-a[1],2*(y-a[2])
      local t=math.max(0,math.min(1,(u*dx+v*dy)/(dx*dx+dy*dy)))
      best=math.min(best,(u-dx*t)^2+(v-dy*t)^2)
    end
  end
  return math.sqrt(best)
end
local function hash(x,y) return L.hash(x,y,116)%100 end
local function horizon(x) return 119-f(math.abs(x+.5)/2) end
local lip,edge={},{}
for x=-240,239 do
  local rim=horizon(x)
  lip[x]=math.min(rim,shoreY(x))
  edge[x]=math.min(rim+1,lip[x]+7+f(5*L.valueNoise2D(x/9,8,177)))
end
for x=-240,239 do
  local rim=horizon(x)
  local dx=x+.5
  for y=-rim-1,rim do
    local u,v=y+x*.5+.5,y-x*.5+.5
    local h=hash(x,y)
    -- Continue the painted bed under the outermost stone to cover the shore seam.
    if y>=edge[x]-3 then plot(bed,x,y,C.stone_mid) end
    if y<edge[x] then
      local z=lip[x]-y
      local d=distance(x,y)
      local tuft=L.fbm2D(x*.04,y*.09,174)
      local b=tuft+.16*(L.valueNoise2D(x*.18,y*.47,116)-.5)
      local c,n=C.grass_mid,top
      if z>=0 then
        if b>.63 then c=C.grass_sun elseif b<.26 then c=C.grass_ao elseif b<.4 then c=C.grass_shade end
        if d<5.8+2.5*(tuft-.5) then
          local k=L.cobblePixel(u,v,198)
          c=k==C.stone_mortar and C.delta_shade or k==C.stone_shade and C.canyon_dust or k==C.stone_sun and C.stone_light or C.delta_sand
          if d>4.3 and h<35 then c=C.delta_shade end
        elseif d<7 and h<70 then c=C.grass_shade
        elseif z<2 then c=b<.45 and C.jungle_moss or C.grass_sun end
        if y==-rim-1 then c=ink end
      elseif z>=-2 then c=z==-1 and C.grass_ao or C.jungle_deep n=right
      else
        local k=hash(f((x+f(z/4)*6)/9),f(z/4))
        local light=lip[math.min(x+3,239)]>lip[math.max(-240,x-3)]
        local ramp=light and {C.stone_mortar,C.stone_shade,C.stone_mid,C.stone_light} or {C.slate_dark,C.steel_dark,C.slate_mid,C.steel_mid}
        local crack=(x+f(z/4)*6)%9==0 or z%4==0
        c=ramp[crack and 1 or k<27 and 2 or k<75 and 3 or 4]
        n=light and left or right
        if y==edge[x]-1 then c=C.ink_sepia end
      end
      paint(x,y,c,n)
    else
      local d=math.huge
      for off=-42,42,3 do
        local h=math.max(0,y-edge[math.min(239,math.max(-240,x+off))])
        d=math.min(d,h*h*1.6+off*off)
      end
      d=math.sqrt(d)
      local value=math.min(255,f(3*d))
      plot(depth,x,y,app.pixelColor.rgba(value,0,0,255))
      plot(water,x,y,white)
      local c=d<2 and (h<32 and C.delta_shade or C.stone_mid) or d<6 and C.water_bright or d<10 and C.water_sun or d<21 and C.water_mid or C.water_deep
      plot(bed,x,y,c)
    end
    if y>-rim-1 then plot(clip,x,y,white) end
  end
  -- Two submerged faces. The break in the turquoise band follows bed depth.
  for a=1,21 do
    local y=rim+a
    local k=hash(f(x*.4),7)
    local cut=f(14+2.5*math.sin(x/31)+2*L.valueNoise2D(x/19,45,13))
    local n=x<0 and left or right
    local c
    if a==21 or x==239 or x==-240 or x==-1 then c=ink
    elseif edge[x]>=rim then
      c=a<3 and C.grass_shade or a<5 and C.soil_mid or a<13 and C.soil_warm or C.soil_dark
    elseif a==1 then c=C.water_foam n=top
    elseif a<4 then c=k<17 and C.water_foam or C.water_bright
    elseif a<8 then c=k<18 and a%2==0 and C.water_bright or C.water_sun
    elseif a<cut-2 then c=k<44 and C.water_mid or C.water_deep
    elseif a<cut then c=hash(x,y)<21 and C.stone_mortar or C.water_deep
    elseif a==cut then c=hash(x,y)<56 and C.slate_dark or C.soil_mid
    elseif a<=18 then c=C.soil_dark else c=C.soil_deep end
    paint(x,y,c,n)
  end
end
-- Individually placed shelves of granite with foam beading on the lip.
local function rock(x,y,w,h)
  for i=-w,w do
    local t=i/w
    local level=f(h*math.min(.83+t*.21,1.46-abs(t+.14)*1.22)+L.valueNoise2D(i*.4,x,51))
    local bottom=f((1-abs(t))*w*.26)
    for j=-level,bottom do
      local light=t<-.24+j*.07
      local c,n=light and C.stone_mid or t<.54 and C.steel_mid or C.steel_dark,light and left or right
      if j<=-level+1 then c=light and C.stone_crown or C.stone_light n=top
      elseif j==bottom then c=C.ink_sepia
      elseif t<-.45 and j<0 and hash(i,j)<14 then c=C.stone_light end
      paint(x+i,y+j,c,n)
      plot(water,x+i,y+j,L.TRANSPARENT)
    end
    if hash(i,y)<58 then paint(x+i,y+bottom+1,C.water_bright,top) end
  end
end
for _,r in ipairs({
 {-192,20,6,4},{-178,18,10,8},{-166,22,6,5},{-162,24,3,3},
 {-88,11,8,7},{-74,8,5,4},{-80,17,4,4},{-43,-9,8,5},{-31,-11,4,4},
 {17,14,10,10},{8,20,7,4},{-1,19,4,3},{118,24,8,5},{130,26,13,10},{142,31,6,5},{155,33,5,3},
 {183,16,7,5},{174,19,4,4},{-45,87,10,9},{-29,90,7,5},{-31,96,4,4},{50,78,5,4},{59,80,9,7},{67,82,3,4}
}) do rock(table.unpack(r)) end
local function tuft(x,y,c,n)
  plot(plant,x,y,c) plot(norm,x,y,n or top)
end
for x=-227,227 do
  for y=-horizon(x)+6,lip[x]-1 do
    if hash(x,y)<2 and distance(x,y)>8 and L.valueNoise2D(x*.052,y*.11,371)>.46 then
      local k=hash(y,x)
      local bloom=k<17
      for j=-1,1 do
        tuft(x+j,y,C.grass_ao)
        tuft(x+j,y-1,j<0 and C.grass_sun or C.grass_shade)
      end
      tuft(x-1,y-2,bloom and C.paper_edge or C.grass_tip)
      if bloom then tuft(x,y-2,C.ochre_light) tuft(x-1,y-3,C.paper_ivory) end
    end
  end
end
for _,x0 in ipairs({-211,-183,-172,-107,-97,-80,-58,-41,-35,-16,29,79,95,115,153,170,192,209}) do
  for x=x0-4,x0+5 do
    local a=lip[x]+1
    local h=hash(x,19)%6+2
    for j=0,h do
      local c=j==h and (h>6 and C.ochre_light or C.grass_sun) or j>3 and C.jungle_mid or j<2 and C.jungle_deep or C.pine_shade
      tuft(x+(x%3==0 and f(j*.33) or 0),a-j,c,left)
    end
  end
end
for _,ly in ipairs(s.layers) do ly.isVisible=ly.name=="ground_day" or ly.name=="shore plants" or ly.name=="river_bed" end
s:saveCopyAs(app.fs.joinPath(I.root,"aseprite","iso","north_spit.aseprite"))
for _,name in ipairs({"river_bed","river_mask","ground_n","island_clip"}) do
  L.exportLayerPNG(s,name,app.fs.joinPath(out,"diorama_"..name..".png"))
end
L.exportLayerPNG(s,"depth",app.fs.joinPath(I.root,"godot","assets","data","shore_distance.png"))
L.exportLayersPNG(s,{"ground_day","shore plants"},app.fs.joinPath(out,"diorama_ground_day.png"))
s:close()
print("Tidepost — inlet and sediment profile")
