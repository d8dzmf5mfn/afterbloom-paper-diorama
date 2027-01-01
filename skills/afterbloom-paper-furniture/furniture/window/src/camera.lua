-- Local axes s (along the sill), f (positive indoors), z (up).
-- Project every face of every rigid part from its own orthonormal basis.
-- For a fixed screen pixel the nearest intersection is the one highest
-- above the datum. This also applies when a sash passes edge-on.
local ceil,floor,abs,min,max,sqrt=math.ceil,math.floor,math.abs,math.min,math.max,math.sqrt
local function round(x)return floor(x+.5)end
local turns={{1,0},{0,1},{-1,0},{0,-1}}
local function camera(turn)
  local a,b=table.unpack(turns[turn+1])
  local sx,fx,sy,fy=a-b,-b-a,a+b,a-b
  local W,H,PX,PY=224,176,112,122
  local r={W=W,H=H,PX=PX,PY=PY,sx=sx,fx=fx,sy=sy,fy=fy,inside=fy==1,turn=turn}
  local pixels
  function r.begin()
    pixels={}
    return pixels
  end
  function r.project(s,f,z)return PX+s*sx+f*fx,PY+(s*sy+f*fy)*.5-z end
  local function fragment(x,y,z,part,c,u,v,w)
    if not c then return end
    local k=y*W+x
    local prev=pixels[k]
    if prev and prev.z>z+.0001 then return end
    pixels[k]={z=z,p=part,c=c,u=u,v=v,w=w}
  end
  function r.space(s,f,us,uf,ds,df)
    local X,Y=r.project(s,f,0)
    local ax,ay=us*sx+uf*fx,us*sy+uf*fy
    local bx,by=ds*sx+df*fx,ds*sy+df*fy
    local det=ax*by-bx*ay
    assert(abs(abs(det)-2)<.0001)
    local m={ax=ax,ay=ay,bx=bx,by=by}
    function m.world(u,d,h)return s+u*us+d*ds,f+u*uf+d*df,h end
    function m.point(u,d,h,part,c,nu,nd,nz)
      local x,y=X+ax*u+bx*d,Y+.5*(ay*u+by*d)-h
      fragment(round(x),round(y),h,part,c,(nu*ax+nd*bx)*.707107,(nu*ay+nd*by)*.707107,nz)
    end
    function m.wall(axis,k,t0,t1,h0,h1,part,brush,sign)
      local ex,ey,tx,ty=bx,by,ax,ay
      if axis=='u' then ex,ey,tx,ty=ax,ay,bx,by end
      if ey*sign<.000001 or abs(tx)<.000001 then return end
      local ox=X+k*ex
      local nx,ny=sign*ex*.707107,sign*ey*.707107
      local lo,hi=min(t0*tx,t1*tx),max(t0*tx,t1*tx)
      for x=ceil(ox+lo-.001),floor(ox+hi+.001) do
        local t=max(t0,min(t1,(x-ox)/tx))
        local oy=Y+.5*(k*ey+t*ty)
        local bottom=type(h0)=='function' and h0(t) or h0
        local top=type(h1)=='function' and h1(t) or h1
        if bottom and top and bottom<=top then
          for y=round(oy-top),round(oy-bottom) do
            local z=min(top,max(bottom,oy-y))
            local c,nz=brush(t,z,nx,ny,bottom,top,axis,sign)
            fragment(x,y,z,part,c,nx,ny,nz or 0)
          end
        end
      end
    end
    function m.top(a,d,A,D,z,part,brush)
      local x0=ceil(X+min(ax*a,ax*A)+min(bx*d,bx*D)-.001)
      local x1=floor(X+max(ax*a,ax*A)+max(bx*d,bx*D)+.001)
      local y0=round(Y+.5*(min(ay*a,ay*A)+min(by*d,by*D))-z)
      local y1=round(Y+.5*(max(ay*a,ay*A)+max(by*d,by*D))-z)
      for x=x0,x1 do
        for y=y0,y1 do
          local u=((x-X)*by-2*(y-Y+z)*bx)/det
          local v=(2*(y-Y+z)*ax-(x-X)*ay)/det
          if u>=a-.001 and u<=A+.001 and v>=d-.001 and v<=D+.001 then
            fragment(x,y,z,part,brush(u,v),0,0,1)
          end
        end
      end
    end
    function m.box(a,d,A,D,h,H,part,face,cap)
      m.wall('d',d,a,A,h,H,part,face,-1)
      m.wall('d',D,a,A,h,H,part,face,1)
      m.wall('u',a,d,D,h,H,part,face,-1)
      m.wall('u',A,d,D,h,H,part,face,1)
      if cap then m.top(a,d,A,D,H,part,cap) end
    end
    -- Turned pin heads, handle and small wrought parts.
    function m.bead(u,d,h,rad,part,brush)
      local x,y=X+ax*u+bx*d,Y+.5*(ay*u+by*d)-h
      for i=ceil(x-rad),floor(x+rad) do for j=ceil(y-rad),floor(y+rad) do
        local l,t=(i-x)/rad,(j-y)/rad
        local k=1-l*l-t*t
        if k>=0 then
          local q=sqrt(k)
          local nz=.5*q-.866025*t
          fragment(i,j,h+nz*rad,part,brush(l,t,q),l,.866025*q+.5*t,nz)
        end
      end end
    end
    return m
  end
  r.frame=r.space(0,0,1,0,0,1)
  return r
end
return camera
