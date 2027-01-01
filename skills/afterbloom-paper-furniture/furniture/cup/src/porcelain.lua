-- Orchard set. All coordinates below are in the close view's pixel grid.
-- X runs to the right, D into the foreground and H up. The camera maps a
-- point to (48 + X, 75 + D/2 - H). The printing is indexed in vessel space.
local sin,cos,sqrt,abs,min,max,floor,pi=math.sin,math.cos,math.sqrt,math.abs,math.min,math.max,math.floor,math.pi
local function round(n)return floor(n+.5)end
local function clamp(x,l,h)return max(l,min(x,h))end
local function distance(x,y) return sqrt(x*x+y*y) end
local function circle(x,y,c,r)return x*x+4*(y-c)^2<=r*r end
local function bez(points,t)
  local u=1-t
  local a,b,c,d=u^3,3*u*u*t,3*u*t*t,t^3
  return a*points[1]+b*points[3]+c*points[5]+d*points[7],a*points[2]+b*points[4]+c*points[6]+d*points[8]
end
local function plate(x,y,turn)
  local dx=x
  local d=distance(dx,(y-70)*2)
  local lip=distance(dx,(y-73)*2)
  local angle=math.atan(2*(y-70),dx)
  local phi=angle-pi*.5*turn
  local shadow=((x+6)/20)^2+((y-73)/9.4)^2
  local base=distance(x,2*(y-73))
  if d>32.5 then
    if y<70 or lip>32.5 and abs(dx)>32.5 or (lip>32.5 and y>73) then return end
    if lip>32.5 and abs(dx)>32 then return end
    if lip>30.8 and y>=73 or abs(dx)>=32 then return 1 end
    if y<72 or d<34.4 then return (x<0 and 56 or 69) end
    if x>=5 then return x>=26 and 45 or 19 end
    return x< -20 and 37 or 36
  end
  if not circle(x+(x>0 and 1 or -1),y,70,32.5) or
      not circle(x,y-1,70,32.5) then return x>12 and 2 or 45 end
  if d>29.65 then
    if y>73 and x>7 then return x>22 and 47 or 36 end
    return x<3 and 5 or 38
  end
  if d>26.2 then
    local c=83
    if x>13 or y>80 then c=24 end
    if x< -19 and y>68 then c=25 end
    if shadow<1 and y<79 then c=24 end
    if y>80 and x< -10 then c=83 end
    -- Pairs of short gold stitches follow the turning saucer.
    local t=(phi+.12)%(pi*.5)
    if d>26.8 and d<28.65 and (t<.106 or t>.15 and t<.23) then c=65 end
    return c
  end
  if d>25.0 and y<73 then return 37 end
  if shadow<.98 then
    if base<11.4 then return 2 end
    if base<14.1 then return 45 end
    if base<17 then return 18 end
    if x< -14 and y<70 then return 20 end
    return 36
  end
  if base<13.4 then return 45 end
  if base<16 then return 36 end
  if base<18.8 and y>=73 then return 37 end
  if y<69 and x<0 then return 37 end
  if x>14 and y<74 then return 38 end
  if x>19 and y<77 then return 38 end
  if y>=79 and x< -18 then return 38 end
  return 4
end

-- The outline of the spinning form is a series of radii on the wheel.
-- Intersect each camera ray with the front half of that profile. At the
-- tuck under the bowl, retain the nearest hit, never the rear wall.
local profile={{29,21.25},{27.6,21.15},{26.8,20.45},{24,19.6},{21,19.0},
  {17,18.5},{14,17.7},{11,16.1},{8.6,13.55},{6.4,9.6},
  {5.8,9},{4.5,9.1},{3.8,9.6},{2.5,9.6},{2.0,9.1}}
local function lathe()
  local hits={}
  for j=1,#profile-1 do
    local h,r=table.unpack(profile[j])
    local H,R=table.unpack(profile[j+1])
    local n=math.ceil((h-H)*48)
    for a=0,n do
      local z=h+(H-h)*a/n
      local rr=r+(R-r)*a/n
      for x=-floor(rr),floor(rr) do
        local d=sqrt(max(0,rr*rr-x*x))
        local y=round(75-z+d*.5)
        local k=y*96+x+48
        if not hits[k] then hits[k]={z=z,r=rr,d=d} end
      end
    end
  end
  return hits
