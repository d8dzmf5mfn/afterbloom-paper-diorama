-- Fireside tea table. One model, four orthographic quarter turns.
-- s follows the long boards, f points towards the drawer and z rises from
-- the ground. Twenty units are one floor cell at cottage scale.
local join=app.fs.joinPath
local root=app.fs.filePath(app.fs.filePath(debug.getinfo(1,'S').source:sub(2)))
local palette=Palette{fromFile=join(root,'src','afterbloom_iso_paper.gpl')}
local out=join(root,'preview','sprites')
local masters=join(root,'masters')
app.fs.makeAllDirectories(out);app.fs.makeAllDirectories(masters)
local P={}
for i=0,95 do
  local c=palette:getColor(i)
  P[i]=app.pixelColor.rgba(c.red,c.green,c.blue,255)
end
local abs,min,max,floor,cos,sin,sqrt,pi=math.abs,math.min,math.max,math.floor,math.cos,math.sin,math.sqrt,math.pi
local WIDTH,HEIGHT=144,112
local PX,PY=72,72
local leg,rail,drawer,pull,slab,design=1,2,3,4,5,6
local layers={'Turned feet and knees','Arched rails','Drawer and runners','Cast brass pull','Breadboard oak top','Flowering bough inlay'}
local oak={0,13,14,15,16,17,34,35}
local aged={0,1,14,31,32,33,34,35}
local brass={1,14,15,32,33,34,35,65}
local direct={}
local view={{1,0},{0,1},{-1,0},{0,-1}}
local ax,ay,depth,cast
local function set_view(k)
  ax,ay=table.unpack(view[1+k])
  depth={};cast={}
end
local function sample(s,f,z,ramp,level,part,nx,ny,nz)
  local u,v=s*ax-f*ay,s*ay+f*ax
  local x=math.floor(PX+u-v+.5)
  local y=math.floor(PY+(u+v)*.5-z+.5)
  local key=y*WIDTH+x
  local d=u+v+z
  local old=depth[key]
  if not old or d>old.d then
    local sx,sy=nx*ax-ny*ay,nx*ay+ny*ax
    local c=level
    if ramp~=direct then
      local light=nz*1.36+.89*sy-.57*sx
      c=ramp[min(8,max(1,floor(level+light+.5)))]
    end
    depth[key]={d=d,z=z,part=part,c=c,nx=sx,ny=sy,nz=nz}
  end
  -- Same fixed light as the approved fireside chair.
  local a,b=floor(x-z*.46+.5),floor(y+z*1.17+.5)
  if a>=0 and a<WIDTH and b<HEIGHT then
    local i=b*WIDTH+a
    cast[i]=math.min(cast[i] or 100,z)
  end
end
local function line(s,f,z,S,F,Z,r,c,part,bias)
  local n=math.ceil(max(abs(S-s),abs(F-f),abs(Z-z))*3)+1
  for j=0,n do
    local k=j/n
    local x,y,h=s+k*(S-s),f+k*(F-f),z+k*(Z-z)
    for i=0,17 do
      local a=i/9*pi
      sample(x+cos(a)*r,y+sin(a)*r,h,direct,c,part,cos(a),sin(a),0)
    end
    sample(x,y,h+r*.7,direct,bias or c,part,0,0,1)
  end
end
-- A six-sided timber, painted from its real depth. No mirrored lighting.
local function bar(a,b,A,B,h,H,mat,tone,part,cap)
  for z=h,H,.36 do
    for u=a,A,.38 do
      sample(u,b,z,mat,tone,part,0,-1,0);sample(u,B,z,mat,tone,part,0,1,0)
    end
    for v=b,B,.38 do
      sample(a,v,z,mat,tone-.24,part,-1,0,0);sample(A,v,z,mat,tone-.24,part,1,0,0)
    end
  end
  for u=a,A,.38 do for v=b,B,.38 do
    sample(u,v,H,mat,cap or tone,part,0,0,1)
    sample(u,v,h,mat,tone-.6,part,0,0,-1)
  end end
