-- Orchard teacup. Run this in Aseprite from a separate copy of the study.
local join=app.fs.joinPath
local dir=app.fs.filePath(debug.getinfo(1,'S').source:sub(2))
local root=app.fs.filePath(dir)
local out=join(root,'preview','sprites')
local src=join(root,'masters')
local test=join(root,'qa')
local draft=app.params.draft=='yes'
for _,folder in ipairs({out,src,test}) do app.fs.makeAllDirectories(folder) end
local palette=Palette{fromFile=join(dir,'afterbloom_iso_paper.gpl')}
local ink={}
for i=0,95 do local c=palette:getColor(i); ink[i]=app.pixelColor.rgba(c.red,c.green,c.blue,255) end
local names={'Cast silhouette','Saucer','Thrown porcelain','Bough in underglaze','Honey tea','Loop handle','Window reflection','Steam'}
local function source(id) return dofile(join(dir,id..'.lua')) end
local function newimage(w)return Image(w,w,ColorMode.RGB)end
local function create_passes(w)
  local images={}
  for i=1,#names do images[i]=newimage(w) end
  local function put(idx,x,y,color)
    if color==nil then return end
    assert(x>=0 and x<w and y>=0 and y<w,('outside at %d %d'):format(x,y))
    images[idx]:drawPixel(x,y,assert(ink[color]))
  end
  return images,put
end
local function show(w,model,filename)
  local proof=Image(2*w,2*w,ColorMode.RGB)
  local flat=Image(2*w,2*w,ColorMode.RGB)
  proof:clear(ink[19])
  for k=0,3 do
    local images,put=create_passes(w)
    model(k,put)
    local x,y=(k%2)*w,(k//2)*w
    for i=2,#names do proof:drawImage(images[i],Point(x,y)) end
    for row=0,w-1 do for col=0,w-1 do
      for i=2,#names do
        if images[i]:getPixel(col,row)~=0 then flat:drawPixel(x+col,y+row,ink[1]);break end
      end
    end end
  end
  proof:resize(960,960)
  proof:saveAs(join(test,filename..'.png'))
  flat:resize(384,384)
  flat:saveAs(join(test,filename..'-flat.png'))
end
local motion=source('infusion')
local function ink_layer(passes)
  -- Remove isolated vapour dots left as a wisp breaks apart. Do not
  -- filter other layers or the one-pixel details of their silhouettes.
  local v=passes[8]
  local function full(x,y) return v:getPixel(x,y)~=0 end
  -- A single diagonal counts as disconnected on a four-neighbour grid.
  -- Join such a step to the next row in the same ascending wisp.
  for y=1,v.height-2 do for x=1,v.width-2 do
    if full(x,y) and not (full(x-1,y) or full(x+1,y) or full(x,y-1) or full(x,y+1)) then
      local offset
      if full(x-1,y+1) then offset=-1
      elseif full(x+1,y+1) then offset=1
      elseif full(x-1,y-1) then offset=-1
      elseif full(x+1,y-1) then offset=1 end
      if offset then
        v:drawPixel(x+offset,y,v:getPixel(x,y))
      else v:drawPixel(x,y,0) end
    end
  end end
end
local function poses(w,draw,filename)
  local contact=Image(4*w,3*w,ColorMode.RGB)
  contact:clear(app.pixelColor.rgba(65,87,82,255))
  local at,fx=motion()
  for k=0,11 do
    local images,put=create_passes(w)
    draw(0,put)
    fx(at[math.floor(#at*k/12)+1].phase,put)
    ink_layer(images)
    local x,y=(k%4)*w,(k//4)*w
    for i=1,#names do contact:drawImage(images[i],Point(x,y),i==1 and 62 or i==8 and 147 or 255) end
  end
  contact:resize(1152,864)
  contact:saveAs(join(test,filename..'-keys.png'))
end
local model=source('porcelain')
if draft then
  show(96,model,'model')
  poses(96,model,'model')
  print('Drafts ready')
  return
end

-- Export an entire turn together, with the layer opacity of the steam
-- baked into the sheet exactly once. Leave the cast in a separate image.
local stage=app.params.stage=='yes'
if stage then src=join(test,'review-masters');app.fs.makeAllDirectories(src) end
local manifest={type='Orchard teacup',pixels_per_table_pixel=4,cycle_ms=3200,rotations={0,90,180,270},clips={}}
local function build(prefix,w,model,px,py,cols)
  local clock,fx=motion()
  local durations={}
  for i,f in ipairs(clock) do durations[i]=f.ms end
  local rows=#clock//cols
  assert(rows*cols==#clock)
  manifest.clips[prefix]={size=w,anchor={px,py},columns=cols,rows=rows,ms=durations}
  for turn=0,3 do
    local id=prefix..'_'..turn
    local spr=Sprite(w,w,ColorMode.RGB)
    spr:setPalette(palette)
    local layers={spr.layers[1]}
    for i,n in ipairs(names) do
      if i>1 then layers[i]=spr:newLayer() end
      layers[i].name=n
    end
    layers[1].isVisible=false
    layers[8].opacity=147
    local layers0,paint=create_passes(w)
    model(turn,paint)
    layers0[1]:saveAs(join(out,id..'_cast.png'))
    for j,k in ipairs(clock) do
      local passes,write=create_passes(w)
      fx(k.phase,write)
      ink_layer(passes)
      if j>1 then spr:newEmptyFrame() end
      for i,l in ipairs(layers) do
        local img=i<=6 and layers0[i] or passes[i]
        local cel=l:cel(j)
        if cel then cel.image=img else spr:newCel(l,j,img) end
      end
      spr.frames[j].duration=k.ms/1000
    end
    local tag=spr:newTag(1,#clock)
    tag.name='steep'
    tag.aniDir=AniDir.FORWARD
    tag.repeats=0
    local s=spr:newSlice(Rectangle(0,0,w,w))
    s.name='support'
    s.pivot=Point(px,py)
    app.frame=1
    app.layer=layers[3]
    spr:saveAs(join(src,id..'.aseprite'))
    local atlas=Image(cols*w,rows*w,ColorMode.RGB)
    for i=0,#clock-1 do
      local f=newimage(w);f:drawSprite(spr,i+1)
      atlas:drawImage(f,Point(w*(i%cols),w*(i//cols)))
    end
    atlas:saveAs(join(out,id..'.png'))
    spr:close()
    print('Drawn',id,#clock)
  end
end
build('cup',96,model,48,75,8)
local f=assert(io.open(join(out,'cup.json'),'w'))
f:write(json.encode(manifest),'\n')
f:close()
print('Orchard complete')