end
local wheel=lathe()
-- The blossom and its leaf sprigs are painted ON the bowl, never on the
-- screen. u runs along the circumference. It foreshortens at the horizon.
local flower={
  '...........aa..........ll..',
  '..........appa...ll...ldd..',
  '......app.opp.ap.ldd..dd...',
  '......poppropppp..ld.dd....',
  '...ll..oorwyrooo...dddl....',
  '...ldd..orryco...ddd..lld..',
  '....ddddpoorroppdd....ddd..',
  '......d.opoppopo...........',
  '..llddd..oo.ppo............',
  '...ddd.....................',
}
local decal={a={54,30},p={30,42},o={42,41},r={41,40},w={65,64},
    y={64,35},c={33,39},l={83,70},d={69,68}}
local function transfer(theta,z,x)
  -- A quarter-repeat transfer around the vessel. Each side receives the
  -- same blossom centred a quarter turn from its neighbours.
  local offset=pi*.25-(theta+pi*.25)%(pi*.5)
  local u=round(offset*18.25+14)
  local v=round((18.8-z)*.92+5.5)
  if u>=1 and flower[v] then
    local ink=decal[flower[v]:sub(u,u)]
    if ink then return ink[x>6 and 2 or 1] end
  end
end
local function ceramic(x,y,hit,turn)
  local z,d,r=hit.z,hit.d,hit.r
  local a=math.atan(d,x)
  local theta=a-pi*.5*turn
  local face=x/r
  if z<6.4 then
    if z<2.6 then return 2 end
    if z<4.35 then return face<-.13 and 83 or face<.5 and 24 or 69 end
    if z>5.1 then return 45 end
    return face<-.26 and 38 or face<.32 and 36 or 18
  end
  if z>27.8 then return x<0 and 38 or 37 end
  if z>=25.5 then
    if z>=27.3 then return x<3 and 83 or 24 end
    return face<-.23 and 83 or face<.48 and 24 or 69
  end
  if z<=8.3 then return x< -7 and 36 or face<0 and 19 or 45 end
  local c=38
  -- Window light breaks at the lower belly. The shadow side takes a
  -- little warm colour from the oak below the saucer.
  local shadow=face+.033*max(0,16-z)+.058*max(0,11-z)
  if shadow<-.46 then c=4
  elseif shadow<.18 then c=38
  elseif shadow<.54 then c=37
  elseif shadow<.83 then c=36
  else c=19 end
  if face<-.91 then c=37 end
  if face>.91 and z>12 then c=20 end
  if z<10.8 then c=(face<-.33 and 37 or face<.34 and 36 or 18) end
  if z>24.8 and x>=0 then c=36 end
  if z>20 and z<24.3 and x>=-15 and x<=-13 then c=5 end
  if z>22.5 and z<24 and x==-12 then c=5 end
  local motif=abs(face)<.705 and transfer(theta,z,x) or nil
  return c,motif
end
local function liquid(x,y)
  local u=x
  local v=y-49
  local d=distance(u,2*v)
  local c=76
  if d>16.95 then return 15 end
  if d>=15.55 and y<50 then c=75
  elseif y<=46+floor(sin((x+3)*.33)) then c=39
  elseif y<=48+floor(x*.12+.60*cos(x*.5)) then c=40
  elseif y<=51+floor(x*.10+.64*sin(x*.4)) then c=84
  else c=62 end
  if y>50 and d>=14.8 then c=35 end
  if x< -10 and y>=48 and y<=50 then c=84 end
  if y==52 and x>=-6 and x<1 then c=85 end
  if y==53 and x>=-8 and x<=-4 then c=64 end
  if y==45 and x>=4 and x<=9 then c=75 end
  if y==46 and x>=10 and x<=12 then c=75 end
  if y==50 and x>=8 and x<=13 then c=41 end
  if y==49 and x>=12 and x<=14 then c=41 end
  if y==52 and x>=-9 and x<=-7 then c=35 end
  if y==51 and x>=-12 and x<=-10 then c=35 end
  return c
