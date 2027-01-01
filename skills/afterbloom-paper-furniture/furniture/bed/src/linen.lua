-- Rounded cotton ticking, stitched piping and a single deep linen pillow.
local min,max,abs,sin,cos,sqrt,pi=math.min,math.max,math.abs,math.sin,math.cos,math.sqrt,math.pi
local function norm(x,y)return sqrt(x*x+y*y)end
local function clamp(x)return min(1,max(0,x))end
local function distance(s,f)
  local a=max(0,abs(s)-39.8)
  local b=max(0,abs(f)-20.3)
  return 4.2-norm(a,b)
end
local function tuck(s,f)
  local z=0
  if s<-3.5 then
    local y=abs(f)
    if y>13 and y<23 then z=.39*cos(.68*(s+.48*f))*(y-13)/10 end
    if s<-10 and abs(f)<12 then z=z+.22*sin(f*.36+s*.19) end
  end
  return z
end
local function ticking(r)
  r.box(-43.62,-24,43.62,24,16.46,22.28,3,
    function(_,z,u)return z<18 and 18 or u<0 and 37 or 19 end,function()return 37 end)
  -- Rolled edge around all four corners. Resolve each surface in bed space.
  for f=-24.5,24.5,.28 do
    for s=-44,44,.28 do
      local d=distance(s,f)
      if d>0 then
        local round=clamp((2.55-d)/2.55)
        local z=25.8-2.72*(1-sqrt(max(.001,1-round*round)))+tuck(s,f)
        local c=38
        local side=f>0 and 1 or -1
        local shade=s*r.sx+f*r.fx
        local a=abs(f)
        if d<2.7 then c=shade>7 and 36 or 37 end
        if d<1.1 then c=shade>7 and 19 or 36 end
        if a>14 and abs(s+14.3-.3*(a-14))<.78 then c=37 end
        if a>17 and abs(s+9+.23*(a-19))<.77 then c=36 end
        if s< -22.5 and a<20.3 and (s+33.2)^2+(.69*f)^2<173 then c=19 end
        if s<-40.5 then c=36 end
        if a>21 and s< -18 then c=37 end
        if d>3.2 and s<-4.9 and s>-12 and abs(f-6+.66*(s+5))<1.12 then c=4 end
        r.dot(s,f,z,3,c,0,round*side,1-round*.74)
      end
    end
  end
  for side=-1,1,2 do
    r.wall('f',24.48*side,-41.4,41.4,17.52,23.57,3,function(s,z,u)
      if z<18.5 then return 18 end
      if z<20.6 then return u<0 and 36 or 19 end
      if z<21.48 then return u<0 and 38 or 37 end
      if s< -35 and s> -39 and z>21 then return 19 end
      return u<0 and 37 or 36
    end,side)
  end
end
local function pillow(r)
  -- A skew of just over one source pixel across the long seam keeps
  -- the stuffed pillow from reading as a second rectangular mattress.
  for side=-1,1,2 do
    for u=-1,1,.018 do
      for v=-1,1,.011 do
        local a,b=abs(u),abs(v)
        local edge=min((1-a)*10.7,(1-b)*19.7)
        local shift=v*.86+.41*sin(v*3.14)
        local s=-33.42+u*(10.05-.68*v*v+.65*b^6)+shift
        local f=18.7*v+.92*sin(u*2.7)*b*b
        local loft=((1-u^2)*(1-v^2))^.45
        local pinch=(a*b)^3
        local crease=abs((a-.76)-(b-.69)*.41)
        local trough=(crease<.117 and a>.55 and b>.41) and 1.17 or 0
        local z=28.65-u*1.67+pinch*2.63+side*(side>0 and 7.64 or 2.18)*loft
        if side==1 then z=z-trough end
        local ns,nf=u*.7+.22,v*.61
        local nx=ns*r.sx+nf*r.fx
        local c=side<0 and 19 or 38
        if side>0 then
          if nx<-.27 then c=4 end
          if nx>.39 or a>.77 or b>.84 then c=37 end
          if nx>.76 then c=36 end
          if u>.89 then c=36 end
          if a<.48 and b<.64 then c=4 end
          if abs(b-.66)<.08 and a<.56 then c=38 end
          if trough>0 then c=nx>.12 and 19 or 36 end
          if a*b>.82 then c=38 end
          -- Simple flax stripe and a single darker thread at the hems.
          if b>.772 and b<.85 and a<.93 then c=nx>.36 and 90 or 89 end
          if b>.856 and b<.893 and a<.91 then c=nx>.32 and 19 or 36 end
        end
        if side>0 and u>.28 and u<.65 and abs(v-.37-(u-.44)*.6)<.07 then c=37 end
        if side>0 and u<-.42 and u>-.79 and abs(v+.27-(u+.61)*.37)<.063 then c=37 end
        if edge<.44 then c=side>0 and 36 or 18 end
        r.dot(s,f,z,4,c,ns,nf,side*(1-.55*max(a,b)))
      end
    end
  end
end
return function(r)
  ticking(r)
  pillow(r)
end
