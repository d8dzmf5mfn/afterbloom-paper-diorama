-- Honey oak casing. The frame is a complete object with two finished
-- faces, a rounded sill, a small pair of brackets and a fixed headlight.
local sin,cos,pi,sqrt,min,max,abs,floor=math.sin,math.cos,math.pi,math.sqrt,math.min,math.max,math.abs,math.floor
local function flat(c)return function()return c end end
local ramp={1,14,15,16,17,33,34,35}
local function tone(t)return ramp[max(1,min(8,floor(t+.5)))]end
local function sill(m)
  local function face(t,z,nx,ny,lo,hi)
    if z<lo+.9 then return 14 end
    if z>hi-.93 then return nx<.1 and 34 or 17 end
    local light=5.35-nx*1.39
    if z>2.5 and z<3.46 then light=light-.98 end
    if t>4 and t<27 and z>3.5 and z<4.76 then light=light+.82 end
    return tone(light)
  end
  local function deck(s,f)
    local a,b=abs(s),abs(f)
    if a>42.6 or b>10.3 then return 35 end
    if a>40 or b>8.45 then return 34 end
    if a>31 and b<7.61 then return 16 end
    if f>5.95 and a<16 then return 35 end
    if f>-2.8 and f<-.65 then return 17 end
    if a>22 and f>4 and f<5.3 then return 17 end
    return 34
  end
  m.box(-39,-6,39,6,-1.6,1.4,1,function(t,h,x)return x>.0 and 15 or 16 end,flat(16))
  m.box(-41,-8.65,41,9.2,.4,3.4,1,face,flat(33))
  m.box(-43.4,-10.4,43.4,11.3,3.25,6.4,1,face,deck)
  for i=-1,1,2 do
    local u=31.8*i
    -- Matched corbels stop under the fixed sill and never enter the swing.
    m.box(u-3.1,-5.1,u+3.1,5.4,-7.35,1,1,function(t,h,x)
      if h< -6.12 or h> -2 then return 15 end
      if h< -5 then return x<0 and 33 or 17 end
      return x<0 and 17 or 16
    end,flat(15))
    for side=-1,1,2 do
      for depth=0,12 do
        local y=side*(4.5+.284*depth)
        local low= -6+.46*depth
        m.wall('d',y,u-2.2,u+2.2,low,.75,1,function(t,h,x)
          return h<low+.87 and (x<0 and 33 or 17) or 16
        end,side)
      end
    end
  end
end
local function jamb(m,sign)
  local function pair(a,b)return min(sign*a,sign*b),max(sign*a,sign*b) end
  local function grain(t,h,nx,ny,lo,hi,axis)
    local u=abs(t)
    local level=5.52-nx*1.17
    if axis=='u' then
      if t< -3.4 or t>4.77 then return 15 end
      if abs(t-1.3)<.56 and h<34 and h>16 then level=level-.81 end
      if t>-2.9 and t< -1.25 and h>33 and h<54 then level=level+.8 end
      level=level-.32
    else
      if u<33.55 then return 15 end
      if u<34.75 then return nx>.2 and 17 or 34 end
      if u>38.7 then return 16 end
      if abs(u-36.1+.36*sin(h*.26))<.52 and h>14 and h<34 then return 16 end
      if h<11 or h>56 then level=level-.62 end
      if u>37 and h>40 then level=level+.69 end
    end
    return tone(level)
  end
  local a,b=pair(32.45,39.65)
  m.box(a,-4.75,b,5.31,6.38,64.8,1,grain,flat(34))
  -- Stops are on the inside of the opening. The leaves swing outdoors.
  local u,v=pair(30.35,33.36)
  m.box(u,-.85,v,3.98,6.39,60.1,1,function(t,z,nx)return nx>.1 and 15 or 16 end,flat(33))
  -- Outside weather strip immediately behind the hinge barrel. The
  -- closed leaf passes the strip with clearance rather than daylight.
  local aa,bb=pair(31.97,33.12)
  m.box(aa,-5.7,bb,-4.69,6.43,59.7,1,flat(15),flat(17))
  -- Bronze butt plates mortised into the outdoor jamb. The hinge pin
  -- is fixed in this cheek while the other strap turns with the stile.
  local bolt,edge=pair(32.02,36.56)
  for _,z in ipairs({15,51.62}) do
    m.box(bolt,-5.6,edge,-4.68,z-1.57,z+1.57,1,function(t,h,x)
      if h<z-.58 then return 1 end
      if abs(abs(t)-35.13)<.71 and abs(h-z)<.82 then return 34 end
      return 2
    end,flat(46))
  end
  local c,d=pair(32.46,40.71)
  for _,base in ipairs({6.42,57.2}) do
    m.box(c,-4.74,d,6.14,base,base+3.32,1,function(t,z,nx)
      if z<base+.89 then return 15 end
      return nx<0 and 33 or 16
    end,flat(34))
  end
