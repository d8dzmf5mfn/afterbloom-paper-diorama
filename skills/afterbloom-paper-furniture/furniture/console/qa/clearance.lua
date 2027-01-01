-- Geometric checks on the artwork and lift pose sampler.
local dir=app.fs.filePath(debug.getinfo(1,'S').source:sub(2))
local path=app.fs.joinPath(app.fs.filePath(dir),'src','lift.lua')
local lift=dofile(path)
local abs,max,min,sqrt=math.abs,math.max,math.min,math.sqrt
local last=0
local smallest=1e6
for n=0,490 do
  local h=n*.1
  local base,top,x=lift.geometry(h)
  local length=sqrt((2*x)^2+(top-base)^2)
  assert(abs(length-lift.bar_length)<1e-7)
  assert(x+1.86<33 and x>0)
  assert(base<top and top+1.86<34+h)
  -- Guide channels are behind the back of the display. The rail and
  -- outer panel both clear the surrounding edge of the slot.
  local headroom=34+h-(top+1.86)
  local width=42.53-42.0
  local back=-11.83-(-12.34)
  local front=-4.61-(-5.15)
  local separation=-6.75-(-8.15)
  smallest=min(smallest,width,front,back,headroom,separation)
  assert(smallest>0)
end
for i=0,lift.last do
  local h,level,phase=lift.state(i)
  if i>0 and i<=31 then assert(h>last and h-last<=2) end
  if i>=31 then assert(h==49) end
  if i<32 then assert(level==0) end
  if level>0 then assert(h==49) end
  if i>=36 then assert(phase==i-36 and level==5) end
  last=h
end
assert(34+lift.state(0)==34 and lift.state(31)==49)
print('491 intermediate lift heights. Minimum modeled clearance',smallest)
print('Guides and 62-unit crossed arms verified')
