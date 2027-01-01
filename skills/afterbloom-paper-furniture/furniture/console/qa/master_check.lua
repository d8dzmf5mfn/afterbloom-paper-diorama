local join=app.fs.joinPath
local root=app.fs.filePath(app.fs.filePath(debug.getinfo(1,'S').source:sub(2)))
local which=app.params.stage=='yes' and 'qa/review' or 'masters'
local out=join(root,'preview','sprites')
local file=assert(io.open(join(out,'horizon.json'),'r'))
local meta=json.decode(file:read('*a'));file:close()
local frames,errors,strays=0,0,0
local function check(m,part,j)
  local n,pos=0,{}
  local function full(x,y)return m:getPixel(x,y)~=0 end
  for it in m:pixels() do if it()~=0 then
    local x,y=it.x,it.y
    if not(full(x-1,y) or full(x+1,y) or full(x,y-1) or full(x,y+1)) then
      n=n+1
      if #pos<4 then pos[#pos+1]=x..','..y end
    end
  end end
  if n>0 then print(part,j,n,table.concat(pos,' ')) end
  strays=strays+n
end
for turn=0,3 do
  local id='horizon_'..turn
  local s=app.open(join(root,which,id..'.aseprite'))
  local body=Image{fromFile=join(out,id..'.png')}
  local cast=Image{fromFile=join(out,id..'_cast.png')}
  print(id,#s.frames,s.width,s.height)
  assert(s.width==meta.size[1] and s.height==meta.size[2] and #s.frames==60 and #s.layers==8)
  assert(#s.tags==3 and s.tags[1].name=='raise' and s.tags[2].name=='switch_on' and s.tags[3].name=='dusk')
  assert(s.tags[3].fromFrame.frameNumber==37 and s.tags[3].toFrame.frameNumber==60)
  local points={}
  for _,v in ipairs(s.slices) do points[v.name]=v.pivot end
  assert(points.floor.x==meta.anchor[1] and points.floor.y==meta.anchor[2])
  assert(not s.layers[8].isVisible)
  local duration=0
  for j,n in ipairs(meta.durations_ms) do
    local frame=Image(s.spec)
    frame:drawSprite(s,j)
    local area=Rectangle((j-1)%10*s.width,((j-1)//10)*s.height,s.width,s.height)
    if not frame:isEqual(Image(body,area)) then errors=errors+1 end
    for k,l in ipairs(s.layers) do
      local cel=l:cel(j)
      local pass=Image(s.spec)
      if cel then pass:drawImage(cel.image,cel.position) end
      if k==8 and not pass:isEqual(Image(cast,area)) then errors=errors+1 end
      check(pass,l.name,j)
    end
    assert(math.abs(1000*s.frames[j].duration-n)<.01)
    duration=duration+n*((j==1 or j>=37) and 1 or 2)
    frames=frames+1
  end
  assert(duration==meta.cycle_ms)
  s:close()
end
print('Checked '..frames..' master frames, '..errors..' mismatched images and '..strays..' disconnected pixels')
assert(frames==240 and errors==0 and strays==0)
print('Horizon verified')