end
local function legs()
  for i=-1,1,2 do for j=-1,1,2 do
    -- The sawn upper blocks accept the two tenoned rails. Below them the
    -- old turning narrows, flares at the bead and lands on a small bun foot.
    local x,y=23*i,12.65*j
    bar(x-2.45,y-2.25,x+2.45,y+2.25,12.2,19.15,oak,4.5,leg)
    local section={{0,2.03},{.7,2.54},{1.8,2.65},{2.9,2.0},{3.6,1.75},{4.4,1.88},
      {6.5,1.58},{8.3,1.85},{9.6,2.25},{10.4,2.68},{11.3,2.55},{11.9,2.06},{13.1,2.4}}
    for k=1,#section-1 do
      local h,r=table.unpack(section[k])
      local H,R=table.unpack(section[k+1])
      local slope=(r-R)/(H-h)
      for z=h,H,.20 do
        local t=(z-h)/(H-h)
        local radius=r+(R-r)*t
        local lean=(1-z/13)^2
        local tone=4.62
        if z<.65 or (z>3.05 and z<3.8) or (z>11.28 and z<12) then tone=3.15 end
        if z>9.9 and z<10.5 then tone=5.21 end
        for m=0,42 do
          local c,s=cos(m*pi/21),sin(m*pi/21)
          sample(x+i*1.4*lean+c*radius,y+j*1.55*lean+s*radius,z,oak,tone,leg,c,s,slope*.73)
        end
      end
    end
    -- The narrow groove just under the knee is in shadow. A single
    -- rubbed ridge catches light across the turning, including at 180°.
    for k=0,25 do
      local a=pi*k/13
      for z=9.9,10.32,.2 do
        sample(x+cos(a)*2.76,y+sin(a)*2.76,z,oak,5.95,leg,cos(a),sin(a),.35)
      end
    end
    -- Wedged pegs face out on both long rails.
    for z=14.6,16.2,.3 do for a=-1,1,.25 do
      sample(x+a,j*15.1,z,direct,z>15.7 and 17 or 14,leg,0,j,0)
    end end
  end end
end
local function aprons()
  for _,side in ipairs({-1,1}) do
    -- Shallow arched side rails leave a real opening under the table.
    for f=-12,12,.3 do
      local h=10.3+3.45*cos(f*pi/24)
      for z=h,19.4,.28 do
        local tone=z>18.1 and 3.2 or z<h+.92 and 3.6 or 4.67
        if z>h+1 and z<h+2.15 then tone=5.4 end
        sample(24.55*side,f,z,oak,tone,rail,side,0,0)
        sample(22.6*side,f,z,oak,3.22,rail,-side,0,0)
      end
      for a=22.6,24.6,.31 do sample(a*side,f,h,oak,3.2,rail,0,0,-1) end
    end
    bar(side*20.3-1,-12,side*20.3+1,12,15.9,19,oak,3.9,rail)
    for a=-22,22,.33 do
      if side==-1 or abs(a)>13.4 then
        local cut=abs(a)
        local h=10.8+(side==-1 and 2.35*cos(a*pi/44) or .30*(19-cut))
        for z=h,19.2,.32 do
          local c=z>17.8 and 3.45 or z<h+1.25 and 5.28 or 4.61
          sample(a,13.95*side,z,aged,c,rail,0,side,0)
          sample(a,12.15*side,z,aged,3.1,rail,0,-side,0)
        end
      end
    end
  end
  -- Real runners and a dark cavity behind the moving drawer.
  for i=-1,1,2 do bar(i*12-1.6,-11,i*12+1.6,13.9,9.6,11,oak,3.6,rail) end
  bar(-13.9,12.75,13.9,14.3,9.95,11.15,oak,3.6,rail)
  bar(-13.9,-11.8,13.9,-10.4,11,19.5,oak,2.1,rail)