end
local function bowl(x,y,turn)
  local d=distance(x,(y-46)*2)
  if d<=21.35 then
    -- Two concentric rims and a recessed meniscus. The nearer lip
    -- actually clips the liquid where the two ellipses intersect.
    if y<=46 and (not circle(x,y-1,46,21.35) or not circle(x+(x>0 and 1 or -1),y,46,21.35)) then return x< -8 and 46 or 2 end
    if d>19.5 and y>46 then
      if y>46 and x<=-9 and y<=53 then return 65 end
      if x< -13 then return 35 end
      return x<6 and 34 or 33
    end
    if d>17.9 then
      if x< -6 and y<48 then return 5 end
      if x>11 and y>45 then return 37 end
      return 38
    end
    if circle(x,y,49,17.6) then return 36,nil,liquid(x,y) end
    if x< -12 then return 19 end
    if x<2 then return 36 end
    return x<=13 and 37 or 38
  end
  local b=wheel[y*96+x+48]
  if b then return ceramic(x,y,b,turn) end
end

-- Sweep the ear around two tangential curves. At the nearer two turns it
-- crosses the flank, while at the rear the vessel occludes the root.
local handlePath={
  {18.0,21.4,22.1,21.7,24.9,29.15,30,29.15},
  {30,29.15,37.9,29.15,37.9,19.9,32.0,17.2},
  {32.0,17.2,27.7,14.9,21.5,17.2,16.5,12.7}
}
local function handle(turn)
  local a=pi*.25+pi*.5*turn
  local side,near=cos(a),sin(a)
  local ear={}
  for j,p in ipairs(handlePath) do
    for i=0,96 do
      local t=i/96
      local r,h=bez(p,t)
      local xc=side*r
      local yc=75-h+near*r/2
      local size=2.35
      if j==1 then size=2.3+.65*max(0,1-4*t)
      elseif j==3 then size=2.25-.28*t+.8*max(0,t*4-3) end
      for y=floor(yc-3.5),math.ceil(yc+3.5) do
        for x=floor(xc-3.5),math.ceil(xc+3.5) do
          local u,v=(x-xc)/size,(y-yc)/size
          local k=y*96+x+48
          local norm=u*u+v*v
          if norm<=1 then
            local w=sqrt(1-norm)
            local vis=r*near+3*w
            if not ear[k] or vis>ear[k].vis then
              local light=-u*.55-v*.8+w*.24
              local c=light<-.47 and 45 or light<-.15 and 19 or light<.22 and 36 or light<.55 and 38 or 5
              if (j==1 and t<.34) or (j==3 and t>.79) then
                c=light<-.25 and 68 or light<.3 and 69 or light<.62 and 24 or 83
              end
              if j==1 and t>=.34 and t<.45 or j==3 and t>.65 and t<=.79 then
                c=light<-.22 and 32 or light<.27 and 34 or 35
              end
              ear[k]={vis=vis,c=c}
            end
          end
        end
      end
    end
  end
  return ear
end
local function exposed(map,k)
  return not map[k-96] or not map[k+96] or not map[k-1] or not map[k+1]
end
return function(turn,put)
  local back=turn>=2
  local ear=handle(turn)
  local clay={}
  for y=24,93 do for x=-38,38 do
    local k=y*96+x+48
    local a=plate(x,y,turn)
    if a then put(2,x+48,y,a) end
    local base,paint,tea=bowl(x,y,turn)
    if base then clay[k]={base,paint,tea} end
    local shadow=distance(x+4,(y-76)*2)
    if shadow<32 or distance(x+10,(y-77)*2.6)<22 then
      put(1,x+48,y,shadow<26 and 1 or 2)
    end
  end end
  for k,p in pairs(clay) do
    local x,y=k%96,k//96
    if y>=46 and exposed(clay,k) then
      p[1]=(x<37 and y<59) and 45 or 2
      p[2]=nil
    end
    put(3,x,y,p[1]);put(4,x,y,p[2]);put(5,x,y,p[3])
  end
  for k,p in pairs(ear) do
    if not (back and clay[k]) then
      local x,y=k%96,k//96
      local c=p.c
      if exposed(ear,k) then c=not ear[k+96] and 1 or 2 end
      put(6,x,y,c)
    end
  end
end
