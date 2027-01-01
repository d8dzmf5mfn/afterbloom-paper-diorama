-- The oak frame is built once per direction. Its four corner posts,
-- cheeks, tenoned rails and panel backs have the same location in every pose.
local abs,sin,cos,pi,min,max,floor=math.abs,math.sin,math.cos,math.pi,math.min,math.max,math.floor
local oak={1,14,15,16,17,33,34,35}
local function wood(a)return oak[max(1,min(8,floor(a+.5)))]end
local function fixed(n)return function()return n end end
local function spin(r,x,y,sections,part)
  for i=2,#sections do
    local h,a,light=table.unpack(sections[i-1])
    local top,b=table.unpack(sections[i])
    local slope=(a-b)/(top-h)
    local steps=math.ceil(max(top-h,abs(b-a))*6.5)
    for j=0,steps do
      local t=j/steps
      local z,rad=h+t*(top-h),a+(b-a)*t
      local function tint(u,v)
        local c=light-1.46*u+.37*v+.93*min(1,max(-1,slope))
        if u>.82 then c=c-.86 end
        if u<-.78 then c=c-.46 end
        return wood(c)
      end
      r.turning(x,y,z,rad,slope,part,tint)
      if j%4==0 or j==steps then r.shadow_turn(x,y,z,rad) end
    end
  end
end
local function post(r,sign,side)
  local s,f=46.25*sign,26.5*side
  local h=sign<0 and 44 or 26.25
  local function paint(t,z,u)
    local d=abs(t)>36 and t-s or t-f
    local light=4.96-u*1.13
    if z>h-1.2 or z<10.15 then light=light-1.1 end
    if abs(d)>2.18 then light=light-.82 end
    if (d<-.8 and d> -1.92 and z>18 and z<h-3) then light=light+.9 end
    if abs(d-.86)<.44 and z>14 and z<24 then light=light-.89 end
    -- A pegged joint at the bed rail.
    if d*d+(z-13.5)^2<1.7 then return (z<13.4 and 33 or 14) end
    return wood(light)
  end
  r.box(s-2.75,f-2.7,s+2.75,f+2.7,8.85,h,2,paint,fixed(33))
  spin(r,s,f,{{0,2.2,2},{1,2.78,4.7},{2.6,2.93,4.7},{4.1,2.03,2.9},
    {5.2,1.73,4.53},{7.3,2.06,4.85},{8.15,2.72,4.22},{9,2.75,3.45},{9.6,2.42}},1)
  for z=9,h,2 do r.shadow_turn(s,f,z,2.76) end
  -- A carved collar, a short neck and an acorn cap.
  r.box(s-3.08,f-3.14,s+3.08,f+3.14,h-.57,h+.94,2,
    function(_,z,u)return z<h and 15 or u<0 and 34 or 17 end,fixed(34))
  spin(r,s,f,{{h+.85,2.04,3.7},{h+1.9,1.55,4.5},{h+2.75,2.36,5.65},
    {h+4.21,2.65,5.55},{h+5.2,2.36,5.42},{h+6.45,1.05,5.7},{h+6.71,.04}},2)
end
local function rail(r,sign)
  local function hollow(x)return 8.95+2.28*max(0,1-(x/41)^2)^.72 end
  local function face(x,h,u,lo)
    local d=h-lo
    if d<.8 then return 14 end
    if d<1.85 then return u<0 and 17 or 16 end
    if h>=16.5 then return 15 end
    if abs(x)>41.6 then return 15 end
    local c=u<0 and 5 or 4.0
    if abs(h-13.75-.45*sin(x*.28))<.47 and x<1 then c=c-.98 end
    if h>15.2 and x< -8 then c=c+.66 end
    return wood(c)
  end
  for i=0,12 do
    r.wall('f',sign*(23.35+i*.26),-44,44,hollow,17.75,1,
      i==12 and face or fixed(14),sign)
  end
  r.wall('f',23.35*sign,-44,44,10,17.75,1,fixed(14),-sign)
  r.flat(-44,min(23.35*sign,26.47*sign),44,max(23.35*sign,26.47*sign),17.75,1,fixed(33))