end
local function draw_box(slide)
  local f=15.45+slide
  -- Grooved cedar base and dovetailed cheeks. The box stays engaged when open.
  bar(-11.9,f-24,11.9,f-.9,11.2,12.7,oak,4.05,drawer)
  bar(-12.5,f-24.7,12.5,f-23.4,11.3,17.6,oak,4.3,drawer)
  for i=-1,1,2 do
    bar(i*11.8-.84,f-23.6,i*11.8+.84,f-.42,11.2,17.6,oak,4.3,drawer)
    for a=0,2 do
      bar(i*12.7-.1,f-2,i*12.7+.1,f-.55,11.4+a*2.3,12.4+a*2.3,aged,5.9,drawer)
    end
  end
  -- Parallel grain on the drawer cheeks. Alternating tails are exposed at
  -- the front. The slip at the top is darker on the inside edge.
  for k=-1,1,2 do
    for v=f-23,f-.6,.33 do
      for h=11.3,17.55,.30 do
        local c=16
        if h<12.3 or h>16.6 then c=14 end
        if h>14 and h<15 and v>f-9.5 then c=17 end
        if v>f-3.6 and (h<12.7 or h>14.2 and h<15.6 or h>16.9) then c=34 end
        if v>f-4 and v<f-3.12 then c=15 end
        sample(k*12.94,v,h,direct,c,drawer,k,0,0)
      end
      for x=10.8,12.94,.28 do
        sample(k*x,v,17.76,direct,x<11.45 and 16 or v>18 and 34 or 17,drawer,0,0,1)
      end
    end
  end
  for a=-10.95,11,.38 do for v=f-23.4,f-1,.38 do
    local ds=min(f-v,11-abs(a),v-f+23.4)
    local c=ds<2.05 and 14 or v<19.7 and 15 or v<22.1 and 16 or 17
    if v>22.1 and ds>2.4 and abs(a+3.0+.47*sin(f-v))<.64 then c=16 end
    if v>24 and ds>2 and (a>3 or a< -5) then c=80 end
    if f-v>6.2 and f-v<7.2 and v>21.8 then c=16 end
    sample(a,v,12.85,direct,c,drawer,0,0,1)
  end end
  bar(-13.45,f-1.2,13.45,f+.15,11.15,18.4,oak,4.68,drawer,4.9)
  for u=-13.4,13.4,.27 do for z=11.1,18.55,.24 do
    local d=min(z-11.1,18.55-z,13.4-abs(u))
    local tint=5.2
    if d<.58 then tint=3.0 elseif d<1.5 then tint=5.0 elseif d<2.06 then tint=3.9 end
    sample(u,f+.32,z,oak,tint,drawer,0,1,0)
  end end
  -- Hairline cut under the drawer lip, with a stopped bead on either side.
  for i=-1,1,2 do
    for k=6.1,12.8,.29 do
      sample(i*k,f+.6,12.6,direct,15,drawer,0,1,0)
      sample(i*k,f+.6,13.6,direct,17,drawer,0,1,0)
      sample(i*k,f+.6,17.2,direct,34,drawer,0,1,0)
    end
  end
  -- Hammered backing plate with a lower point and two pegged lugs.
  for x=-6,6,.3 do
    local drop=max(0,1.65-abs(x)*.4)
    for z=13.7-drop,16.7,.27 do
      local c=z>16 and 45 or 1
      if abs(x)>4.8 then c=z>15.4 and 35 or 17 end
      sample(x,f+.64,z,direct,c,pull,0,1,0)
    end
  end
  -- Antiqued bail handle, fixed pivots and a rounded drop.
  for j=-1,1,2 do
    for z=14,17,.25 do for u=-1.4,1.4,.28 do
      if u*u+(z-15.5)^2<=2.7 then
        sample(j*3.6+u,f+1,z,brass,4.6,pull,0,1,z-15)
      end
    end end
    line(j*3.7,f+.9,15.8,j*3.7,f+2.6,15.8,.6,33,pull,35)
  end
  for k=0,35 do
    local a=k*pi/35
    local x,y,z=3.82*cos(a),f+2.68,15.9-3.1*sin(a)
    for h=-.65,.65,.19 do
      sample(x,y,z+h,brass,5.16+h*2.2,pull,0,1,h)
    end
  end
end
-- A clipped oak top, two breadboard ends. Texture is authored in board space,
-- so the grain, peg holes, and single marquetry branch turn with the table.
local W,D=29,18.4
local htop=22
local function radius(f)
  local d=abs(f)
  local corner=max(0,d-(D-5.2))
  return W-5.2+sqrt(max(0,5.2^2-corner^2))
end
-- Draw long fibres with a few separate clusters around two knots. Resolve them
-- once per projected pixel at the board plane, keeping the 2:1 steps regular.
local function grain(s,f)
  local a,b=floor(s+.25),floor(f+.25)
  local x,y=abs(a),abs(b)
  if x>22 then
    if x==23 then return 14 end
    if x==24 then return 16 end
    if x==26 and (abs(y-11)<=1 or y==0) then return 14 end
    if x==25 and (y==11 or y==0) then return 34 end
    if x==25 and b>=-13 and b<=-5 then return 33 end
    if x==27 and b<6 and b>-9 then return 16 end
    if x==28 and b>3 then return 33 end
    return 17
  end
  if b==-6 or b==6 then return 16 end
  local c=34
  if b< -6 then
    c=17
    if b<=-14 or b>=-8 then c=33 end
    if b==-16 and a<13 then c=34 end
    if a>8 and b>=-12+floor((a-8)*.17) then c=33 end
    if a>9 and b==-10+floor((a-12)*.16) then c=34 end
    if a<-7 and b==-13+floor((a+16)*.18) then c=16 end
  elseif b<6 then
    if b>=3 or b<=-4 then c=33 end
    if b==-5 or b==5 and a<12 then c=34 end
    local eye=sqrt(((a-9)*.46)^2+(b-.7)^2)
    if eye<1.04 then return 15 end
    if eye<1.95 then return 17 end
    if eye<2.83 then return a<10 and 35 or 34 end
    if eye<3.73 then return a<14 and 33 or 17 end
    if b<=0 then
      if (a<-7 and b==-2) or (a>=-8 and a<2 and b==-1) then c=35 end
      if a<0 and b==-3 then c=17 end
      if a>14 and b==-2 then c=35 end
    elseif (a<-12 and b==2) or (a>=-10 and a<=-3 and b==3) then c=34 end
  else
    c=33
    if b<9 then c=34 end
    local wave=abs(a+9)*.27
    if b>=12+wave and b<14+wave then c=17 end
    if b==floor(11+wave) then c=34 end
    if b==floor(13+wave) and a<-4 then c=16 end
    if b==9 and a>1 and a<16 then c=17 end
    if b==floor(11+sin(a*.39)) and a>10 then c=34 end
    if b==16 and a>-11 and a<8 then c=34 end
  end
  return c
