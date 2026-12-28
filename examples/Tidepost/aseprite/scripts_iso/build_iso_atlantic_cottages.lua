-- Era I, 2x2 cottage, working from the same 80x80 frame and plot anchor.
local here = app.fs.filePath(debug.getinfo(1,"S").source:sub(2))
local L=dofile(app.fs.joinPath(here,"iso_bldg_lib.lua"))
local root,C=L.init()
local masters=app.fs.joinPath(root,"aseprite","iso")
local iso=app.fs.joinPath(root,"godot","assets","iso")
local x,y=40,42
local slate={C.night_indigo,C.tunic_navy,C.window_glass,C.stone_shade,C.stone_mid}
local function line(day,u,v,z,a,b,c,col,normal)
  local x1,y1=L.proj(x,y,u,v,z)
  local x2,y2=L.proj(x,y,a,b,c)
  L.line(day,x1,y1,x2,y2,col,normal or L.NORM_WALL_SW)
end
local function light(day,emit,u,v,z)
  local xx,yy=L.proj(x,y,u,v,z)
  L.rect(day,xx-1,yy-2,3,5,C.ink)
  L.vline(day,xx,yy-1,yy+1,C.emit_gold)
  L.px(day,xx,yy-2,C.timber_warm)
  L.vline(emit,xx,yy-1,yy+1,C.emit_gold)
end
local function bush(day,u,v,wide)
  local xx,yy=L.proj(x,y,u,v,2)
  L.drawFoliagePuff(day,xx,yy,wide,3,71+u,true)
  L.drawFoliagePuff(day,xx+2,yy+1,3,2,79+v,true)
end

local sun,shade,top=L.NORM_WALL_SW,L.NORM_WALL_SE,L.NORM_TOP
local function finish(s,d,e,n,key)
  L.addOuterOutline(d,C.ink)
  for py=0,79 do
    for px=0,79 do
      local col=L.getPx(d,px,py)
      if L.isOpaque(L.getPx(e,px,py)) and col~=C.glass and col~=C.water_foam and col~=C.tunic_navy and col~=C.glass_tint and col~=C.emit_gold then
        L.px(e,px,py,L.TRANSPARENT)
      end
    end
  end
  L.saveBuildingTriple(s,d,e,n,"bldg_cottage_"..key,masters,app.fs.joinPath(iso,"buildings"))
end
local function mark(d,u,v,z,col,norm)
  local a,b=L.proj(x,y,u,v,z)
  L.px(d,a,b,col)
  L.npxCol(a,b,norm or sun)
