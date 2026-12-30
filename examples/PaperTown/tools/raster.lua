-- Optional portable runner for these ten single-frame, binary-alpha painters.
-- Runs the supplied Lua source unchanged. It deliberately supports no other documents.
local files={}
local function join(...) return table.concat({...},"/") end
local fs={joinPath=join,makeAllDirectories=function() end,listFiles=function() return {} end}
function fs.filePath(s) return s:match("^(.*)/[^/]+$") end
function fs.normalizePath(s)
  while s:find("/[^/]+/%.%.") do s=s:gsub("/[^/]+/%.%.","",1) end
  return s
end
app={fs=fs,params={write_all=true},open=function(path) return assert(files[path],path) end}
app.pixelColor={
  rgba=function(r,g,b,a) return r | (g<<8) | (b<<16) | ((a or 255)<<24) end,
  rgbaR=function(c) return c&255 end, rgbaG=function(c) return (c>>8)&255 end,
  rgbaB=function(c) return (c>>16)&255 end, rgbaA=function(c) return (c>>24)&255 end
}
ColorMode={RGB=1}
function Point(x,y) return {x=x,y=y} end
local bitmap={}
function Image(w,h)
  if type(w)=="table" then return assert(files[w.fromFile], w.fromFile) end
  return setmetatable({width=w,height=h,data={}}, {__index=bitmap})
end
function bitmap:clear(c)
  assert(c==0 or not c)
  self.data={}
end
function bitmap:getPixel(x,y)
  x,y=math.modf(x),math.modf(y)
  if x<0 or y<0 or x>=self.width or y>=self.height then return 0 end
  return self.data[y*self.width+x] or 0
end
function bitmap:drawPixel(x,y,c)
  x,y=math.modf(x),math.modf(y)
  if x>=0 and x<self.width and y>=0 and y<self.height then self.data[y*self.width+x]=c end
end
function bitmap:drawImage(src,origin)
  for pos,c in pairs(src.data) do
    if c>>24~=0 then
      assert(c>>24==255,"unsupported partial alpha")
      self:drawPixel(origin.x+pos%src.width,origin.y+pos//src.width,c)
    end
  end
end
function bitmap:pixels()
  local i=-1
  local p=setmetatable({}, {__call=function() return self.data[i] or 0 end})
  return function()
    i=i+1
    if i>=self.width*self.height then return nil end
    p.x,p.y=i%self.width,i//self.width
    return p
  end
end
function bitmap:saveAs(path) files[path]=self end
local sprite={}
function Sprite(w,h)
  local s=setmetatable({width=w,height=h,colorMode=1,layers={},frames={1}},{__index=sprite})
  s:newLayer()
  return s
end
function sprite:newLayer()
  local layer={isVisible=true,name="Layer",cel=function(l,i) return l[i] end}
  table.insert(self.layers,layer)
  return layer
end
function sprite:newCel(layer,i,img)
  layer[i]={image=img or Image(self.width,self.height),position=Point(0,0),layer=layer}
  return layer[i]
end
function sprite:deleteCel(c) c.layer[1]=nil end
function sprite:loadPalette() end  -- the painters read GPL values themselves
function sprite:close() end
function sprite:saveAs(path)
  if path:match("%.aseprite$") then files[path]=self return end
  local result=Image(self.width,self.height)
  for _,l in ipairs(self.layers) do
    if l.isVisible and l[1] then result:drawImage(l[1].image,l[1].position) end
  end
  files[path]=result
end
sprite.saveCopyAs=sprite.saveAs

for _,stage in ipairs(arg) do dofile("aseprite/scripts_iso/"..stage..".lua") end
-- Private interchange between this runner and rebuild.py. No reference PNG is read.
local function write_plane(file,img)
  for y=0,img.height-1 do
    local row={}
    for x=0,img.width-1 do row[x+1]=string.pack("<I4",img:getPixel(x,y)) end
    file:write(table.concat(row))
  end
end
for path,obj in pairs(files) do
  local out=assert(io.open(path..".planes","wb"))
  out:write(string.pack("<I2I2I2",obj.width,obj.height,obj.layers and #obj.layers or 0))
  if obj.layers then
    for _,layer in ipairs(obj.layers) do
      out:write(string.pack("<I1s2",layer.isVisible and 1 or 0,layer.name))
      write_plane(out,layer[1].image)
    end
  else
    write_plane(out,obj)
  end
  out:close()
end