end
local function top()
  for j=0,14 do
    local z=18+j*.275
    local edge=j<5 and 1.2 or j<12 and 0 or (j-11)*.42
    local tint=j<2 and 2.8 or j<6 and 4.05 or j<9 and 4.75 or j<12 and 4.1 or 5.02
    for i=0,319 do
      local a=i*pi/160
      -- Straight faces between the rounded corners, sampled evenly.
      local sgnX=cos(a)>=0 and 1 or -1
      local sgnY=sin(a)>=0 and 1 or -1
      local x=sgnX*(W-5.2)+cos(a)*(5.2-edge)
      local y=sgnY*(D-5.2)+sin(a)*(5.2-edge)
      sample(x,y,z,oak,tint,slab,cos(a),sin(a),j>11 and .74 or 0)
    end
    for sign=-1,1,2 do
      for x=-23.8,23.8,.3 do
        local t=tint
        if (x>12 and x<18 and j==8) or (x<-13 and x>-20 and j==9) then t=t-.88 end
        sample(x,(D-edge)*sign,z,oak,t,slab,0,sign,j>11 and .8 or 0)
      end
      for y=-13.2,13.2,.3 do
        local cap=tint-.21
        if j==8 and (y>4 or y<-2) then cap=cap+.8 end
        if abs(y-5)<1.0 and j>5 and j<10 then cap=cap-1.1 end
        sample((W-edge)*sign,y,z,aged,cap,slab,sign,0,j>11 and .7 or 0)
      end
    end
  end
  for f=-D,D,.27 do
    local maxS=radius(f)
    for s=-maxS,maxS,.27 do
      local x,y=max(0,abs(s)-W+5.2),max(0,abs(f)-D+5.2)
      local d=5.2-sqrt(x*x+y*y)
      if d>1.25 then
        local u,v=s*ax-f*ay,s*ay+f*ax
        local x=math.floor(PX+u-v+.5)
        local y=math.floor(PY+(u+v)*.5-htop+.5)
        local U=y-PY+htop+(x-PX)*.5
        local V=y-PY+htop-(x-PX)*.5
        local c=grain(U*ax+V*ay,-U*ay+V*ax)
        if d<2.05 then c=(f>0 and s<12) and 35 or 17 end
        sample(s,f,htop,direct,c,slab,0,0,1)
      end
    end
  end
end

local function marquetry()
  -- A flush brass stem with ivory and pearwood petals. Its small scale
  -- leaves most of the tabletop bare so the planed grain stays visible.
  local rows={
    '.................pp..',
    '.............d..pwwp.',
    '.............gh.wwaw.',
    '.............gh.gwwp.',
    '..........gg..ddd.p..',
    '.....pp..hddaa.......',
    '..h.pwwpaada...g.....',
    '..dgwwgww.ahgggd.....',
    '...gpwwp...ddd.......',
    '...da.p..............',
    '..aa.................',
  }
  local color={a=35,h=8,d=49,g=50,w=38,p=30}
  for y=0,HEIGHT-1 do for x=0,WIDTH-1 do
    local i=y*WIDTH+x
    if depth[i] and depth[i].part==slab then
      local u=y-PY+htop+(x-PX)*.5
      local v=y-PY+htop-(x-PX)*.5
      local s,f=floor(u*ax+v*ay+.25),floor(-u*ay+v*ax+.25)
      if depth[i].z==htop then
        local r=rows[f+17]
        if r and s>=-21 and s<=-1 then
          local c=color[r:sub(s+22,s+22)]
          if c then
            depth[i].base=depth[i].c;depth[i].part=design;depth[i].c=c
          end
        end
      end
    end
  end end
