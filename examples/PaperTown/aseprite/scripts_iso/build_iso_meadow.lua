-- Original miniature bank and meadow studies. The seven cells share a (16,26) foot.
local dir = app.fs.filePath(debug.getinfo(1, "S").source:sub(2))
local L = dofile(app.fs.joinPath(dir, "iso_lib.lua"))
local root, C = L.init()
local spr = L.newSprite(224, 32, { "shadow", "albedo", "normal" })
local shade = L.getLayerImage(spr, "shadow", 1)
local ink = L.getLayerImage(spr, "albedo", 1)
local normal = L.getLayerImage(spr, "normal", 1)
local colors = {
  d=C.pine_shade, m=C.crop_deep, g=C.grass_shade, l=C.grass_sun, h=C.grass_tip,
  o=C.ochre_light, t=C.timber_warm, b=C.timber_mid,
  w=C.paper_ivory, p=C.sakura_light, a=C.sakura_mid,
  S=C.stone_sun, M=C.stone_mid, D=C.stone_mortar, F=C.stone_shade,
}
local function sprig(slot, x, y, rows)
  local ox = 32 * slot + 16 + x
  local oy = 26 + y
  for j,row in ipairs(rows) do
    for i=1,#row do
      local key = row:sub(i,i)
      local col = colors[key]
      local px,py = ox+i-1,oy+j-1
      if col then
        assert(px >= 32*slot and px < 32*(slot+1) and py >= 0 and py < 32)
        L.px(ink,px,py,col)
        local nx = (i-1-#row*0.5) / math.max(#row,1)
        local ny = 0.82 - (j-1)/#rows*0.41
        L.px(normal,px,py,L.packNormal(nx,ny,0.69))
        if j == #rows or (j==#rows-1 and row:sub(i+1,i+1)~=".") then
          L.px(shade,px+1,py+1,C.grass_ao)
          L.px(shade,px+2,py+1,C.grass_shade)
        end
      end
    end
  end
end

-- A small cattail stand, and a staggered, shorter pair.
sprig(0,-6,-12,{
 ".....o.......",".....t.......",".....b...o...","..l..g...t.h.",
 "..lh.g...b.l.","h..l.g.h.g.l.","lh.lmg.l.gm..",".ll.mg.lgm.lh",
 "..lm.gmlm.gl.","...lmmgm.gl..","...gmdmdmm...",".gmmddmmdg...",
})
sprig(0,5,-3,{"..l.h","h.lm.","gmm.."})
sprig(1,-5,-9,{
 "..o.......","..b....hl.","..b..l.lm.","..m..l.g..","l.g..gm..l",
 ".lg.lgm.hl","..gmgdglm.","..mmdmgm..",".gddmdg...",
})
sprig(1,-10,-3,{"l..h",".lg.","..m."})
-- Split stones nest under blades, with light only on their upper planes.
sprig(2,-6,-5,{"..SSM...","SSMMMMF.","MMMFFFD.","FFDDDDg.","glgmm..."})
sprig(2,2,-2,{"SMF","FDD"})
sprig(2,-9,-4,{"h..h","l.l.",".gm."})
sprig(2,6,-5,{"..l","h.g","gm."})
-- A broken ribbon of cream, butter and blush. Avoid a single dark outline.
sprig(3,-6,-6,{"..w....","..ow.l.","..g.lg.","h.g.g.h","lgmm.lg",".gmdmg."})
sprig(3,4,-4,{".w.", "wow", ".m.", "gmh"})
sprig(3,-10,-3,{"h.l.","lmg.",".mg."})
sprig(4,-7,-4,{"..p.","paal",".mg.","gm.."})
sprig(4,-1,-7,{"...w...",".wpoa..","..ag.l.","...m.l.","h..mgl.",".lmmlm.","..gmdg."})
sprig(4,8,-2,{"h.l","gm."})
-- Low grasses with separate sunward tips.
sprig(5,-4,-6,{"h...l...","l...g.h.",".l.lg.lh",".gmg.lg.","..mgmg..",".gmmd..."})
sprig(5,4,-4,{"..h","l.l",".lm",".mm"})
sprig(5,-8,-2,{"h.l","gm."})
sprig(6,-6,-3,{"..ow.","l.mg.",".gm.."})
sprig(6,2,-4,{"h..w",".l.o",".lmm","..g."})
sprig(6,8,-2,{"l.h","gm."})

L.syncNormalMap(ink,shade,normal,0,0,223,31,L.NORM_CAMERA,L.NORM_GROUND)
local master = app.fs.joinPath(root, "aseprite", "iso", "meadow.aseprite")
local target = app.fs.joinPath(root, "godot", "assets", "iso", "sprites")
app.fs.makeAllDirectories(target)
spr:saveCopyAs(master)
L.exportLayersPNG(spr, { "shadow","albedo" }, app.fs.joinPath(target, "meadow.png"))
L.exportLayerPNG(spr, "normal", app.fs.joinPath(target, "meadow_n.png"))
spr:close()
