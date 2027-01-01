-- Horizon media console. Batch Aseprite source for one independent study.
local join=app.fs.joinPath
local dir=app.fs.filePath(debug.getinfo(1,'S').source:sub(2))
local root=app.fs.filePath(dir)
local qa=join(root,'qa')
local out=join(root,'preview','sprites')
local masters=app.params.stage=='yes' and join(qa,'review') or join(root,'masters')
for _,d in ipairs({qa,out,masters}) do app.fs.makeAllDirectories(d) end
local function source(name)return dofile(join(dir,name..'.lua'))end
local camera,cabinet,lift=source('raster'),source('cabinet'),source('lift')
local palette=Palette{fromFile=join(dir,'afterbloom_iso_paper.gpl')}
local ink={}
for i=0,95 do
  local c=palette:getColor(i)
  ink[i]=app.pixelColor.rgba(c.red,c.green,c.blue,255)
end
local min,max,floor,sqrt=math.min,math.max,math.floor,math.sqrt
local names={'Steel legs','Walnut case','Reeded doors','Speaker grille','Housing and top rail','Crossed arms','Rolling display','Cast silhouette'}
local function normal(p)
  local x=p.u
  local y=.866025*p.w-.5*p.v
  local z=max(.13,.866025*p.v+.5*p.w)
  local n=127.5/sqrt(x*x+y*y+z*z)
  return app.pixelColor.rgba(floor(128+x*n),floor(128+y*n),floor(128+z*n),255)
end
local function prepare(turn)
  local r=camera(turn)
  local W,H=r.W,r.H
  local fixed,base=r.begin()
  cabinet(r)
  local function blank()return Image(W,H,ColorMode.RGB)end
  return r,function(index)
    local moving,cast=r.begin()
    lift.draw(r,index)
    local map=setmetatable({},{__index=fixed})
    for k,p in pairs(moving) do
      if not fixed[k] or p.h>fixed[k].h+.001 then map[k]=p end
    end
    local layers={}
    for j=1,#names do layers[j]=blank() end
    local art,N=blank(),blank()
    local function draw(k,p,beneath)
      local x,y=k%W,k//W
      assert(x>=2 and x<W-2 and y>=2 and y<H-2,'bounds '..x..' '..y)
      local adjacent=p.p<=4 and fixed or map
      local up,down,l,rt=adjacent[k-W],adjacent[k+W],adjacent[k-1],adjacent[k+1]
      local c=p.c
      if p.p~=7 then
        if not l or not rt or not down then c=p.p>=5 and 67 or 1
        elseif not up then c=p.p>=5 and 81 or 15
        elseif p.p==1 and up.p~=1 then c=67
        elseif p.p<=4 and up.h-p.h>3.04 then c=14 end
      end
      if beneath then
        layers[p.p]:drawPixel(x,y,ink[c])
        return
      end
      art:drawPixel(x,y,assert(ink[c]))
      N:drawPixel(x,y,normal(p))
      -- At the edge of a crossed strut, a tiny sliver of rail may be
      -- exposed beyond the joint. Keep those details with the contiguous
      -- hardware, so isolating the part in Aseprite leaves no loose dots.
      local group=p.p
      if group==5 or group==6 then
        local function joined(q,i)
          for _,step in ipairs({-W,W,-1,1}) do
            if map[q+step] and map[q+step].p==i then return true end
          end
          return false
        end
        if not joined(k,group) then
          for _,step in ipairs({-1,1,-W,W}) do
            local other=map[k+step]
            if other and joined(k+step,other.p) then group=other.p;break end
          end
        end
      end
      layers[group]:drawPixel(x,y,ink[c])
    end
    -- Preserve the entire cabinet below the moving display. On rear
    -- views its top would otherwise reduce to a dotted diagonal on
    -- the frame where the rail hides the far edge.
    for k,p in pairs(fixed) do
      if not rawget(map,k) then draw(k,p)
      elseif p.p<=4 then draw(k,p,true) end
    end
    for k,p in pairs(map) do draw(k,p) end
    local function shadow(k,z)
      local x,y=k%W,k//W
      assert(x>=2 and y>=2 and x<W-2 and y<H-2)
      layers[8]:drawPixel(x,y,ink[z<=4.6 and 1 or 2])
    end
    for k,z in pairs(base) do shadow(k,z) end
    for k,z in pairs(cast) do shadow(k,min(z,base[k] or 999)) end
    return art,layers,N
  end
