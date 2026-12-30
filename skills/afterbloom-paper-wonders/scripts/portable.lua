-- Use the published single-frame raster API as a library. Only the PNG runtime
-- layers are emitted here. Aseprite's native export remains in the painter.
local boot=assert(io.open("raster.lua","rb"))
local base=boot:read("*a"):match("^(.-)for _,stage in ipairs%(arg%)")
boot:close()
local bitmap,sprite,files=assert(load(base.."\nreturn bitmap,sprite,files","raster"))()
app.params.out="art"
json={
 decode=function()return dofile('survey.lua')end,
 encode=function(t)
  return string.format('{"count":%d,"height":%d,"width":%d,"x":%d,"y":%d}',t.count,t.height,t.width,t.x,t.y)
 end
}
local draw=bitmap.drawImage
function bitmap:drawImage(other,offset)draw(self,other,offset or Point(0,0)) end
local newsprite=Sprite
function Sprite(w,h)
 local s=newsprite(w,h)
 s.frames={{}}
 return s
end
function sprite:newEmptyFrame() table.insert(self.frames,{}) end
function sprite:newTag()return {} end
local save=sprite.saveAs
function sprite:saveAs(path)
 if not path:match("%.aseprite$") then save(self,path) end
end
sprite.saveCopyAs=sprite.saveAs
dofile("aseprite/atlantic/fjord/build.lua")
for path,img in pairs(files) do
 local f=assert(io.open(path..".raw","wb"))
 f:write(string.pack("<I2I2",img.width,img.height))
 local pack=string.pack
 for y=0,img.height-1 do
  local row={}
  for x=0,img.width-1 do row[x+1]=pack("<I4",img.data[y*img.width+x] or 0) end
  f:write(table.concat(row))
 end
 f:close()
end
