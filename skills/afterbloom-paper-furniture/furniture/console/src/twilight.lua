-- An original miniature for the 80 x 45 display. Every colour is drawn
-- in display coordinates. Only the little boat and the water are animated.
local cos,sin,pi,abs,max,min,floor=math.cos,math.sin,math.pi,math.abs,math.max,math.min,math.floor
local function round(v)return floor(v+.5)end
local function line(x,points)
  for i=3,#points,2 do
    if x<=points[i] then
      local t=(x-points[i-2])/(points[i]-points[i-2])
      return round(points[i-1]+t*(points[i+1]-points[i-1]))
    end
  end
  return points[#points]
end
local ridge1={0,14,5,12,9,13,14,11,19,15,22,14,26,16,33,11,36,13,39,16,44,19,51,21,57,19,63,15,66,16,71,11,79,13}
local ridge2={0,15,7,17,11,16,15,17,20,19,27,21,33,20,40,22,48,24,52,24,57,21,62,20,70,17,73,18,79,15}
local ridge3={0,18,9,20,15,22,21,23,26,25,38,26,57,26,62,24,68,22,76,20,80,18}
local sunx,suny=50,15
local function sky(x,y)
  local c=y<4 and 59 or y<9 and 95 or y<14 and 53 or y<18 and 29 or y<21 and 30 or 64
  if y==4 and (x<8 or x>57) then c=59 end
  if y==8 and x>33 and x<73 then c=53 end
  -- A few horizontal cloud shelves with a warm lower edge.
  if (y==5 and x>10 and x<20) or (y==6 and x>=7 and x<=25) then c=53 end
  if y==7 and x>=4 and x<=27 then c=30 end
  if y==7 and x>28 and x<=32 then c=53 end
  if y==10 and (x>=62 and x<=78 or x>51 and x<56) then c=30 end
  if y==9 and x>=66 and x<76 then c=29 end
  if y==12 and x>=37 and x<45 then c=30 end
  if y==16 and x>=39 and x<58 then c=30 end
  local disk=(x-sunx)^2+(y-suny)^2
  if disk<=26 then c=disk>19 and 64 or 65 end
  if y>=line(x,ridge1) then
    c=95
    if (x<9 or x>=65) then c=59 end
    if x>33 and x<40 and y<=line(x,ridge1)+1 then c=54 end
    if x>12 and x<19 and y==line(x,ridge1) then c=53 end
  end
  if y>=line(x,ridge2) then c=(x<42 or x>59) and 60 or 59 end
  if y>=line(x,ridge3) then c=66 end
  return c
end
local function water(x,y,t)
  local h=y-25
  local c=h<2 and 94 or h<6 and 25 or h<12 and 24 or h<17 and 60 or 66
  local shimmer=round(2.1*sin(t+h*1.66)+1.2*cos(h*.81-t))
  local gap=abs(x-sunx-shimmer)
  if gap<13-h*.21 and h<14 and (h%3==1 or h==0) then c=h<5 and 30 or 53 end
  if gap<7.9-h*.15 and h<17 and h%4~=3 then c=h<7 and 64 or 29 end
  if gap<3.3-h*.08 and h<17 and h%3~=2 then c=h<=7 and 65 or 64 end
  if h==0 and x>=38 and x<=57 then c=65 end
  if h==2 and x<14 or h==3 and x>61 and x<76 then c=60 end
  -- Stagger the wavelets, keeping the brightest clusters under the sun.
  local dx=x+round(sin(t+y)*1.7)
  if h==4 and dx>=22 and dx<=28 or h==6 and dx>=14 and dx<=21 then c=94 end
  if h==8 and dx>=59 and dx<68 or h==11 and dx>=20 and dx<28 then c=25 end
  if h==13 and dx>=45 and dx<51 or h==9 and dx>=13 and dx<16 then c=30 end
  if h==15 and dx>21 and dx<34 or h==16 and dx>=39 and dx<44 then c=24 end
  if h==17 and dx>=50 and dx<=57 then c=53 end
  if h==17 and dx>=16 and dx<=32 or h==19 and dx>=34 and dx<43 then c=60 end
  if h<5 and x<15-h*2 or x>73+h*.86 and h<9 then c=60 end
  return c
end
local function sail(x,y,t)
  local u=x-31-round(sin(t)*1.64)
  local h=y-34-round(cos(t*2+.2)*.6)
  if h>=0 and h<=1 and abs(u)<7-h*1.76 then return 67 end
  if h==-1 and u>=-4 and u<=3 then return 15 end
  if h>=-12 and h<0 and u==0 then return 66 end
  if h>=-11 and h<=-2 and u>=1 and u<=(12+h)*.48 then return h< -7 and 65 or 35 end
  if h>=-12 and h<=-2 and u<=-1 and -u<=1+(12+h)*.53 then
    return u< -3 and 89 or 4
  end
  if h==2 and u>=-5 and u<=4 or h==4 and u>=-3 and u<=1 then return 66 end
  if h==3 and u<0 and u>=-3 then return 89 end
end
local function tree(x,y,pos,base,height)
  local h=base-y
  if h<0 or h>height then return end
  local d=abs(x-pos)
  if d<.68 then return 67 end
  if h<2 then return end
  local w=(height-h)*.238+((height-h)%4)*.37
  if d<=w then return (h>height*.33 and x>pos and d>w-1.42) and 68 or 67 end
end
local function picture(x,y,t)
  if x<16 then
    local c=tree(x,y,3,38,23) or tree(x,y,10,39,14)
    if c then return c end
  end
  if x>65 then
    local c=tree(x,y,77,40,20) or tree(x,y,71,41,12)
    if c then return c end
  end
  if x<26 and y>34+.39*x+sin(.67*x) or x>=58 and y>36+.39*(79-x)+sin(.6*x) then return 67 end
  if x>19 and x<42 and y>=19 then
    local c=sail(x,y,t)
    if c then return c end
  end
  return y<25 and sky(x,y) or water(x,y,t)
end
-- Hue-shifted steps from sleeping glass into sunset rather than a
-- transparent overlay. The bezel and display surface remain opaque.
local ramps={
 [65]={82,46,35,64},[64]={82,32,33,35},[4]={82,46,20,38},
 [89]={82,45,47,90},[35]={81,15,16,33},[30]={81,75,76,78},
 [29]={81,75,39,41},[53]={66,60,52,52},[54]={66,60,52,53},
 [95]={66,60,59,95},[94]={66,60,56,94},[59]={66,66,60,59},
 [25]={66,60,24,25},[24]={66,66,60,24},[60]={67,66,60,60},
 [66]={67,67,66,66},[67]={67,67,67,67},[68]={67,67,68,68},[15]={81,81,14,15}
}
return function(x,y,level,phase)
  local c=picture(x,y,phase*pi/12)
  if level>=5 then return c end
  return assert(ramps[c],tostring(c))[level]
end
