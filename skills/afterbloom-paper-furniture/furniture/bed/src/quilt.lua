-- Cloth is sampled by arc length. The upper flap bends around a
-- cloth-width crease then drapes under gravity. No frame is a flipped
-- or sheared image of another, and the stitched pattern never slides.
local dir=app.fs.filePath(debug.getinfo(1,'S').source:sub(2))
local print=dofile(app.fs.joinPath(dir,'stitches.lua'))
local sin,cos,abs,min,max,pi,ceil,floor=math.sin,math.cos,math.abs,math.min,math.max,math.pi,math.ceil,math.floor
local function sat(a)return min(1,max(0,a))end
local function smooth(a)a=sat(a);return a*a*(3-2*a)end
local function round(a)return floor(a+.5)end
local function profile(v)
  local a=abs(v)
  local sign=v<0 and -1 or 1
  local radius=7.45
  local t=min(pi*.5,max(0,(a-19.9)/radius))
  local skirt=max(0,a-19.9-radius*pi*.5)
  local fall=radius*(1-cos(t))+skirt
  local f=(min(19.9,a)+radius*sin(t))*sign
  return f,fall,sign*sin(t),cos(t),.92-.38*smooth((a-21.4)/9.2)
end
local function hinge(v)return -3.9+.41*sin(.152*v) end
local function loft(u,v)
  local a=abs(v)
  local scallop=.57*cos((u-3)*.286)+.38*cos((v+.42)*.31)
  local soft=1-sat((a-16)/14)
  local d=abs(u-22)+abs(v)
  local seam=abs(d-15.6)<.84 and -.46 or 0
  return 28.28+scallop*(.33+.56*soft)+seam-.48*sat((u-32)/8)
end
local function spread(u,v)
  local side=v<0 and -1 or 1
  local drape=smooth((abs(v)-23)/12)
  local curl=.52*sin(u*.48+.3*side)+.34*sin(u*.93)
  return side*drape*(.25+.17*curl)
end
local function fixed(r)
  for iv=-148,148 do
    local v=iv*.25
    local f,fall,nf,nz,skin=profile(v)
    local h=hinge(v)
    local ends=42.82-1.43*smooth((abs(v)-26)/10)
    local count=ceil((ends-h)*4.4)
    for step=0,count do
      local u=h+(ends-h)*step/count
      local base=loft(u,v)
      local z=base-fall
      local g=f+spread(u,v)
      local crease=.145*sin((u-3)*.286)
      local ns=crease+.46*smooth((u-39.8)/3.0)
      local light=-.67*(r.sx*ns+r.fx*nf)+.36*(nz-1)+.08*sin(v*.30)
      if abs(v)>37-.56*cos(.53*u)-.72 then z=z+.26 end
      local col=print.field(u,v,abs(v)>29,light)
      if step==count then col=60 end
      if abs(v)>36.48 then col=69 end
      r.dot(u,g+skin*nf,z+skin*nz,5,col,ns,nf,nz)
      if step==count or abs(iv)==148 then
        for d=-skin,skin,.24 do
          r.dot(u,g+d*nf,z+d*nz,5,d<0 and 69 or 60,step==count and 1 or 0,nf,-.21)
        end
      end
    end
  end
end

local shade={[4]=37,[38]=37,[37]=36,[36]=19,[19]=18,[18]=45,
  [83]=24,[24]=60,[25]=24,[60]=69,[71]=83,[35]=33,[89]=90,[30]=42,[42]=41,[29]=41}
local function shade_cloth(c)return shade[c] or c end
local function bend(l,angle,radius,wave)
  -- Follow a circular fold until its tangent meets the loose tail, then
  -- integrate a second gentle curvature through the non-rigid free edge.
  local arc=min(l,angle*radius)
  local phi=arc/radius
  local ds=-radius*sin(phi)
  local dz=radius*(1-cos(phi))
  local free=l-arc
  if free>.00001 then
    local a=wave/17.5
    local finish=phi+free*a
    if abs(a)<.0001 then
      ds=ds-free*cos(phi)
      dz=dz+free*sin(phi)
    else
      ds=ds-(sin(finish)-sin(phi))/a
      dz=dz+(cos(phi)-cos(finish))/a
    end
    phi=finish
  end
  return ds,dz,phi
end
local function lift(r,time)
  local mask={}
  for iv=-148,148 do
    local v=iv*.25
    local f,fall,nf,nz,skin=profile(v)
    local h=hinge(v)
    local L=17.65+.56*cos(.13*v)+.30*sin(.29*v)
    -- The leading corner lifts first. The crease travels towards the foot
    -- as the loose end turns. Most of the duvet remains on the mattress.
    local lag=sat(.49-.49*v/37+.15*sin(.14*v-.23))
    local t0=.212*lag
    local land=.714+.174*lag
    local alpha=smooth((time-t0)/(land-t0))
    local settle=sin(sat((time-land)/.137)*pi)*.52
    local swing=sin(alpha*pi)
    local wind=.55*sin(.118*v+.48)+.53*(v/37)
    local angle=max(0,min(pi,alpha*pi+swing*(.52+wind*.36)))
    local radius=1.64+swing*(1.47+.51*sin(.12*v))
    local arcWave=-swing*(1.55+.51*wind)
    local pin=(L-4.83)*(1-alpha)^1.12
    local steps=ceil(L*5.45)
    for k=0,steps do
      local a=k/steps
      local l=L*a
      local u=h-l
      local ds,dz,phi=bend(max(0,l-pin),angle,radius,arcWave)
      ds=ds-min(l,pin)
      local liftup=sin(phi)
      local flat=cos(phi)
      local side=smooth((abs(v)-19)/16)
      local high=dz+settle*a*(.87-.23*sin(.24*v))
      local roll=smooth((l-pin)/5)
      local float=high*.25*side*roll
      local ns=liftup*nz
      local up=flat*nz
      local z=loft(h+ds,v)-fall+high-float+.42*sin(.42*v+alpha*pi)*roll*swing
      local g=f+spread(u,v)+(v<0 and -1 or 1)*(side*(alpha*roll*1.5+swing*a*.51))
      local s=h+ds
      -- The thickness turns over with the material. The wrap at each
      -- side hangs outside the rail even as the inside face comes up.
      for sideSign=-1,1,2 do
        local dx=sideSign*ns
        local dv=sideSign*nf
        local dh=sideSign*up
        local light=-.58*(r.sx*dx+r.fx*dv)+.18*(dx*r.sy+dv*r.fy)+.48*(dh-1)
        local reverse=sideSign<0
        local c=print.binding(u,v,L-l,reverse,light)
        if l<1.4 and time>.52 and not reverse then c=60 end
        if abs(v)>36.68 then c=60 end
        r.dot(s+skin*dx,g+skin*dv,z+skin*dh,6,c,dx,dv,dh)
      end
      if k==steps or abs(iv)==148 then
        for thickness=-skin,skin,.19 do
          local c=k==steps and (thickness<0 and 16 or 76) or 69
          r.dot(s+thickness*ns,g+thickness*nf,z+thickness*up,6,c,-flat,nf,liftup)
        end
      end
      if abs(v)<24.25 and high>.10 then
        local x,y=r.project(s,g,25.82)
        local height=z-25.82
        local xx,yy=round(x-height*.36),round(y+height*.13)
        if xx>=0 and yy>=0 and xx<r.W and yy<r.H then mask[yy*r.W+xx]=shade_cloth end
      end
    end
  end
  return mask
end
return {fixed=fixed,lift=lift}