end
local function sash(d,e,u,v,z,side,w,h)
  for p=-1,w do
    for q=-1,h do
      local col
      if q==-1 then col=C.soil_dark
      elseif q==0 or q==h then col=side and C.stone_mid or C.paper_cream
      elseif p<0 or p==w then col=C.terra_deep
      elseif p==0 or p==w-1 then col=side and C.plaster_shd or C.stone_sun
      elseif q==h-1 then col=C.ink
      elseif p==w//2 or q==h//2 then col=side and C.stone_mortar or C.plaster_shd
      elseif q==h-2 then col=(p==1 or p==w//2+1) and C.water_foam or C.glass_tint
      elseif q==1 or q==h//2+1 then col=C.tunic_navy
      else col=C.glass end
      local a,b=u+(side and 0 or p),v+(side and p or 0)
      mark(d,a,b,z+q,col,side and shade or sun)
      if p>0 and p<w-1 and q>=1 and q<h-1 and q~=h//2 and p~=w//2 then
        local px,py=L.proj(x,y,a,b,z+q)
        L.px(e,px,py,q>h//2 and C.emit_core or C.emit_gold)
      end
    end
  end
end

-- Coastal clapboard. Full attic gable, framed dormer, raised and sheltered porch.
local function shore()
  local spr,d,e,n=L.newBuildingSprite(80,80)
  local function clap(lit)
    return function(pos,_,p,z)
      if z<5 then return L.plinthColor(pos,z,5,lit,17) end
      local worn=L.hash(pos//6,z//3,37)%7
      if z%3==0 then return lit and C.terra_deep or C.canyon_deep,0,-.13,.04 end
      if lit then
        if z<20 then return z%3==1 and C.brick_warm or C.terra_shd end
        return worn==0 and C.terra_sun or (z%3==1 and C.terra_mid or C.awning_red)
      end
      return z%3==1 and C.brick_warm or C.terra_deep
    end
  end
  L.paintWallSW(d,x,y,4,26,23,0,28,clap(true))
  L.paintWallSE(d,x,y,26,3,23,0,28,clap(false))
  L.paintGableSW(d,x,y,4,26,23,28,1.5,clap(true))
  for _,u in ipairs({4,25}) do
    line(d,u,23,4,u,23,28,C.paper_edge)
    line(d,u+1,23,4,u+1,23,28,C.stone_light)
  end
  line(d,26,3,4,26,3,28,C.stone_mid,shade)
  line(d,26,4,4,26,4,28,C.stone_shade,shade)
  -- Porch doors face the road. Leave a clear run between the pickets.
  -- Framed bottle-green entrance with two fanlight panes and a brass latch.
  for u=9,16 do
    for z=4,16 do
      local c=C.pine_deep
      if u==9 or u==16 then c=C.stone_light
      elseif z==4 or z==16 then c=C.soil_dark
      elseif u==10 or z==12 then c=C.ink
      elseif z>=9 and z<=11 and u~=13 then
        c=z==11 and C.glass_tint or C.tunic_navy
        local px,py=L.proj(x,y,u+3,26,z)
        L.px(e,px,py,z==11 and C.emit_core or C.emit_gold)
      elseif z==8 and u==15 then c=C.ochre_light
      elseif u==11 or u==14 then c=C.pine_shd end
      mark(d,u+3,26,z,c)
    end
  end
  light(d,e,8,23,11)
  sash(d,e,20,23,9,false,5,9)
  sash(d,e,11,23,25,false,9,10)
  for _,v in ipairs({6,15}) do sash(d,e,26,v,9,true,7,10) end
  L.drawChimney(d,x,y,7,10,5,5,30,45,"fieldstone")
  L.drawRoofSlopeSE(d,x,y,15,28,1,24,44,slate,517)
  L.drawGableBargeboardSW(d,x,y,2,28,24,25,1.5,slate)
  for u=3,27 do
    local z=42-math.floor(math.abs(15-u)*1.5)
    mark(d,u,24,z,C.paper_cream)
    mark(d,u,24,z-1,C.stone_sun)
    mark(d,u,24,z-2,C.terra_deep)
  end
  line(d,28,1,23,28,24,23,C.ink,shade)
  line(d,28,1,24,28,24,24,C.stone_mid,shade)
  -- A projecting single dormer on the shaded shingle slope.
  L.paintWallSW(d,x,y,20,25,15,29,35,function(a,b,u,z)
    if z<44-math.floor((u-15)*1.5) then return nil end
    return b%2==0 and C.plaster_mid or C.stone_light
  end)
  L.paintWallSE(d,x,y,25,7,15,29,35,function()return C.terra_shd end)
  L.paintGableSE(d,x,y,25,7,15,35,1.5,function()return C.terra_mid end)
  L.drawRoofSlopeSW(d,x,y,18,26,11,16,42,slate,222)
  L.drawGableBargeboardSE(d,x,y,26,6,16,34,1.5,slate)
  for v=7,15 do
    local z=40-math.floor(math.abs(v-11)*1.5)
    mark(d,26,v,z,C.stone_sun,shade)
    mark(d,26,v,z-1,C.stone_light,shade)
  end
  sash(d,e,25,9,29,true,5,7)
  -- Stone pier base, timber decking and return around the corner.
  for u=2,31 do
    for v=u>26 and 18 or (u>=12 and u<=19 and 26 or 23),30 do
      mark(d,u,v,4,v%2==0 and C.soil_mid or C.timber_warm,top)
    end
  end
  L.paintWallSW(d,x,y,2,31,30,0,4,function(p,z)
    if z==4 then return C.stone_sun end
    if z==3 then return C.timber_dark end
    return p%9<3 and C.stone_shade or C.ink_soft
  end)
  L.paintWallSE(d,x,y,31,18,30,0,4,function(p,z)
    if z==4 then return C.stone_mid end
    return p%8<3 and C.stone_mortar or C.ink
  end)
  for i=0,3 do
    line(d,15,30+i,4-i,23,30+i,4-i,C.stone_light,top)
    line(d,15,30+i,3-i,23,30+i,3-i,C.stone_mortar)
  end
  local function rail(side,a,b)
    local function dot(p,z,c)
      mark(d,side and 31 or p,side and p or 30,z,c,side and shade or sun)
    end
    for p=a,b do
      if (p-a)%2==0 then
        for z=5,9 do dot(p,z,side and C.stone_mid or C.stone_sun) end
      end
      dot(p,9,C.soil_dark)
      dot(p,10,side and C.stone_light or C.paper_cream)
    end
  end
  rail(false,3,14)
  rail(false,24,31)
  rail(true,18,30)
  local function post(u,v,isSide)
    local c=isSide and C.stone_light or C.paper_cream
    line(d,u,v,4,u,v,18,C.ink_soft)
    line(d,u+1,v,4,u+1,v,18,c)
    for _,z in ipairs({5,6,15,17}) do
      line(d,u,v,z,u+2,v,z,c)
    end
    line(d,u+1,v,13,u+4,v,16,c)
    if u>3 then line(d,u+1,v,13,u-2,v,16,c) end
  end
  for _,v in ipairs({18}) do post(30,v,true) end
  for _,u in ipairs({2,13,23,30}) do post(u,30,false) end
  -- Low blue-grey standing-seam porch canopy wraps the red house.
  for u=1,32 do
    for v=u<=26 and 24 or 18,31 do
      local t=math.max(v-24,u-26,0)
      local z=20-math.floor(t*.5)
      local side=u-26>v-24
      local m=side and v or u
      local c=side and C.steel_dark or C.glass
      if m%5==0 then c=side and C.tunic_navy or C.steel_dark end
      if m%5==1 and t%4~=0 then c=side and C.glass or C.steel_mid end
      if u-26==v-24 or t==0 then c=C.steel_light end
      mark(d,u,v,z-1,c,side and L.NORM_ROOF_SE or L.NORM_ROOF_SW)
      mark(d,u,v,z,c,side and L.NORM_ROOF_SE or L.NORM_ROOF_SW)
    end
  end
  for v=18,31 do
    local z=20-math.floor(math.max(v-24,6)*.5)
    mark(d,32,v,z,C.stone_mid,shade)
    mark(d,32,v,z-1,C.ink_soft,shade)
  end
  line(d,1,31,15,32,31,15,C.ink_soft)
  line(d,1,31,16,32,31,16,C.stone_light)
  line(d,1,31,17,32,31,17,C.paper_cream)
  bush(d,5,31,4)
  bush(d,30,7,3)
  finish(spr,d,e,n,"new_england")
end

shore()