end
local function panel(r,which)
  local head=which<0
  local s=which*46.25
  local function crest(f)
    local a=abs(f)
    if head then
      return 43+8.92*(.5+.5*cos(a*pi/24.5))^1.21+.6*cos(a*.39)
    end
    return 25.47+1.28*cos(a*pi/14.6)
  end
  local function sweep(f)return 9+3.36*cos(f*pi/48) end
  local function face(t,z,u,lo,hi)
    local a=abs(t)
    local back=which*r.sy>0
    local light=u<0 and 5.43 or 4.36
    local gap=hi-z
    if z<lo+1.03 then return 14 end
    if z<lo+2.01 then return u<0 and 34 or 17 end
    if a>22.93 or gap<.86 then return 15 end
    if gap<1.66 then return 16 end
    if gap<2.72 then return u<0 and 33 or 17 end
    if z<16 then return wood(light-.55) end
    -- A quiet pair of recessed panels either side of a wider centre leaf.
    local seam=abs(a-(head and 12 or 14.5))
    if seam<.71 and gap>3 and z>16.6 then return 15 end
    if seam<1.65 and gap>3 and z>16.6 then return wood(light+.93) end
    if head and a<11 and gap>3.5 and z>18 then
      local x=t
      local y=z-41.7
      if not back then
        -- A brass lozenge and two short leaves cut into the centre rail.
        local line=abs(x)*.8+abs(y)
        if line<3.1 then return line<1.57 and 35 or line<2.34 and 33 or 31 end
        if a>4.1 and a<9 and abs(y-.44*(a-5.7))<.88 then return a>6 and 34 or 33 end
      else
        if z<21 then return z<19.04 and 31 or 17 end
        if abs(t+3+sin(z*.33))<.52 and z>24 and z<39 then light=light-.85 end
      end
    end
    if z<17.4 and gap>4.5 then return 31 end
    if abs(z-20-.68*sin(t*.23))<.64 and (a>7.6 or t<0) then light=light-.75 end
    if head and a>15.8 and a<18.2 and z>26 and z<37 then light=light+.59 end
    if a>21.4 or gap<4.14 then light=light-.7 end
    return wood(light)
  end
  for sign=-1,1,2 do r.wall('s',s+1.63*sign,-24.7,24.7,sweep,crest,2,face,sign) end
  for f=-24.7,24.75,.22 do
    local z=crest(f)
    local slope=(crest(f-.12)-crest(f+.12))/.24
    for n=-2.42,2.46,.2 do
      local bevel=max(0,abs(n)-1.58)
      local cap=z+1.82-bevel*.87
      local c=(n*r.sx< -1.84 or abs(f)>22.6) and 33 or (n*r.sx>1.15 and 33 or 34)
      if n*r.sx<-.6 and n*r.sx> -1.83 and f*r.fy<15 then c=35 end
      r.dot(s+n,f,cap,2,c,n*.22,slope,1)
      r.dot(s+n,f,z,2,17,0,0,-1)
    end
    for sign=-1,1,2 do
      for h=z-.24,z+1.15,.24 do
        local c=(h<z+.12 and 15 or (sign*r.sx<0 and 33 or 17))
        r.dot(s+2.44*sign,f,h,2,c,sign,slope,.24)
      end
    end
    for d=-1.63,1.65,.33 do
      r.dot(s+d,f,sweep(f),2,14,0,0,-1)
    end
  end
end

return function(r)
  for sign=-1,1,2 do
    for j=-1,1,2 do post(r,sign,j) end
    rail(r,sign)
    panel(r,sign)
  end
  -- The slats support the mattress at 16.4. The opaque underside
  -- remains visible in the small recesses between the rails.
  r.box(-44,-24,44,24,14.2,16.45,1,fixed(14),fixed(16))
  for h=14,29,3 do r.shadow(-47.8,-26,47.8,26,h,3.45) end
  for h=18,47,2 do r.shadow(-48.25,-25,-44.5,25,h) end
  for h=23,29,2 do r.shadow(44.5,-25,48.25,25,h) end
end
