-- Daybreak casement. Aseprite master generator for the isolated study.
local join=app.fs.joinPath
local dir=app.fs.filePath(debug.getinfo(1,'S').source:sub(2))
local root=app.fs.filePath(dir)
local qa=join(root,'qa')
local out=join(root,'preview','sprites')
local masters=app.params.stage=='yes' and join(qa,'review') or join(root,'masters')
for _,d in ipairs({qa,out,masters}) do app.fs.makeAllDirectories(d) end
local function load_asset(name)return dofile(join(dir,name..'.lua'))end
local camera,frame,leaves,H=load_asset('camera'),load_asset('frame'),load_asset('sash'),load_asset('hinges')
local palette=Palette{fromFile=join(dir,'afterbloom_iso_paper.gpl')}
local P={}
for i=0,95 do
  local c=palette:getColor(i)
  P[i]=app.pixelColor.rgba(c.red,c.green,c.blue,255)
end
local min,max,abs,floor,sqrt=math.min,math.max,math.abs,math.floor,math.sqrt
local names={'Oak casing and sill','Sunrise fanlight','Left casement','Right casement','Glass','Moving brass','Contact shadow'}
local function normal(p)
  local x=p.u
  local y=.866025*p.w-.5*p.v
  local z=max(.13,.866025*p.v+.5*p.w)
  local n=127.5/sqrt(x*x+y*y+z*z)
  return app.pixelColor.rgba(floor(128+x*n),floor(128+y*n),floor(128+z*n),255)
