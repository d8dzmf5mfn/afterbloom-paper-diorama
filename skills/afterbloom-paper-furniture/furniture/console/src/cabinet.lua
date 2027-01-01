-- Horizon. s follows the veneer, f points through the grille and z rises
-- from the floor. The low cabinet is independent of the moving display.
local abs,min,max,sin,cos,pi,floor,sqrt=math.abs,math.min,math.max,math.sin,math.cos,math.pi,math.floor,math.sqrt
local function fixed(c)return function()return c end end
local function foot(r,i,j)
  -- A single bent length of dark metal under each end. Feet kick outwards
  -- and narrow at the ground. A short brass ferrule catches the light.
  for k=0,65 do
    local z=k*.20-4
    local u=(z+4)/13
    local s,f=i*(53.8-u*5.5),j*(14.34-u*3.5)
    local w=1.63+.61*u
    local function color(x,y)
      if z< -3.43 then return 66 end
      if z< -1.67 then return x<.15 and 35 or 33 end
      if z>7.38 then return 67 end
      return x<-.27 and 91 or x<.10 and 82 or 81
    end
    r.turning(s,f,z,w,.18,1,color)
    if k%2==0 then r.shadow_turn(s,f,z,w+.19) end
  end
end
local function grain(s,f)
  if abs(s)>56.3 then return s<0 and 34 or 17 end
  if abs(f)>15.8 then return 34 end
  -- Narrow recessed guide for the panel and its scissor support.
  if abs(s)<42.53 and f>=-12.34 and f<=-4.61 then return end
  if abs(s)<44 and f>-13.28 and f<-2.77 then return 16 end
  local c=17
  if f>9.32 or f<-12.2 then c=33 end
  if f>3.6+.72*sin((s+9)*.14) and f<7.53+.93*sin(s*.12) then c=33 end
  if f>=-1.4 and f<1.38-.016*s+.6*sin(s*.13) then c=33 end
  local d=abs(s+31)*.18+abs(f-9.5)
  if d<2.2 then return 16 end
  if d<3.37 then return 34 end
  if s< -14 and d<4.71 then return 17 end
  if f< -5 and abs(s)>47 and abs(s)<51 then c=16 end
  if s>8 and s<45 and abs(f-10.4-.037*s-.7*sin(s*.15))<.81 then c=34 end
  if s>15 and s<53 and abs(f-8.65-.045*s)<.83 then c=16 end
  if s<18 and s> -12 and abs(f-12.34+.057*s)<.73 then c=17 end
  if s<10 and s> -46 and abs(f-1.72-.84*sin(s*.14))<.78 then c=34 end
  if s> -49 and s< -23 and abs(f+1-.8*sin(s*.19))<.54 then c=16 end
  return c
end
local function side(f,z,nx)
  local light=nx<0
  if z<10.8 or z>30 then return light and 32 or 15 end
  if abs(f)>14.76 then return light and 33 or 16 end
  local d=f-.19*z
  if abs(f+.49*sin(z*.24)+6)<1.06 and z<22.2 then return light and 16 or 15 end
  if f>9 and f<11 and z>16 then return light and 34 or 17 end
  if d> -3.4 and d< -.41 then return light and 17 or 16 end
  if abs(d+7.8)<.8 and z>16.7 then return light and 17 or 16 end
  return light and 33 or 16
end
local function rear(s,z,nx)
  local a=abs(s)
  local light=nx<0
  if a>54.5 or z<11.3 or z>29.8 then return light and 16 or 15 end
  if a>52.86 or z<12.8 or z>28.6 then return 14 end
  if a<17.1 and z<24.3 and z>14.9 then
    if a>15.9 or z>22.8 or z<16 then return 81 end
    if s<-8 and z<20.4 and z>17.7 then return 91 end
    if s>1.2 and s<6.3 and z<20.1 and z>17.5 then return 82 end
    if s>9.4 and s<13 and z>17 and z<20.7 then return 45 end
    return 67
  end
  if a>25 and a<48 and z>19.9 and z<27.2 then
    if (z-20)%3<1.3 then return 81 end
    return 15
  end
  if a>48 and a<50.4 and abs(z-15)<1.3 then return 46 end
  if a<3 and z>25.8 and z<27.6 then return 14 end
  return light and 16 or 15
