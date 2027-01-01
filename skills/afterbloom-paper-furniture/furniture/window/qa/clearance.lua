-- Trace the leaves and the lever in local space, not in silhouette.
-- Separate wooden parts via the axes of both oriented rectangles.
local dir=app.fs.filePath(debug.getinfo(1,'S').source:sub(2))
local H=dofile(app.fs.joinPath(app.fs.filePath(dir),'src','hinges.lua'))
local abs,min,max,sqrt,sin,cos=math.abs,math.min,math.max,math.sqrt,math.sin,math.cos
local function block(x,y,X,Y,t,k)
  local o={}
  for _,p in ipairs({{x,y},{X,y},{X,Y},{x,Y}}) do
    if k then p={H.world(t,k,p[1],p[2])} end
    o[#o+1]=p
  end
  return o
end
local function span(a,x,y)
  local lo,hi=math.huge,-math.huge
  for _,p in ipairs(a) do
    local t=x*p[1]+y*p[2]
    lo,hi=min(lo,t),max(hi,t)
  end
  return lo,hi
end
local function gap(a,b)
  local best=-math.huge
  for _,p in ipairs({a,b}) do
    for n=1,2 do
      local x,y=p[n][1]-p[n+1][1],p[n][2]-p[n+1][2]
      local len=sqrt(x*x+y*y)
      local l,h=span(a,x/len,y/len)
      local L,A=span(b,x/len,y/len)
      best=max(best,l-A,L-h)
    end
  end
  return best
end
local function point_distance(x,y,t,k,minU,maxU,minD,maxD)
  local p=H.basis(t,k)
  local u,d=(x-p[1])*p[3]+(y-p[2])*p[4],(x-p[1])*p[5]+(y-p[2])*p[6]
  return sqrt(max(0,minU-u,u-maxU)^2+max(0,minD-d,d-maxD)^2)
end
local jamb={}
for k=-1,1,2 do
  jamb[#jamb+1]=block(32.45*k,-4.75,40.71*k,6.14)
  jamb[#jamb+1]=block(30.35*k,-.85,33.36*k,3.98)
  jamb[#jamb+1]=block(31.97*k,-5.70,33.12*k,-4.69)
end
local stats={}
local function record(k,x)
  stats[k]=min(stats[k] or math.huge,x)
end
local far,depth=0,0
for frame=0,32*20 do
  local t=frame/20
  local a,key=H.phase(t,1)
  local b=H.phase(t,-1)
  assert(b<=a+.00001 and a>=0 and a<=H.swing*math.pi/180+.00001)
  if key<math.pi*.5-.00001 then assert(a==0 and b==0) end
  local left=block(.12,.21,31.58,3.65,t,-1)
  local right=block(.12,.21,31.58,3.65,t,1)
  local strip=block(29.43,-.68,33.47,.20,t,1)
  record('meeting stiles',gap(left,right))
  record('rebate',gap(strip,left))
  for _,q in ipairs({left,right,strip}) do
    for _,piece in ipairs(jamb) do record('jamb and stops',gap(q,piece)) end
    for _,p in ipairs(q) do
      far=max(far,abs(p[1]))
      depth=max(depth,-p[2])
    end
  end
  for k=-1,1,2 do
    local x,y=H.world(t,k,0,0)
    assert(abs(x-H.pivot*k)<1e-6 and abs(y-H.pin)<1e-6)
  end
  -- The moving lever turns over the fixed receiver before opening.
  for j=0,32 do
    local length=j*.218
    local r=(j<26 and 1.02 or 1.41)/sqrt(2)
    local u=29.3+cos(key)*length
    local d=6.91+.21*sin(j*.095)
    local x,y=H.world(t,1,u,d)
    record('lever and keeper',point_distance(x,y,t,-1,28.1,30.48,3.63,5.48)-r)
    record('lever and left leaf',point_distance(x,y,t,-1,.12,31.58,.21,3.65)-r)
  end
end
record('sill',7.56-6.4)
record('transom rail',59.65-58.8)
for _,k in ipairs({'sill','transom rail','meeting stiles','rebate','jamb and stops','lever and keeper','lever and left leaf'}) do print(k,stats[k]) end
print('Leaf span from centre',far,'Exterior depth',depth)
for k,d in pairs(stats) do assert(d>0,k..' '..d) end
assert(depth<40 and far<44)
print('641 positions verified through full travel')