end
local function prepare(view)
  local r=camera(view)
  local W,Y=r.W,r.H
  local function blank()return Image(W,Y,ColorMode.RGB)end
  local fixed=r.begin()
  frame(r)
  -- Looking out, a ray to an outdoor part must first pass through the
  -- clear opening in the mounting plane. The inside trim and the actual
  -- opening provide the mask. No backdrop, coloured plug or wall sprite.
  local function visible(k,p)
    if fixed[k] then return p.z>fixed[k].z+.001 end
    if not r.inside then return true end
    local s=(k%W-r.PX)*r.sx
    local height=r.PY+.5*s*r.sy-k//W
    return abs(s)<=32.45 and height>=6 and height<=60
  end
  return r,function(t)
    local moving=r.begin()
    leaves(r,t)
    local map=setmetatable({},{__index=fixed})
    for k,p in pairs(moving) do
      if visible(k,p) then map[k]=p end
    end
    -- Tiny uncovered samples can occur where the two bevels are almost
    -- tangent on the pixel grid. Resolve only enclosed gaps at most four
    -- texels across in area. A continuous opening is left transparent.
    local offsets={-W,W,-1,1}
    local examined={}
    local function seam(rootKey)
      if map[rootKey] or examined[rootKey] then return end
      local todo,visited={rootKey},{[rootKey]=true}
      local n=1
      while n<=#todo and #todo<=4 do
        local k=todo[n]
        examined[k]=true
        for _,b in ipairs(offsets) do
          local q=k+b
          if not map[q] and not visited[q] then
            todo[#todo+1]=q
            visited[q]=true
          end
        end
        n=n+1
      end
      if #todo>4 then return end
      for _,k in ipairs(todo) do
        local hit=map[k-W] or map[k+W] or map[k+1] or map[k-1]
        if hit then map[k]={p=hit.p,c=15,z=hit.z,u=hit.u,v=hit.v,w=hit.w} end
      end
    end
    for k in pairs(moving) do
      if rawget(map,k) then
        for _,b in ipairs(offsets) do seam(k+b) end
      end
    end
    local plates={}
    for j=1,#names do plates[j]=blank() end
    local art,N=blank(),blank()
    local function ink(k,p)
      local x,y=k%W,k//W
      assert(x>1 and y>1 and x<W-2 and y<Y-2,'outside '..x..','..y)
      local neighbours=p.p<=2 and fixed or map
      local above,below,left,right=neighbours[k-W],neighbours[k+W],neighbours[k-1],neighbours[k+1]
      local c=p.c
      if not left or not right or not below then c=1
      elseif not above then c=p.p==1 and 15 or 1
      elseif p.p==5 and above.p~=5 then
        c=c==87 and 94 or c==27 and 25 or 56
      elseif p.p~=5 and p.p~=6 and above.z-p.z>4.8 then c=14
      elseif p.p~=5 and p.p~=6 and below.z-p.z< -5.4 then c=14 end
      art:drawPixel(x,y,assert(P[c]))
      -- When grazing projection leaves just a single visible point of
      -- a joint, keep it with the flush, neighbouring piece. The colour
      -- is unchanged. No loose cel pixels appear on editing a single layer.
      local part=p.p
      local function connected(m,j)
        for _,v in ipairs(offsets) do
          if map[m+v] and map[m+v].p==j then return true end
        end
        return false
      end
      if not connected(k,part) then
        for _,b in ipairs(offsets) do
          local neighbor=map[k+b]
          if neighbor and connected(k+b,neighbor.p) then
            part=neighbor.p
            break
          end
        end
      end
      plates[part]:drawPixel(x,y,P[c])
      N:drawPixel(x,y,normal(p))
    end
    -- A fixed contact shadow behind the casing is an optional layer.
    -- It cannot move with the casements or fill the middle of the opening.
    for k in pairs(fixed) do
      plates[7]:drawPixel(k%W-3,k//W+4,P[2])
    end
    for k,p in pairs(fixed) do if not rawget(map,k) then ink(k,p) end end
    for k,p in pairs(map) do ink(k,p) end
    return art,plates,N
  end
end
if app.params.draft=='yes' then
  local proof=Image(448,352,ColorMode.RGB)
  local flat=Image(448,352,ColorMode.RGB)
  proof:clear(P[3])
  local t=tonumber(app.params.pose or '0')
  for a=0,3 do
    local r,draw=prepare(a)
    local art,layers=draw(t)
    local pos=Point(r.W*(a%2),r.H*(a//2))
    proof:drawImage(layers[7],pos,49)
    proof:drawImage(art,pos)
    for it in art:pixels() do if it()~=0 then flat:drawPixel(pos.x+it.x,pos.y+it.y,P[1]) end end
    art:saveAs(join(qa,'sample-'..a..'.png'))
  end
  flat:saveAs(join(qa,'silhouette.png'))
  proof:saveAs(join(qa,'native.png'))
  proof:resize(1344,1056)
  proof:saveAs(join(qa,'draft.png'))
  print('Window proof ready')
  return
end

local count=H.last+1
local times,angles={},{}
for i=0,H.last do
  local right,key=H.phase(i,1)
  local left=H.phase(i,-1)
  times[i+1]=(i==0 or i==H.last) and 760 or 40
  local function degrees(x)return floor(x*18000/math.pi+.5)/100 end
  angles[i+1]={degrees(key),degrees(right),degrees(left)}
end
local meta={title='Daybreak casement',size={224,176},anchor={112,122},
  cell=20,columns=11,rows=3,rotations={0,90,180,270},faces={'inside','outside','outside','inside'},
  durations_ms=times,travel_ms=1280,cycle_ms=4000,
  degree_order={'latch','right','left'},degrees=angles,swing=H.swing,
  pivots={left={-32,H.pin},right={32,H.pin}}}
for a=0,3 do
  local r,render=prepare(a)
  local w,h=r.W,r.H
  local name='window_'..a
  local sprite=Sprite(w,h,ColorMode.RGB)
  sprite:setPalette(palette)
  local stack={sprite.layers[1]}
  for i,n in ipairs(names) do
    if i>1 then stack[i]=sprite:newLayer() end
    stack[i].name=n
  end
  stack[7].isVisible=false
  local paint=Image(w*meta.columns,h*meta.rows,ColorMode.RGB)
  local normal=Image(w*meta.columns,h*meta.rows,ColorMode.RGB)
  for k=0,H.last do
    local j=k+1
    local body,passes,norm=render(k)
    if k>0 then sprite:newEmptyFrame() end
    sprite.frames[j].duration=times[j]/1000
    for i,l in ipairs(stack) do
      local old=l:cel(j)
      if old then old.image=passes[i] else sprite:newCel(l,j,passes[i]) end
    end
    local at=Point((k%meta.columns)*w,(k//meta.columns)*h)
    paint:drawImage(body,at)
    normal:drawImage(norm,at)
    if k==0 then passes[7]:saveAs(join(out,name..'_cast.png')) end
  end
  local tag=sprite:newTag(1,count)
  tag.name='open'
  tag.aniDir=AniDir.PING_PONG
  tag.repeats=0
  local point=sprite:newSlice(Rectangle(0,0,w,h))
  point.name='sill'
  point.pivot=Point(r.PX,r.PY)
  for i=-1,1,2 do
    local x,y=r.project(H.pivot*i,H.pin,33.3)
    local b=sprite:newSlice(Rectangle(0,0,w,h))
    b.name=i<0 and 'left_pivot' or 'right_pivot'
    b.pivot=Point(floor(x+.5),floor(y+.5))
  end
  app.frame=1
  app.layer=stack[4]
  sprite:saveAs(join(masters,name..'.aseprite'))
  sprite:close()
  paint:saveAs(join(out,name..'.png'))
  normal:saveAs(join(out,name..'_n.png'))
  print('Painted',name,count)
  collectgarbage('collect')
end
local manifest=assert(io.open(join(out,'window.json'),'w'))
manifest:write(json.encode(meta),'\n')
manifest:close()
print('Casement sheets complete')
