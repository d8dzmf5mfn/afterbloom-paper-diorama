local path=app.fs.filePath(app.fs.filePath(debug.getinfo(1,"S").source:sub(2)))
local function read(name)
  return Image{fromFile=app.fs.joinPath(path,'preview/sprites/'..name..'.png')}
end
local wrong,wrong_shadow,checked=0,0,0
for i=0,3 do
  local s=app.open(app.fs.joinPath(path,'masters','tea_'..i..'.aseprite'))
  assert(s.width==144 and s.height==112 and #s.frames==9)
  for j=1,#s.frames do
    local key="tea_"..i.."_"..(j-1)
    local out=Image(s.spec)
    out:drawSprite(s,j)
    local shade=Image(s.spec)
    local cel=s.layers[7]:cel(j)
    shade:drawImage(cel.image,cel.position)
    local image=read(key);local cast=read(key..'_cast')
    for y=0,s.height-1 do for x=0,s.width-1 do
      if out:getPixel(x,y)~=image:getPixel(x,y) then wrong=wrong+1 end
      if shade:getPixel(x,y)~=cast:getPixel(x,y) then wrong_shadow=wrong_shadow+1 end
    end end
    checked=checked+1
  end
  s:close()
end
print('Master frames',checked,'visible mismatches',wrong,'shadow mismatches',wrong_shadow)
assert(wrong+wrong_shadow==0)