end
local function grille(s,z,nx)
  local a=abs(s)
  local d=min(20.65-a,z-11.05,30.25-z)
  if d<.9 then return 1 end
  if d<1.8 then return nx<0 and 91 or 82 end
  -- Twin dark drivers just behind one woven speaker cloth.
  local v=sqrt((a-11.9)^2+(z-20.7)^2)
  local c=81
  if v<5.8 then c=66 end
  if v<4.51 then c=67 end
  if v<2.81 then c=81 end
  if v>4.13 and v<5.44 then c=z>21.51 and 91 or 82 end
  if v>=4.46 and v<5.62 and z>24.14 and (s<0 and a>11.78 or s>0 and a<12.24) then c=92 end
  if v<1.56 and z>20.6 then c=82 end
  if v>5.7 and z>26 then c=82 end
  if a<2.45 and z>14.5 and z<16.43 then c=46 end
  if a<4.2 and z>20 and z<21.3 then c=82 end
  return c
end
-- A solid outer shell with a recessed front between the top and plinth.
local function walnut(r)
  for j=-1,1,2 do
    r.wall('s',57*j,-15.5,15.5,9.2,31.5,2,side,j)
    r.box(j*55.47-1.49,-16.22,j*55.47+1.49,16.22,9.77,31.5,2,
      function(f,z,nx,l,h,axis)
        if axis=='s' then return side(f,z,nx) end
        return nx<0 and 17 or 16
      end,fixed(16))
    -- Front louvers each have a recessed dark line, a face and one
    -- bevel. Their pitch and overall bookmatched grain survive rotation.
    for k=0,7 do
      local mid=(23.83+4.08*k)*j
      local width=1.56
      local function fluting(t,z,nx,lo,hi,axis)
        local a=abs(t-mid)
        if axis=='s' then return nx<0 and 32 or 15 end
        if z>28.96 or z<11.64 then return nx<0 and 16 or 31 end
        if a>1.12 then return nx<0 and 33 or 16 end
        if (t-mid)*r.sx<-.44 then return nx<0 and 34 or 17 end
        if (k==1 or k==6) and z>18 and z<25 then return nx<0 and 17 or 16 end
        return nx<0 and 33 or 32
      end
      r.box(mid-width,15.5,mid+width,16.86,10.93,30.14,3,fluting,fixed(33))
    end
  end
  r.wall('f',-16,-55,55,9.83,31.68,2,rear,-1)
  r.wall('f',15.52,-55,55,9.85,31.38,3,fixed(14),1)
  r.wall('f',16.35,-20.65,20.65,11.05,30.25,4,grille,1)
  r.flat(-57,-16,57,16,10.3,2,fixed(15))
  r.box(-57.45,-16.43,57.45,16.65,8.34,10.48,2,
    function(t,z,nx)return z<9.08 and 14 or nx<0 and 33 or 16 end,fixed(17))
  -- Top lip and overhanging edges. A dark liner surrounds the display
  -- channel and leaves a continuous 1-unit shadow line under the veneer.
  local function edge(t,z,nx)
    if z<31.55 then return 15 end
    if z>33.45 then return nx<0 and 34 or 17 end
    return nx<0 and 17 or 16
  end
  r.box(-57.85,-16.76,57.85,17.18,30.59,34,2,edge,grain)
  r.flat(-43.52,-12.83,43.52,-3.22,31.21,5,fixed(67))
  for side=-1,1,2 do
    local f=side>0 and -4.6 or -12.35
    r.wall('f',f,-43.34,43.34,31,34,5,fixed(81),-side)
    r.wall('s',42.53*side,-12.33,-4.62,31,34,5,fixed(81),-side)
  end
end
return function(r)
  for i=-1,1,2 do for j=-1,1,2 do foot(r,i,j) end end
  r.box(-52.27,-13.8,52.27,13.8,6.72,8.38,1,fixed(81),fixed(82))
  walnut(r)
  for h=9,34,2 do r.shadow(-57.5,-16.7,57.5,17.12,h,1.15) end
end
