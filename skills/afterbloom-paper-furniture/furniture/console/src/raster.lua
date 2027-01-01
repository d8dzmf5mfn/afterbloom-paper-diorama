-- Native 20-unit cottage projection. Equal quarter turns share the same lighting.
-- At a given pixel, x+z is not a valid sort key. Invert the 2:1 camera
-- at the surface height, then keep the highest intersection on that ray.
local floor,sqrt,max,min,abs,ceil=math.floor,math.sqrt,math.max,math.min,math.abs,math.ceil
local function round(x)return floor(x+.5)end
local function sign(x)return x<0 and -1 or 1 end
local W,H=224,176
-- The floor lies four units beneath the case's construction datum.
local PX,PY=112,120
local riser=4
local view={{1,0},{0,1},{-1,0},{0,-1}}
local function new(turn)
  local ax,ay=table.unpack(view[turn+1])
  local sx,fx,sy,fy=ax-ay,-ay-ax,ax+ay,ax-ay
  local r={W=W,H=H,PX=PX,PY=PY,ground=PY+riser,sx=sx,fx=fx,sy=sy,fy=fy,turn=turn}
  local pixels,cast
  function r.begin()
    pixels,cast={},{}
    return pixels,cast
  end
  function r.project(s,f,h)
    return PX+s*sx+f*fx,PY+.5*(s*sy+f*fy)-h
  end
  local function fragment(x,y,h,part,col,u,v,w)
    if not col then return end
    local k=y*W+x
    local prev=pixels[k]
    if prev and prev.h>h+.001 then return end
    pixels[k]={h=h,p=part,c=col,u=u,v=v,w=w}
  end
  r.fragment=fragment
  function r.pixel(x,y,z,part,c,ns,nf,nh)
    fragment(x,y,z,part,c,(ns*sx+nf*fx)*.707107,(ns*sy+nf*fy)*.707107,nh)
  end
  function r.dot(s,f,h,part,col,ns,nf,nz)
    local x,y=r.project(s,f,h)
    fragment(round(x),round(y),h,part,col,(ns*sx+nf*fx)*.707107,(ns*sy+nf*fy)*.707107,nz)
  end
  -- Emitter for flat rectangles. Resolve the colour in material coordinates.
  function r.flat(s0,f0,s1,f1,h,part,brush)
    local x0=ceil(PX+min(sx*s0,sx*s1)+min(fx*f0,fx*f1))
    local x1=floor(PX+max(sx*s0,sx*s1)+max(fx*f0,fx*f1))
    local y0=ceil(PY+.5*(min(sy*s0,sy*s1)+min(fy*f0,fy*f1))-h)
    local y1=floor(PY+.5*(max(sy*s0,sy*s1)+max(fy*f0,fy*f1))-h)
    for x=x0,x1 do
      local a=(x-PX)*.5
      for y=y0,y1 do
        local d=y-PY+h
        local s,f=a*sx+d*sy,a*fx+d*fy
        if s>=s0 and s<=s1 and f>=f0 and f<=f1 then
          local c=brush(s,f)
          fragment(x,y,h,part,c,0,0,1)
        end
      end
    end
  end
  -- Vertical faces have one fixed material coordinate and one such that
  -- it changes at exactly one unit per pixel. Both face directions share
  -- the same half-slope and do not drift apart on the opposite camera.
  function r.wall(axis,k,t0,t1,h0,h1,part,brush,side)
    local e=axis=='s'
    local cx,cy,tx,ty
    if e then cx,cy,tx,ty=sx,sy,fx,fy else cx,cy,tx,ty=fx,fy,sx,sy end
    if side*cy<0 then return end
    local dx,dy=cx*side*.7071,cy*side*.7071
    for x=ceil(PX+k*cx+min(t0*tx,t1*tx)),floor(PX+k*cx+max(t0*tx,t1*tx)) do
      local t=(x-PX-k*cx)*tx
      local top=PY+(k*cy+t*ty)*.5
      local lo=type(h0)=='function' and h0(t) or h0
      local hi=type(h1)=='function' and h1(t) or h1
      for y=round(top-hi),round(top-lo) do
        local z=min(hi,max(lo,top-y))
        local c,nz=brush(t,z,dx,lo,hi,axis,side)
        fragment(x,y,z,part,c,dx,dy,nz or 0)
      end
    end
  end
  function r.box(a,b,A,B,h,H,part,flank,crown)
    r.wall('s',a,b,B,h,H,part,flank,-1)
    r.wall('s',A,b,B,h,H,part,flank,1)
    r.wall('f',b,a,A,h,H,part,flank,-1)
    r.wall('f',B,a,A,h,H,part,flank,1)
    if crown then r.flat(a,b,A,B,H,part,crown) end
  end
  -- Orthographic floor projection of a rectangular horizontal section.
  -- The offset follows the soft upper-left daylight of the other furniture.
  function r.shadow(a,b,A,B,h,rad)
    h=h+riser
    local l=round(PX-h*.46)
    local t=round(PY+riser+h*.17)
    for x=ceil(min(a*sx,A*sx)+min(b*fx,B*fx)),floor(max(a*sx,A*sx)+max(b*fx,B*fx)) do
      for y=ceil(.5*(min(a*sy,A*sy)+min(b*fy,B*fy))),floor(.5*(max(a*sy,A*sy)+max(b*fy,B*fy))) do
        local s,f=x*sx*.5+y*sy,x*fx*.5+y*fy
        if s>=a and s<=A and f>=b and f<=B then
          if not rad or max(0,rad-min(s-a,A-s))^2+max(0,rad-min(f-b,B-f))^2<=rad^2 then
            local key=(y+t)*W+x+l
            cast[key]=min(cast[key] or 999,h)
          end
        end
      end
    end
  end
  function r.shadow_turn(s,f,h,radius)
    local x,y=r.project(s,f,-riser)
    h=h+riser
    x=x-h*.46;y=y+h*.17
    for j=ceil(y-radius*.707),floor(y+radius*.707) do
      local half=sqrt(max(0,radius*radius*2-4*(y-j)^2))
      for i=ceil(x-half),floor(x+half) do
        local key=j*W+i
        cast[key]=min(cast[key] or 999,h)
      end
    end
  end
  -- A solid of revolution. Resolve the front-most arc of each ring.
  function r.turning(s,f,h,radius,slope,part,brush)
    local x,y=r.project(s,f,h)
    local width=radius*1.41421356
    for i=ceil(x-width),floor(x+width) do
      local u=(i-x)/width
      local v=sqrt(max(0,1-u*u))
      local j=round(y+v*width*.5)
      fragment(i,j,h,part,brush(u,v,h,slope),u,v,slope)
    end
  end
  return r
end
return new
