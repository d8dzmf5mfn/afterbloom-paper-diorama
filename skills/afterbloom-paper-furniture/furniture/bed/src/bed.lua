-- Aseprite authoring file for the single Morning Star bed.
local join=app.fs.joinPath
local dir=app.fs.filePath(debug.getinfo(1,'S').source:sub(2))
local root=app.fs.filePath(dir)
local qa=join(root,'qa')
local out=join(root,'preview','sprites')
local masters=app.params.stage=='yes' and join(qa,'review') or join(root,'masters')
for _,d in ipairs({qa,out,masters}) do app.fs.makeAllDirectories(d) end
local function source(name)return dofile(join(dir,name..'.lua')) end
local project,oak,linen,quilt=source('raster'),source('oak'),source('linen'),source('quilt')
local palette=Palette{fromFile=join(dir,'afterbloom_iso_paper.gpl')}
local P={}
for i=0,95 do
  local c=palette:getColor(i)
  P[i]=app.pixelColor.rgba(c.red,c.green,c.blue,255)
end
local min,max,abs,floor,sqrt=math.min,math.max,math.abs,math.floor,math.sqrt
local names={'Oak rails and feet','End boards and posts','Linen ticking','Pillow','Quilt','Turned edge','Floor shadow'}
local function normal(p)
  local x=p.u
  local y=.866025*p.w-.5*p.v
  local z=max(.13,.866025*p.v+.5*p.w)
  local n=127.5/sqrt(x*x+y*y+z*z)
  return app.pixelColor.rgba(floor(128+x*n),floor(128+y*n),floor(128+z*n),255)
end
local function prepare(angle)
  local r=project(angle)
  local fixed,floorShade=r.begin()
  oak(r);linen(r);quilt.fixed(r)
  local W,H=r.W,r.H
  local function blank()return Image(W,H,ColorMode.RGB)end
  return r,function(time)
    local moving=r.begin()
    local occlusion=quilt.lift(r,time)
    local map=setmetatable({},{__index=fixed})
    for k,a in pairs(moving) do
      if not fixed[k] or a.h>fixed[k].h+.001 then map[k]=a end
    end
    local plates={}
    for j=1,#names do plates[j]=blank() end
    local art,N=blank(),blank()
    local function ink(k,a)
      local x,y=k%W,k//W
      assert(x>1 and y>1 and x<W-2 and y<H-2,'edge '..x..','..y)
      local above,below,left,right=map[k-W],map[k+W],map[k-1],map[k+1]
      local c=a.c
      if occlusion[k] and a.p>=3 and a.p<=5 then c=occlusion[k](c) end
      if not left or not right or not below then c=1
      elseif not above then c=a.p<=2 and 15 or 2
      elseif a.p==2 and below.p~=2 and a.h>below.h+3.4 then c=14
      elseif a.p==4 and below.p~=4 then c=18
      elseif a.p==3 and above.p==4 then c=19
      elseif a.p==3 and above.p>4 then c=18
      elseif a.p==3 and below.p==6 then c=19
      elseif a.p==1 and above.p>=3 then c=14 end
      local part=a.p
      if not(above and above.p==part or below and below.p==part or left and left.p==part or right and right.p==part) then
        local near=below or above or left or right
        if near then part=near.p end
      end
      plates[part]:drawPixel(x,y,assert(P[c]))
      art:drawPixel(x,y,P[c])
      N:drawPixel(x,y,normal(a))
    end
    for k,a in pairs(fixed) do if not rawget(map,k) then ink(k,a) end end
    for k,a in pairs(map) do ink(k,a) end
    for k,z in pairs(floorShade) do
      local x,y=k%W,k//W
      assert(x>1 and y>1 and x<W-2 and y<H-2,'shadow edge '..x..','..y)
      plates[7]:drawPixel(x,y,P[z<4.5 and 1 or 2])
    end
    return art,plates,N
  end
end

if app.params.draft=='yes' then
  local film=Image(448,336,ColorMode.RGB)
  local flat=Image(448,336,ColorMode.RGB)
  film:clear(P[3])
  local t=tonumber(app.params.pose or '0')
  for side=0,3 do
    local r,draw=prepare(side)
    local art,plates=draw(t)
    local at=Point(side%2*r.W,side//2*r.H)
    film:drawImage(plates[7],at,58)
    film:drawImage(art,at)
    for it in art:pixels() do
      if it()~=0 then flat:drawPixel(it.x+at.x,it.y+at.y,P[1]) end
    end
    art:saveAs(join(qa,'sample-'..side..'.png'))
  end
  flat:saveAs(join(qa,'silhouette.png'))
  film:saveAs(join(qa,'native.png'))
  film:resize(1344,1008)
  film:saveAs(join(qa,'draft.png'))
  print('Morning Star proof ready')
  return
end

-- 25 keys through the complete action. The last sliver of time lets the
-- trailing corner settle back into contact before the made/unmade hold.
local last=24
local at=source("fold_time")
local durations={}
for j=0,last do durations[j+1]=(j==0 or j==last) and 880 or 40 end
local meta={title='Morning Star',anchor={112,104},size={224,168},cell=20,
  footprint={5,3},columns=5,rows=5,rotations={0,90,180,270},
  durations_ms=durations,travel_ms=last*40,cycle_ms=3600}
for turn=0,3 do
  local r,render=prepare(turn)
  local w,h=r.W,r.H
  local spr=Sprite(w,h,ColorMode.RGB)
  spr:setPalette(palette)
  local stack={spr.layers[1]}
  for i,n in ipairs(names) do
    if i>1 then stack[i]=spr:newLayer() end
    stack[i].name=n
  end
  stack[7].isVisible=false
  local paint=Image(w*5,h*5,ColorMode.RGB)
  local normals=Image(w*5,h*5,ColorMode.RGB)
  local name='bed_'..turn
  for k=0,last do
    local j=k+1
    local body,plates,normalmap=render(at(k))
    if j>1 then spr:newEmptyFrame() end
    spr.frames[j].duration=durations[j]/1000
    for i,l in ipairs(stack) do
      local old=l:cel(j)
      if old then old.image=plates[i] else spr:newCel(l,j,plates[i]) end
    end
    local dest=Point(w*(k%5),h*(k//5))
    paint:drawImage(body,dest)
    normals:drawImage(normalmap,dest)
    if k==0 then plates[7]:saveAs(join(out,name..'_cast.png')) end
  end
  local tag=spr:newTag(1,last+1)
  tag.name='turn_down'
  tag.aniDir=AniDir.PING_PONG
  tag.repeats=0
  local anchor=spr:newSlice(Rectangle(0,0,w,h))
  anchor.name='floor'
  anchor.pivot=Point(r.PX,r.PY)
  app.frame=1
  app.layer=stack[6]
  spr:saveAs(join(masters,name..'.aseprite'))
  spr:close()
  paint:saveAs(join(out,name..'.png'))
  normals:saveAs(join(out,name..'_n.png'))
  print('Painted',name,'frames',last+1)
  collectgarbage('collect')
end
local manifest=assert(io.open(join(out,'bed.json'),'w'))
manifest:write(json.encode(meta),'\n')
manifest:close()
print('Bed sheets complete')
