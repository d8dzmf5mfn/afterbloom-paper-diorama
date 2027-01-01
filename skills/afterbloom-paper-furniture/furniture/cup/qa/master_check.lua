-- Compare the final saved documents with every atlas pixel and hidden cast.
local join=app.fs.joinPath
local dir=app.fs.filePath(debug.getinfo(1,'S').source:sub(2))
local root=app.fs.filePath(dir)
local folder=app.params.stage=='yes' and join(dir,'review-masters') or join(root,'masters')
local out=join(root,'preview','sprites')
local file=assert(io.open(join(out,'cup.json'),'r'))
local m=json.decode(file:read('*a'))
file:close()
local pc=app.pixelColor
local frames,wrong,solo=0,0,0
local identical={}
local function read(id) return Image{fromFile=join(out,id..'.png')} end
local function check_cel(s,layer,n)
  local cel=assert(layer:cel(n))
  local im=cel.image
  local singletons={}
  local function solid(x,y)
    return x>=0 and y>=0 and x<im.width and y<im.height and pc.rgbaA(im:getPixel(x,y))>0
  end
  for it in im:pixels() do
    local c=it()
    local x,y=it.x,it.y
    if pc.rgbaA(c)~=0 then
      assert(pc.rgbaA(c)==255)
      if not (solid(x-1,y) or solid(x+1,y) or solid(x,y-1) or solid(x,y+1)) then
        local i=x+cel.position.x
        local j=y+cel.position.y
        singletons[#singletons+1]=i..','..j
        solo=solo+1
      end
    end
  end
  if #singletons>0 and (n==1 or layer.name=='Window reflection' or layer.name=='Steam') then
    print(layer.name,n,table.concat(singletons,' '))
  end
end
for _,name in ipairs({'cup'}) do
  local meta=m.clips[name]
  local w=meta.size
  for a=0,3 do
    local id=name..'_'..a
    local s=assert(app.open(join(folder,id..'.aseprite')))
    local atlas=read(id)
    local cast=read(id..'_cast')
    print('Reading',id)
    assert(s.width==w and s.height==w and #s.layers==8 and #s.frames==#meta.ms)
    assert(s.tags[1].name=='steep' and s.tags[1].fromFrame.frameNumber==1 and s.tags[1].toFrame.frameNumber==#meta.ms)
    assert(s.slices[1].pivot.x==meta.anchor[1] and s.slices[1].pivot.y==meta.anchor[2])
    assert(s.layers[1].isVisible==false and s.layers[8].opacity==147)
    local first={}
    for i=1,#s.frames do
      local frame=Image(s.spec)
      frame:drawSprite(s,i)
      local cel=s.layers[1]:cel(i)
      local shade=Image(s.spec)
      shade:drawImage(cel.image,cel.position)
      local ox,oy=((i-1)%meta.columns)*w,((i-1)//meta.columns)*w
      for y=0,w-1 do for x=0,w-1 do
        if frame:getPixel(x,y)~=atlas:getPixel(ox+x,oy+y)then wrong=wrong+1 end
        if shade:getPixel(x,y)~=cast:getPixel(x,y)then wrong=wrong+1 end
      end end
      assert(math.abs(s.frames[i].duration*1000-meta.ms[i])<.01)
      for j,layer in ipairs(s.layers) do
        local cell=layer:cel(i)
        -- Compare entire registered layers rather than a crop. Only the
        -- handle changes position and occlusion when the camera turns.
        if j~=6 then
          local key=j*100+i
          local registered=Image(s.spec)
          registered:drawImage(cell.image,cell.position)
          if a==0 then identical[key]=registered
          else assert(identical[key]:isEqual(registered),layer.name..' varies at turn '..a) end
        end
        if j<=6 then
          if i==1 then first[j]=cell
          else
            assert(first[j].image:isEqual(cell.image) and first[j].position==cell.position)
          end
        end
        if i==1 or j>6 and a==0 then check_cel(s,layer,i) end
      end
      frames=frames+1
    end
    s:close()
  end
end
print('Checked '..frames..' composited frames and casts. Mismatches '..wrong..'. Unconnected raw pixels '..solo..'.')
assert(frames==160 and wrong==0 and solo==0)
print('Masters verified')
