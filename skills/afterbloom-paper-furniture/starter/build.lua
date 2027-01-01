-- Execute from an independent working copy using aseprite -b --script build.lua
local dir=app.fs.filePath(debug.getinfo(1,"S").source:sub(2))
local function path(name) return app.fs.joinPath(dir,name) end
local model=dofile(path("design.lua"))
local project=dofile(path("raster.lua"))
local parts=dofile(path("parts.lua"))
local palette=Palette{fromFile=path("afterbloom_iso_paper.gpl")}
local P={}
for i=0,95 do
  local c=palette:getColor(i)
  P[i]=app.pixelColor.rgba(c.red,c.green,c.blue,255)
end
local W,H=224,168
local N=model.steps
assert(N>=2 and N<=48 and N%1==0)
assert(model.id:match('^[a-z][a-z0-9_]*$'))
local step=model.travel_ms/N
assert(step%1==0 and step>=10,'travel_ms must give whole milliseconds per step')
local function blank()return Image(W,H,ColorMode.RGB)end
local function normal(a)
  local x,y,z=a.u,.866025*a.w-.5*a.v,math.max(.13,.866025*a.v+.5*a.w)
  local k=127.5/math.sqrt(x*x+y*y+z*z)
  return app.pixelColor.rgba(math.floor(128+x*k),math.floor(128+y*k),math.floor(128+z*k),255)
end
local function render(r,t)
  local map,cast=r.begin()
  local kit=parts(r)
  model.draw(kit,t)
  kit.clearance(model.knee)
  local shade,ink,norm=blank(),blank(),blank()
  local layers={}
  for i=1,#model.layers do layers[i]=blank() end
  local function point(k)
    local x,y=k%W,k//W
    assert(x>0 and y>0 and x<W-1 and y<H-1,'clipped geometry or shadow')
    return x,y
  end
  for k,a in pairs(map) do
    local x,y=point(k)
    local l,b,u,d=map[k-1],map[k+1],map[k-W],map[k+W]
    assert(l or b or u or d,'unattached pixel at '..x..','..y)
    local c=a.c
    if not l or not b or not d then c=1
    elseif not u then c=15
    elseif d.p~=a.p and a.h>d.h+3 then c=14 end
    assert(P[c] and c~=61,'reserved or unknown palette index')
    assert(layers[a.p],'part '..tostring(a.p)..' is a layer number, not a colour. Add its name to model.layers.')
    layers[a.p]:drawPixel(x,y,P[c])
    ink:drawPixel(x,y,P[c]);norm:drawPixel(x,y,normal(a))
  end
  for k,z in pairs(cast) do
    local x,y=point(k)
    shade:drawPixel(x,y,P[z<4 and 1 or 2])
  end
  layers[#layers+1]=shade
  for layer,minimum in pairs(model.visible or {}) do
    local n=0
    for it in layers[layer]:pixels() do if it()~=0 then n=n+1 end end
    assert(n>=minimum,'turn '..r.turn..': layer '..layer..' shows only '..n..' pixels. Check occlusion.')
  end
  return ink,norm,shade,layers
end
local frames,ms={},{}
local cols=math.ceil(math.sqrt(N+1))
local rows=math.ceil((N+1)/cols)
for i=0,N do
  ms[i+1]=(i==0 or i==N) and 600 or step
  local image=Image(W*2,H*2);image:clear(P[4])
  frames[i+1]=image
end
app.fs.makeAllDirectories(path('masters'))
app.fs.makeAllDirectories(path('sprites'))
local function put(s,l,i,image)
  local old=l:cel(i)
  if old then old.image=image else s:newCel(l,i,image) end
end
for a=0,3 do
  local r=project(a)
  local sprite=Sprite(W,H,ColorMode.RGB)
  sprite:setPalette(palette)
  local layers={sprite.layers[1]}
  for i,name in ipairs(model.layers) do
    if i>1 then layers[i]=sprite:newLayer() end
    layers[i].name=name
  end
  local cast=sprite:newLayer();cast.name='Cast';cast.isVisible=false
  layers[#layers+1]=cast
  local sheets={Image(W*cols,H*rows),Image(W*cols,H*rows),Image(W*cols,H*rows)}
  for i=0,N do
    local t=i/N
    local ink,norm,shade,passes=render(r,t*t*(3-2*t))
    if i>0 then sprite:newEmptyFrame() end
    sprite.frames[i+1].duration=ms[i+1]/1000
    for j,l in ipairs(layers) do put(sprite,l,i+1,passes[j]) end
    local at=Point((i%cols)*W,i//cols*H)
    for j,image in ipairs({ink,norm,shade}) do sheets[j]:drawImage(image,at) end
    local pos=Point(a%2*W,a//2*H)
    frames[i+1]:drawImage(shade,pos,58)
    frames[i+1]:drawImage(ink,pos)
  end
  local tag=sprite:newTag(1,N+1)
  tag.name='action';tag.aniDir=AniDir.PING_PONG
  local slice=sprite:newSlice(Rectangle(0,0,W,H))
  slice.name='floor';slice.pivot=Point(r.PX,r.PY)
  local id=model.id..'_'..a
  sprite:saveAs(path('masters/'..id..'.aseprite'));sprite:close()
  for j,suffix in ipairs({'','_n','_cast'}) do
    sheets[j]:saveAs(path('sprites/'..id..suffix..'.png'))
  end
  collectgarbage('collect')
end
local file=assert(io.open(path('sprites/manifest.json'),'w'))
file:write(json.encode({id=model.id,cell=20,anchor={112,104},size={W,H},columns=cols,
 rows=rows,rotations={0,90,180,270},footprint=model.footprint,steps=N,travel_ms=model.travel_ms,durations_ms=ms}),'\n')
file:close()
frames[1]:saveAs(path('native.png'))
local proof=Sprite(4*W,4*H,ColorMode.RGB)
proof:setPalette(palette)
local k=0
local function show(i)
  k=k+1
  local shot=Image(frames[i+1])
  shot:resize(4*W,4*H)
  if k>1 then proof:newEmptyFrame() end
  put(proof,proof.layers[1],k,shot)
  proof.frames[k].duration=ms[i+1]/1000
  if i==0 or i==N then shot:saveAs(path(i==0 and 'closed.png' or 'open.png')) end
end
for i=0,N do show(i) end
for i=N-1,1,-1 do show(i) end
proof:saveCopyAs(path('motion.gif'));proof:close()
print('Workshop export complete',model.id,4*(N+1))