end
local function paint(angle,extension)
  set_view(angle)
  legs();aprons();draw_box(extension)
  top();marquetry()
end
local function compose()
  local cel={}
  for i=1,#layers do cel[i]=Image(WIDTH,HEIGHT,ColorMode.RGB) end
  local body=Image(WIDTH,HEIGHT,ColorMode.RGB)
  local shadow=Image(WIDTH,HEIGHT,ColorMode.RGB)
  local normal=Image(WIDTH,HEIGHT,ColorMode.RGB)
  local function tone(a)
    local len=sqrt(a.nx^2+a.ny^2+a.nz^2)
    if len<.01 then len=1 end
    local x=(a.nx-a.ny)*.7071/len
    local y=(a.nz*.866-(a.nx+a.ny)*.35355)/len
    local z=max(.12,((a.nx+a.ny)*.612+.5*a.nz)/len)
    local n=127.4/sqrt(x*x+y*y+z*z)
    return app.pixelColor.rgba(floor(127.5+x*n),floor(127.5+y*n),floor(127.5+z*n),255)
  end
  for i,a in pairs(depth) do
    local x,y=i%WIDTH,i//WIDTH
    assert(x>1 and x<WIDTH-2 and y>1 and y<HEIGHT-2)
    local c=a.c
    local side=not depth[i-1] or not depth[i+1]
    if not depth[i+WIDTH] or side then
      c=1
    elseif not depth[i-WIDTH] then
      c=a.part==slab and 16 or 14
    elseif a.part==leg or a.part==rail or a.part==drawer then
      local above=depth[i-WIDTH]
      if above and (above.d>a.d+6 or (above.part==slab and above.z>a.z)) then c=14 end
    end
    if a.base then cel[slab]:drawPixel(x,y,P[a.base]) end
    cel[a.part]:drawPixel(x,y,P[c]);body:drawPixel(x,y,P[c])
    normal:drawPixel(x,y,tone(a))
  end
  -- Retain a tiny tenon, peg or corner with the contiguous wood layer
  -- underneath it when its own part is otherwise entirely occluded.
  for k=#layers,1,-1 do
    local l=cel[k]
    for y=1,HEIGHT-2 do for x=1,WIDTH-2 do
      local i=y*WIDTH+x
      if l:getPixel(x,y)~=0 then
        local touch,adjacent=false,nil
        for _,j in ipairs({-1,1,-WIDTH,WIDTH}) do
          if l:getPixel((i+j)%WIDTH,(i+j)//WIDTH)~=0 then touch=true end
          if depth[i+j] and depth[i+j].part~=k then adjacent=depth[i+j].part end
        end
        if not touch and adjacent and depth[i].part==k then
          local dest=cel[adjacent]
          dest:drawPixel(x,y,l:getPixel(x,y));l:drawPixel(x,y,0)
        end
      end
    end end
  end
  for i,h in pairs(cast) do
    shadow:drawPixel(i%WIDTH,i//WIDTH,P[h<3 and 1 or 2])
  end
  return cel,body,shadow,normal
end

local dry=app.params.dry=='yes'
local shifts=dry and {0} or {0,1.6,3.9,6.6,9.1,11.4,13.1,14.4,15}
for a=0,3 do
  local spr=Sprite(WIDTH,HEIGHT,ColorMode.RGB);spr:setPalette(palette)
  local stack={spr.layers[1]}
  stack[1].name=layers[1]
  for j=2,#layers do
    stack[j]=spr:newLayer();stack[j].name=layers[j]
  end
  for _,name in ipairs({'Cast silhouette'}) do
    local l=spr:newLayer();l.name=name;l.isVisible=false
    stack[#stack+1]=l
  end
  for frame,ext in ipairs(shifts) do
    paint(a,ext)
    local passes,body,shade,normals=compose()
    if frame>1 then spr:newEmptyFrame() end
    local id='tea_'..a..'_'..(frame-1)
    body:saveAs(join(out,id..'.png'))
    shade:saveAs(join(out,id..'_cast.png'))
    normals:saveAs(join(out,id..'_n.png'))
    passes[7]=shade
    for j,l in ipairs(stack) do
      local old=l:cel(frame)
      if old then old.image=passes[j] else spr:newCel(l,frame,passes[j]) end
    end
    spr.frames[frame].duration=frame==1 and .44 or frame==#shifts and .56 or .06
  end
  spr:saveAs(join(masters,'tea_'..a..'.aseprite'));spr:close()
end
