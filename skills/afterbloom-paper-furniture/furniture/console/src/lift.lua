-- One rolling panel carried by twin constant-length crossing supports.
-- Display, crossbar and rear guides advance from the same height sample.
local dir=app.fs.filePath(debug.getinfo(1,'S').source:sub(2))
local picture=dofile(app.fs.joinPath(dir,'twilight.lua'))
local abs,min,max,sin,cos,pi,floor,sqrt=math.abs,math.min,math.max,math.sin,math.cos,math.pi,math.floor,math.sqrt
local function flat(c)return function()return c end end
local function round(x)return floor(x+.5)end
local M={positions={0,1,2,3,4,5,6,7,8,10,12,14,16,18,20,22,24,26,28,30,32,34,36,38,40,42,44,45,46,47,48,49},
  bar_length=62,first_lit=36,last=59}
function M.state(index)
  local h=M.positions[min(32,index+1)]
  return h,min(5,max(0,index-31)),max(0,index-M.first_lit)%24
end
function M.geometry(travel)
  local low,high=29.2,31.48+travel
  local half=.5*sqrt(M.bar_length^2-(high-low)^2)
  return low,high,half
end
local function pivot(r,s,f,h,radius)
  r.wall('f',f,s-radius,s+radius,h-radius,h+radius,6,function(x,z,u)
    local d=(s-x)^2+(h-z)^2
    if d>radius^2 then return end
    if d>(radius-.81)^2 then return 67 end
    if d<.76 then return 34 end
    return z>=h and 92 or 82
  end,-1)
end
local function support(r,travel)
  local low,high,w=M.geometry(travel)
  local slope=(high-low)/(2*w)
  local thick=1.38*sqrt(1+slope*slope)
  -- Two matte tracks, sliders and a brass axle. Each channel occupies
  -- a separate depth interval behind the rolling glass.
  for _,z in ipairs({low,high})do
    r.wall('f',-8.15,-33,33,z-1.22,z+1.21,6,function(t,h)
      return h>z+.64 and 91 or h<z-.36 and 67 or 81
    end,-1)
  end
  for sign=-1,1,2 do
    local f=sign==1 and -8.52 or -10.15
    local function mid(s)return .5*(low+high)+sign*s*slope end
    r.wall('f',f,-w,w,function(s)return mid(s)-thick end,function(s)return mid(s)+thick end,6,
      function(s,z,nx)
        local d=(z-mid(s))/thick
        if d<-.43 then return 67 end
        if d>.47 then return nx<0 and 92 or 91 end
        return sign<0 and 82 or 91
      end,-1)
    pivot(r,w*sign,f-.18,high,1.86)
    pivot(r,-w*sign,f-.18,low+.67,1.94)
  end
  pivot(r,0,-10.67,(low+high)*.5,2.21)
end
local function backing(r,travel)
  if travel<1 then return end
  local lift=32.52+travel
  -- The front panel is unrolled from the feed slot. There is no rigid
  -- screen intersecting the cabinet floor when it retracts.
  local function rear(s,z,nx)
    local edge=abs(s)
    if edge>40.32 or lift-z<.96 then return 67 end
    if edge>38.74 then return nx<0 and 82 or 81 end
    if z<37 then return 67 end
    if edge<31.9 and lift-z<6.35 then return 81 end
    if z<41.4 then return 81 end
    local g=lift-z+.13*s
    if g<13.2 then return 82 end
    if g>15.4 and g<17 and s<14 then return 82 end
    if g>31.1 and g<34.5 then return 66 end
    return 81
  end
  r.wall('f',-6.75,-41.67,41.67,32.76,lift,5,rear,-1)
  for i=-1,1,2 do
    r.wall('s',i*41.67,-6.8,-5.53,32.63,lift,5,function(t,z,u)
      if z<=35 or lift-z<2 then return 67 end
      return u>.05 and 81 or 91
    end,i)
  end
  r.wall('f',-5.62,-41.68,41.68,32.9,lift,5,flat(67),1)
  for h=34,lift,.77 do r.shadow(-41.66,-6.71,41.66,-5.36,h) end
end
local function glass(r,h,level,phase)
  if r.fy<0 or h<4 then return end
  local lit=level>0
  local slot=34.38
  for x=0,79 do
    local s=x-39.5
    for y=0,44 do
      local z=31+h-y
      if z>=slot then
        local f=-5.5
        local xx,yy=r.project(s,f,z)
        local row=round(yy)
        local depth=r.PY+(s*r.sy+f*r.fy)*.5-row
        local k
        if lit then
          k=picture(x,y,level,phase)
        else
          local reflect=x*r.sx+(r.sy>0 and 1 or -1)*(.76*y+.18*h)
          k=66
          if reflect<24 then k=81 end
          if reflect>=24 and reflect<32 or reflect>=36 and reflect<38 then k=82 end
          if y>12 and y>h-11 then k=67 end
        end
        r.pixel(round(xx),row,depth,7,k,0,1,0)
      end
    end
  end
end
function M.draw(r,index)
  local h,level,phase=M.state(index)
  backing(r,h)
  support(r,h)
  glass(r,h,level,phase)
  -- A flush top rail seals the opening when the screen is parked.
  local z=h+34
  r.box(-42.0,-11.83,42.0,-5.15,z-1.98,z,5,
    function(t,hh,l,lo,hi) return hh-lo<1.46 and 67 or l<0 and 91 or 81 end,
    function(s,f)
      if abs(s)>40.5 or f< -10.87 then return 81 end
      if f>-6.06 then return 91 end
      if f>=-6.7 and s<28 and s> -21 then return 91 end
      return 82
    end)
  r.shadow(-42.0,-11.83,42.0,-5.15,z)
  -- The little front indicator is the only light on the parked unit.
  r.wall('f',16.58,-1.28,1.28,19.52,21.08,4,
    function(t,hh)
      if index==0 then return 84 end
      if level==0 then return 64 end
      return hh<20 and 83 or 27
    end,1)
end
return M
