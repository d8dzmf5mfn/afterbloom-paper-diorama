-- Local u runs along a hinged leaf from its hinge to the meeting stile.
-- Positive d runs from the outer face toward the brass catch indoors.
local sin,cos,pi,max,min=math.sin,math.cos,math.pi,math.max,math.min
local function smooth(x)
  x=max(0,min(1,x))
  return x*x*(3-2*x)
end
local H={pivot=32,pin=-5.45,swing=99,last=32}
function H.phase(t,side)
  local key=smooth(t/5)
  -- The leaf carrying the overlap must clear its neighbour first.
  local start=side>0 and 5 or 9
  local finish=side>0 and 28 or 32
  local a=smooth((t-start)/(finish-start))
  return a*H.swing*pi/180,key*pi*.5
end
function H.basis(t,side)
  local theta,lever=H.phase(t,side)
  local c,s=cos(theta),sin(theta)
  return {side*H.pivot,H.pin,-side*c,-s,-side*s,c},theta,lever
end
function H.world(t,side,u,d)
  local p=H.basis(t,side)
  return p[1]+p[3]*u+p[5]*d,p[2]+p[4]*u+p[6]*d
end
return H