end
-- An arched transom with a six-ray amber sun in a sea-green fan.
local function light(x,h)
  local z=h-64.2
  local u=abs(x)
  local dist=sqrt(x*x+(z*1.82)^2)
  if dist>=32.65 then return 15 end
  if dist>30.58 then return u<22 and 35 or 33 end
  if z<1.03 then return 32 end
  if dist>28.84 then return 69 end
  local rho=sqrt((x*.89)^2+(z*1.31)^2)
  if rho<6.82 then
    if rho>5.45 then return z>2 and 33 or 32 end
    if rho>4.26 then return 62 end
    return (z>2.37 and x<1) and 65 or 64
  end
  local angle=math.atan(z*1.82,x)
  local ray=angle*6/pi
  local t=ray-floor(ray)
  local strand=abs(t-.5)
  if strand>.445 and rho>8 or strand>.407 and rho<=8 then return 69 end
  if dist<13.4 then return (u<8 and 35 or 85) end
  if strand<.125 and dist<24.8-4.25*abs(3-ray)/3 then return 65 end
  if dist<18.6 then return 89 end
  if dist<23.35 then return 83 end
  if dist<26.72 then return (math.floor(ray)%2==0 and 24 or 25) end
  return 60
end
local function head(m)
  local function arch(x)return 66.38+20.25*max(0,1-(abs(x)/40)^2)^.85 end
  local function infill(x,z,u,v,lo,hi)
    local margin=hi-z
    if margin<.91 then return 31 end
    local a=abs(x)
    local span=sqrt(a*a+max(0,1.82*(z-64.2))^2)
    if span<=32.3 then return 14 end
    if span<34.6 then return 32 end
    if a>36.9 then return 16 end
    if margin<2.36 then return u<0 and 33 or 17 end
    return u<0 and 17 or 16
  end
  for side=-1,1,2 do
    m.wall('d',side*4.55,-40,40,64.17,arch,1,function(x,z,u,v,lo,hi)
      local span=sqrt(x*x+(1.82*(z-64.2))^2)
      if span<=32.65 then return end
      return infill(x,z,u,v,lo,hi)
    end,side)
    m.wall('d',side*4.55,-32.65,32.65,64.17,arch,2,function(x,z)
      if x*x+(1.82*(z-64.2))^2<=32.65^2 then return light(x,z) end
    end,side)
    -- Raised lip around the leaded light. Its angle follows the arc.
    for i=0,168 do
      local a=i*pi/168
      local x,z=33.3*cos(a),64.5+18.37*sin(a)
      m.point(x,side*4.98,z,2,i<27 and 33 or 34,cos(a)*.49,side,sin(a)*.67)
    end
  end
  for side=-1,1,2 do
    m.wall('u',40*side,-4.58,4.58,64.05,66.4,1,function(t,h,nx)return nx<0 and 17 or 16 end,side)
  end
  -- A solid end closes the mitre at either spring of the arch.
  for sign=-1,1,2 do
    local a,A=min(sign*39.5,sign*41.85),max(sign*39.5,sign*41.85)
    m.box(a,-5.82,A,5.82,65.26,67.48,1,function(t,h,nx)
      return h<66.36 and 15 or nx<0 and 33 or 16
    end,flat(33))
  end
  -- Continuous rounded wood cap with a narrow groove beneath it.
  for i=0,322 do
    local x=-41.85+i*83.7/322
    local z=arch(x)
    local slope=(arch(x-.34)-arch(x+.34))/.68
    for f=-6,6,.23 do
      local left=f*m.bx
      local h=z+2.65-.89*max(0,abs(f)-4.7)
      local c=left< -4.35 and 35 or left>4.4 and 33 or 34
      if f>.95 and f<2.65 and x<2 and x> -28 then c=33 end
      if f<1 and f> -1.27 and x>12 then c=35 end
      m.point(x,f,h,1,c,slope,f*.035,1)
    end
    for j=-1,1,2 do
      for k=-.58,1.93,.2 do
        m.point(x,5.81*j,z+k,1,k<.33 and 15 or m.bx*j<0 and 33 or 17,slope,j,.14)
      end
    end
  end
  local function cross(t,z,nx)
    if z<60.6 then return 14 end
    if z<61.8 then return 16 end
    if z>63.55 then return 34 end
    if abs(t)>34 then return 16 end
    return nx<0 and 33 or 17
  end
  m.box(-40.25,-4.7,40.25,5.48,59.65,64.36,1,cross,flat(34))
end
return function(r)
  local m=r.frame
  sill(m)
  jamb(m,-1)
  jamb(m,1)
  head(m)
end