end

if app.params.draft=='yes' then
  local proof=Image(448,352,ColorMode.RGB)
  local flat=Image(448,352,ColorMode.RGB)
  proof:clear(ink[3])
  local index=tonumber(app.params.pose or '36')
  for a=0,3 do
    local r,draw=prepare(a)
    local art,layers=draw(index)
    local pos=Point(r.W*(a%2),r.H*(a//2))
    proof:drawImage(layers[8],pos,55)
    proof:drawImage(art,pos)
    for it in art:pixels() do if it()~=0 then flat:drawPixel(pos.x+it.x,pos.y+it.y,ink[1]) end end
    art:saveAs(join(qa,'sample-'..a..'.png'))
  end
  flat:saveAs(join(qa,'silhouette.png'))
  proof:saveAs(join(qa,'native.png'))
  proof:resize(1344,1056)
  proof:saveAs(join(qa,'draft.png'))
  print('Horizon draft ready')
  return
end

-- A full automatic review starts with the lit scene. Closing reverses
-- the physical poses, while the dusk animation runs forward when held.
local timeline={}
local function key(i)timeline[#timeline+1]=i end
for i=lift.first_lit,lift.last do key(i) end
for i=lift.first_lit-1,1,-1 do key(i) end
key(0)
for i=1,lift.first_lit-1 do key(i) end
local times={}
for i=0,lift.last do times[i+1]=i==0 and 800 or i<lift.first_lit and 40 or 80 end
local cycle=0
for _,j in ipairs(timeline) do cycle=cycle+times[j+1] end
local meta={title='Horizon',size={224,176},anchor={112,124},cell=20,footprint={6,2},
  columns=10,rows=6,rotations={0,90,180,270},faces={'front','rear','rear','front'},
  travel_ms=lift.first_lit*40,first_lit=lift.first_lit,last=lift.last,
  idle_ms=1920,cycle_ms=cycle,durations_ms=times,order=timeline,
  display={80,45},lift=lift.positions,arm_length=lift.bar_length}
for a=0,3 do
  local r,render=prepare(a)
  local w,h=r.W,r.H
  local name='horizon_'..a
  local sprite=Sprite(w,h,ColorMode.RGB)
  sprite:setPalette(palette)
  local stack={sprite.layers[1]}
  for i,n in ipairs(names) do
    if i>1 then stack[i]=sprite:newLayer() end
    stack[i].name=n
  end
  stack[8].isVisible=false
  local sheets={}
  for _,suffix in ipairs({'','_cast','_n'}) do
    sheets[suffix]=Image(w*meta.columns,h*meta.rows,ColorMode.RGB)
  end
  for i=0,lift.last do
    local j=i+1
    local body,passes,N=render(i)
    if i>0 then sprite:newEmptyFrame() end
    sprite.frames[j].duration=times[j]/1000
    for k,l in ipairs(stack) do
      local old=l:cel(j)
      if old then old.image=passes[k] else sprite:newCel(l,j,passes[k]) end
    end
    local at=Point(i%meta.columns*w,i//meta.columns*h)
    sheets['']:drawImage(body,at)
    sheets._cast:drawImage(passes[8],at)
    sheets._n:drawImage(N,at)
  end
  for _,data in ipairs({{'raise',1,32},{'switch_on',33,36},{'dusk',37,60}}) do
    local tag=sprite:newTag(data[2],data[3])
    tag.name=data[1];tag.aniDir=AniDir.FORWARD
    tag.repeats=data[1]=='dusk' and 0 or 1
  end
  local point=sprite:newSlice(Rectangle(0,0,w,h))
  point.name='floor'
  point.pivot=Point(r.PX,r.ground)
  app.frame=37
  app.layer=stack[2]
  sprite:saveAs(join(masters,name..'.aseprite'))
  sprite:close()
  for suffix,im in pairs(sheets) do im:saveAs(join(out,name..suffix..'.png')) end
  print('Painted',name,lift.last+1)
  collectgarbage('collect')
end
local manifest=assert(io.open(join(out,'horizon.json'),'w'))
manifest:write(json.encode(meta),'\n')
manifest:close()
print('Horizon complete')
