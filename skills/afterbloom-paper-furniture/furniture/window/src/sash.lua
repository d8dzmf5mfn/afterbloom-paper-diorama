local root=app.fs.filePath(debug.getinfo(1,'S').source:sub(2))
local function read(n)return dofile(app.fs.joinPath(root,n..'.lua'))end
local H,reflect=read('hinges'),read('glass')
local floor,abs,min,max,cos,sin=math.floor,math.abs,math.min,math.max,math.cos,math.sin
local function fixed(c)return function()return c end end
local function jamb_light(u,z,nx,ny,lo,hi,axis,sign)
  local high=nx<0
  if axis=='u' then return high and 16 or 15 end
  local edge=min(z-lo,hi-z)
  if edge<.78 then return hi-z<.78 and 34 or 15 end
  if u<1 or u>30.6 then return 15 end
  if u>28.2 and u<29.3 and z>34 and z<51 then return high and 17 or 16 end
  if sign<0 then return high and 33 or 16 end
  return high and 33 or 17
end
local function bar(t,z,nx,ny,lo,hi,axis,sign)
  if axis=='u' then return nx>0 and 15 or 16 end
  if z-lo<.62 then return 15 end
  if hi-z<.7 then return nx<0 and 34 or 17 end
  return nx<0 and 33 or 16
end
local function latch_metal(x,y,q)
  local lit=-.5*x-.9*y+.18*q
  return lit<-.46 and 14 or lit<-.03 and 32 or lit<.36 and 34 or lit<.71 and 35 or 65
end
local function iron(t,z,nx,ny,lo,hi)
  if z-lo<.94 then return 1 end
  if hi-z<.85 then return 46 end
  return 2
end
local function handle(m,side,key)
  local mid=33.3
  if side<0 then
    m.box(28.1,3.63,30.48,4.57,31.41,35.44,6,iron,fixed(45))
    m.box(28.2,4.55,30.44,5.48,32.09,33.7,6,iron,fixed(33))
    return
  end
  m.box(27.82,3.63,31.12,4.65,29.9,36.82,6,iron,fixed(34))
  for k=0,11 do m.bead(29.3,4.61+.16*k,mid,1.46,6,latch_metal) end
  for k=0,32 do
    local dist=k*.218
    local h=mid-sin(key)*dist
    local u=29.3+cos(key)*dist
    m.bead(u,6.91+.21*sin(k*.095),h,k<26 and 1.02 or 1.41,6,latch_metal)
  end
end
local function hinge(m)
  for _,z in ipairs({15,51.62}) do
    for j=0,50 do
      local h=z-4.13+.165*j
      local v=abs(h-z)
      local radius=(v>3.44 or v<.55) and 1.39 or 1.04
      m.bead(0,0,h,radius,6,function(x,y,q)
        if v>3.47 then return y>.2 and 32 or x>.2 and 34 or 35 end
        if v<.64 then return 15 end
        return x<-.1 and 46 or 2
      end)
    end
    m.box(.37,-.34,3.83,.29,z-1.85,z+1.85,6,iron,fixed(46))
    m.bead(2.68,-.38,z,.87,6,latch_metal)
  end
end
local function leaf(r,t,side)
  local data,theta,key=H.basis(t,side)
  local m=r.space(table.unpack(data))
  local owner=side>0 and 4 or 3
  -- Outer and inner rails, two tall stiles, a narrow muntin and two
  -- shorter glazing bars. Each moving frame has twelve real edges.
  m.box(.12,.21,4.21,3.65,7.56,58.8,owner,jamb_light,fixed(34))
  m.box(27.40,.21,31.58,3.65,7.56,58.8,owner,jamb_light,fixed(34))
  m.box(4.19,.21,27.43,3.65,7.56,12.16,owner,jamb_light,fixed(34))
  m.box(4.19,.21,27.43,3.65,54.9,58.8,owner,jamb_light,fixed(34))
  m.box(14.94,.55,16.91,3.41,12.11,54.95,owner,bar,fixed(34))
  for _,z in ipairs({25.83,40.6}) do
    m.box(4.19,.45,27.43,3.44,z-1.06,z+1.06,owner,bar,fixed(34))
  end
  -- Keep glazing behind the bars but ahead of the rear bevel.
  local light=reflect(m,side,theta)
  m.wall('d',1.94,4.02,27.62,11.85,55.23,5,light,m.by>=0 and 1 or -1)
  if side==1 then
    m.box(29.43,-.68,33.47,.20,7.65,58.7,owner,
      function(t,z,nx,ny,lo,hi,axis)
        if axis=='u' or t>32.51 then return 15 end
        return nx<0 and 34 or 17
      end,fixed(34))
  end
  hinge(m)
  handle(m,side,key)
end
return function(r,t)
  leaf(r,t,-1)
  leaf(r,t,1)
end
