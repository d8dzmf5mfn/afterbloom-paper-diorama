-- Shared plotter for Tidepost. Each brush stroke resolves all three maps.
local here = app.fs.filePath(debug.getinfo(1, "S").source:sub(2))
local L = dofile(app.fs.joinPath(here, "iso_lib.lua"))
local root,C = L.init()
local I = {L=L,C=C,root=root}
local spr,norm,emit,art,names,ox,oy
local function layer(k) art=L.getLayerImage(spr,k,1) end
function I.start(w,h,x,y,parts)
  local stack={}
  for _,name in ipairs(parts) do table.insert(stack,name) end
  names,ox,oy=parts,x,y
  table.insert(stack,"normal")
  table.insert(stack,"emit")
  spr=L.newSprite(w,h,stack)
  norm=L.getLayerImage(spr,"normal",1)
  emit=L.getLayerImage(spr,"emit",1)
  layer(parts[1])
end
I.layer=layer
function I.offset(x,y) ox,oy=x,y end
function I.dot(x,y,c,n,e)
  x,y=math.floor(ox+x),math.floor(oy+y)
  assert(x>=0 and y>=0 and x<spr.width and y<spr.height, "outside at "..x..","..y)
  L.px(art,x,y,c)
  L.px(norm,x,y,n or L.NORM_CAMERA)
  L.px(emit,x,y,e or L.TRANSPARENT)
end
function I.line(x1,y1,x2,y2,c,n,e)
  local d=math.max(1,math.abs(x2-x1),math.abs(y2-y1))
  for i=0,d do
    I.dot(x1+math.floor((x2-x1)*i/d+0.5),y1+math.floor((y2-y1)*i/d+0.5),c,n,e)
  end
end
function I.export(key)
  for _,l in ipairs(spr.layers) do l.isVisible=(l.name~="normal" and l.name~="emit") end
  local base=app.fs.joinPath(root,"godot","assets","iso","harbor",key)
  L.saveAndExport(spr,app.fs.joinPath(root,"aseprite","iso",key..".aseprite"),nil)
  L.exportLayersPNG(spr,names,base..".png")
  L.exportLayerPNG(spr,"normal",base.."_n.png")
  if key~="rail" then L.exportLayerPNG(spr,"emit",base.."_emit.png") end
  spr:close()
  print("Tidepost — "..key)
end
return I
