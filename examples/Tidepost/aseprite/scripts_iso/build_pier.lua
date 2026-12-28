local here = app.fs.filePath(debug.getinfo(1, "S").source:sub(2))
local I = dofile(app.fs.joinPath(here, "harbor_ink.lua"))
local L,C,P,D=I.L,I.C,I.dot,I.line
local top,left,right=L.NORM_GROUND,L.NORM_WALL_SW,L.NORM_WALL_SE
local f,abs=math.floor,math.abs
local ink=C.ink
-- 56 x 18 local units. Two independent passes keep the keeper inside the rails.
for _,front in ipairs({false,true}) do
  I.start(96,84,18,30,{"piles","deck","fittings"})
  local function post(i,s,light)
    local x,y=i-s*9,f((i+s*9)/2)
    for a=-2,2 do
      D(x+a,y-4,x+a,y+7,abs(a)==2 and ink or a<=0 and C.timber_mid or C.timber_dark,a<=0 and left or right)
      P(x+a,y-5,abs(a)==2 and ink or C.ochre_light,top)
      P(x+a,y-2,C.coal_mid)
      P(x+a,y+7,C.water_sun,top)
    end
    if light then
      D(x,y-6,x,y-17,ink)
      D(x-1,y-6,x-1,y-17,C.ochre_mid)
      D(x-3,y-16,x+3,y-16,ink)
      for a=-2,2 do
        D(x+a,y-22,x+a,y-17,abs(a)==2 and ink or C.ochre_light,left,abs(a)<2 and C.emit_core or nil)
        P(x+a,y-22,ink)
        P(x+a,y-23+f(abs(a)/2),C.copper_mid,top)
      end
      D(x-1,y-24,x+1,y-24,ink)
      P(x,y-25,C.ochre_light)
    end
  end
  if not front then
    for i=12,56,22 do post(i,-1,i==56) end
    I.layer("deck")
    for i=0,56 do
      for j=-9,9 do
        local x,y=i-j,f((i+j)/2)
        if j==9 or i==56 then
          D(x,y,x,y+4,ink)
          D(x,y+1,x,y+3,j==9 and C.timber_mid or C.timber_dark,j==9 and left or right)
        end
        local grain=L.hash(f(i/4),f(j/7),26)%11
        local c=i%4==0 and C.timber_mid or i%4==1 and C.ochre_light or grain<3 and C.canyon_dust or C.ochre_mid
        if i%4==2 and abs(j)==7 then c=C.timber_dark end
        P(x,y,c,top)
      end
    end
    I.layer("fittings")
    -- A strapped crate at the shoreward corner leaves the walking lane clear.
    for x=-7,7 do
      local h=f((7-abs(x))/2)
      local y=3+h
      local c=x<=0 and C.timber_warm or C.timber_mid
      D(18+x,y-7-h*2,18+x,y,ink,x<0 and left or right)
      if abs(x)<7 then
        D(18+x,y-6,18+x,y-1,(abs(x)==2 or abs(x)==5) and C.coal_mid or c,x<=0 and left or right)
        D(18+x,y-7-h*2,18+x,y-7,C.ochre_mid,top)
        if x<0 then P(18+x,y-7,C.ochre_light,top) end
      end
    end
    -- Rope coils between the two far chocks. Access to the vessel stays open.
    for i=12,34 do
      local d=math.sin((i-12)*math.pi/22)
      P(i+9,f((i-9)/2)+f(2.5*d)-4,C.timber_dark)
      P(i+9,f((i-9)/2)+f(2.5*d)-5,C.ochre_light)
    end
  else
    for i=12,56,22 do post(i,1,false) end
    I.layer("fittings")
    for i=12,34 do
      P(i-9,f((i+9)/2)-4,ink,left)
      P(i-9,f((i+9)/2)-5,C.ochre_light,top)
    end
    -- Mooring line wrapped around the last bollard.
    D(44,30,49,30,C.ochre_light)
    D(44,31,49,31,C.timber_warm)
    D(44,32,49,32,C.ochre_light)
  end
  I.export(front and "rail" or "pier")
end
