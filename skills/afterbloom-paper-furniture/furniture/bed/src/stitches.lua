-- One eight-point star on teal cotton. Cloth coordinates u and v
-- remain fixed to the weave, even through the moving turn-back.
local sin,cos,abs,min,max,pi,sqrt,floor=math.sin,math.cos,math.abs,math.min,math.max,math.pi,math.sqrt,math.floor
local navy,deep,dusk,teal,jade,sky=68,69,60,24,83,25
local function star(x,y)
  local radius=sqrt(x*x+y*y)
  if radius>14.4 then return end
  local i=floor(math.atan(y,x)*4/pi+.5)
  local theta=pi*i/4
  local a=x*cos(theta)+y*sin(theta)
  local b=-x*sin(theta)+y*cos(theta)
  local edge=14.3-a-abs(b)*2.415
  if edge<0 then return end
  if abs(x)+abs(y)<3.85 then
    if abs(x)+abs(y)<1.66 then return 65 else return 35 end
  end
  if i%2==0 then
    if edge<.95 then return 41 end
    return b<-.01 and 29 or 42
  end
  if edge<1.18 then return 57 end
  return b<-.01 and 30 or 38
end
local function field(u,v,side,light)
  local a,b=abs(v),u-22
  local x=abs(b)
  local r=abs(v)+x
  local accent=star(b*1.085,v*1.085)
  if accent then return accent end
  -- Four small champagne stitches at the corners of the star block.
  if abs(x-10.6)+abs(a-10.6)<2.58 then return 89 end
  if r<14.42 then return teal end
  if a>35 then return side and dusk or deep end
  if a>33.4 then return light<-.4 and 32 or 35 end
  if a>30.2 then return light<-.4 and 60 or 24 end
  if a>28.8 then return light<-.3 and 90 or 89 end
  if a>26.25 then
    local pin=(u+4)%10
    if abs(pin-4.6)+abs(a-27.64)<1.81 then return light<-.3 and 76 or 29 end
    return dusk
  end
  if a>24 then
    if a<25.1 then return light<-.2 and teal or jade end
    return light<-.1 and dusk or teal
  end
  if a>19.3 or u>38.6 then
    local d=min(24-a,42.84-u)
    if d<1.27 then return light<-.42 and deep or dusk end
    if d<2.92 then return d<1.95 and jade or 71 end
    return teal
  end
  local c=jade
  if (x>=14.55 and a<13.6) or a>=14.4 and x<14.8 then c=teal end
  if x>=14.8 and a>=14.5 then c=83 end
  if u<13 and abs(v)>10 and abs(v)<14 and v>0 and abs(u-10+.53*(v-11))<1.06 then c=24 end
  if u<6.7 then
    c=24
    if u<2.54 then c=83 end
    if u>3 and u<4.82 then c=25 end
  end
  if u>36 and u<37.8 then c=83 end
  if a>16.25 and a<17.46 then c=25 end
  if light<-.29 then return c==24 and 60 or 24 end
  if light>.44 then return c==24 and 25 or 71 end
  return c
end
local function binding(u,v,dist,reverse,light)
  local shade=light<-.26 or abs(v)>25.6
  local dark=light<-.66
  if dist<.75 then return dark and 14 or shade and 45 or 89 end
  if dist<2.07 then return shade and 76 or 41 end
  if dist<4.76 then
    if dark then return 40 end
    if dist<3.15 then return shade and 41 or 29 end
    return shade and 78 or 30
  end
  if dist<5.7 then return shade and 90 or 37 end
  if dist<6.9 then return dark and 18 or shade and 36 or 4 end
  if dist<8.3 then return shade and 60 or 24 end
  if not reverse then
    if abs(v)>29.5 then return dark and 60 or 24 end
    return light<-.17 and 24 or 83
  end
  if dist<9.7 then return shade and 19 or 89 end
  if dark or abs(v)>31 then return 19 end
  if shade then return 36 end
  return light>.39 and 4 or 38
end
return {field=field,binding=binding}
