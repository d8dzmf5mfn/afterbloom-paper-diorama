-- Neutral vellum sheet only, with six pictograms.
--   aseprite/iso/ui_vellum_plate.aseprite      -> godot/assets/iso/ui/ui_vellum_plate.png      (96 x 48)
--
-- Strictly locked to aseprite/palettes/afterbloom_iso_paper.gpl (96 colors).
-- Binary alpha (0 or 255), ZERO #000000, ZERO #FFFFFF, ZERO Mayor Crimson (#C63F35), ZERO 1x1 strays.

local scriptDir = app.fs.filePath(debug.getinfo(1, "S").source:sub(2))
local L = dofile(app.fs.joinPath(scriptDir, "iso_lib.lua"))
local root, C = L.init()

local aseDir = app.fs.joinPath(root, "aseprite", "iso")
local uiDir  = app.fs.joinPath(root, "godot", "assets", "iso", "ui")
app.fs.makeAllDirectories(aseDir)
app.fs.makeAllDirectories(uiDir)

local function assertGrid(rows, expW, expH, label)
  assert(#rows == expH, label .. ": expected " .. tostring(expH) .. " rows, got " .. tostring(#rows))
  for r, row in ipairs(rows) do
    assert(#row == expW, label .. " row " .. tostring(r) .. ": expected " .. tostring(expW) .. " cols, got " .. tostring(#row))
  end
end

local function put(img, x, y, col)
  if col and x >= 0 and y >= 0 and x < img.width and y < img.height then
    img:drawPixel(x, y, col)
  end
end

local function fillRect(img, x, y, w, h, col)
  for yy = y, y + h - 1 do
    for xx = x, x + w - 1 do
      put(img, xx, yy, col)
    end
  end
end

-- ============================================================================
-- 1. ui_vellum_plate.png (96 x 48)
--    Row 0 (y=0..23): 4 x 24x24 (8x8 corner) translucent 2-pass vellum 9-slices
--      (0,0)  Day Fill   | (24,0) Day Frame
--      (48,0) Night Fill | (72,0) Night Frame
--    Row 1 (y=24..39): 6 x 16x16 UI & Tutorial Pictograms
--      (0,24)  Brass Pocket Clock   | (16,24) Fold Chevrons (L/R 8x16)
--      (32,24) Mouse LMB Click Cue  | (48,24) Cobblestone Road Drag Cue
--      (64,24) Compass Rotate Cue   | (80,24) Bouncing World Pointer Arrow
-- ============================================================================
do
  local spr = L.newSprite(96, 48, { "vellum" })
  local img = L.getLayerImage(spr, "vellum", 1)

  local function drawVellumFill(ox, oy, body, hi, shade)
    fillRect(img, ox + 1, oy + 1, 22, 22, body)
    fillRect(img, ox + 2, oy + 1, 19, 1, hi)
    fillRect(img, ox + 1, oy + 2, 1, 19, hi)
    fillRect(img, ox + 2, oy + 22, 20, 1, shade)
    fillRect(img, ox + 22, oy + 2, 1, 20, shade)
    put(img, ox + 1, oy + 1, L.TRANSPARENT)
    put(img, ox + 22, oy + 1, L.TRANSPARENT)
    put(img, ox + 1, oy + 22, L.TRANSPARENT)
    put(img, ox + 22, oy + 22, L.TRANSPARENT)
  end

  local function drawVellumFrame(ox, oy, pal)
    local leg = {
      O = pal.ink,
      H = pal.rim_hi,
      S = pal.rim_shade,
      T = pal.tick,
      G = pal.pin_hi,
      M = pal.pin_mid,
    }
    local cTL = {
      "..OOOOOO",
      ".OHHHHHH",
      "OHGMTTTT",
      "OHMT....",
      "OHT.....",
      "OHT.....",
      "OH......",
      "OH......",
    }
    local cTR = {
      "OOOOOO..",
      "HHHHHHO.",
      "TTTTGMSO",
      "....MTHO",
      ".....TSO",
      ".....TSO",
      "......SO",
      "......SO",
    }
    local cBL = {
      "OH......",
      "OH......",
      "OHT.....",
      "OHT.....",
      "OHMT....",
      "OHGMTTTT",
      ".OSSSSSS",
      "..OOOOOO",
    }
    local cBR = {
      "......SO",
      "......SO",
      ".....TSO",
      ".....TSO",
      "....MTSO",
      "TTTTGMSO",
      "SSSSSSO.",
      "OOOOOO..",
    }
    local eTop   = { "OOOOOOOO", "HHHHHHHH", "........", "........", "........", "........", "........", "........" }
    local eBot   = { "........", "........", "........", "........", "........", "........", "SSSSSSSS", "OOOOOOOO" }
    local eLeft  = { "OH......", "OH......", "OH......", "OH......", "OH......", "OH......", "OH......", "OH......" }
    local eRight = { "......SO", "......SO", "......SO", "......SO", "......SO", "......SO", "......SO", "......SO" }

    L.stampGrid(img, ox + 0,  oy + 0,  cTL,    leg, nil, false)
    L.stampGrid(img, ox + 8,  oy + 0,  eTop,   leg, nil, false)
    L.stampGrid(img, ox + 16, oy + 0,  cTR,    leg, nil, false)
    L.stampGrid(img, ox + 0,  oy + 8,  eLeft,  leg, nil, false)
    L.stampGrid(img, ox + 16, oy + 8,  eRight, leg, nil, false)
    L.stampGrid(img, ox + 0,  oy + 16, cBL,    leg, nil, false)
    L.stampGrid(img, ox + 8,  oy + 16, eBot,   leg, nil, false)
    L.stampGrid(img, ox + 16, oy + 16, cBR,    leg, nil, false)
  end

  drawVellumFill(0, 0, C.paper_cream, C.paper_ivory, C.plaster_sun)
  drawVellumFrame(24, 0, {
    ink       = C.ink,
    rim_hi    = C.paper_ivory,
    rim_shade = C.plaster_mid,
    tick      = C.stone_mortar,
    pin_hi    = C.ochre_light,
    pin_mid   = C.timber_warm,
  })

  drawVellumFill(48, 0, C.night_indigo, C.tunic_navy, C.night_deep)
  drawVellumFrame(72, 0, {
    ink       = C.night_deep,
    rim_hi    = C.window_glass,
    rim_shade = C.coal_deep,
    tick      = C.tunic_cobalt,
    pin_hi    = C.emit_gold,
    pin_mid   = C.amber,
  })

  local clockLeg = {
    O = C.ink, G = C.emit_gold, M = C.ochre_mid, D = C.timber_warm,
    I = C.paper_ivory, C = C.paper_cream, S = C.plaster_mid, T = C.terra_mid,
  }
  local clockGrid = {
    "......OOOO......",
    ".....OGMMDO.....",
    "......OOOO......",
    "....OOGGGMOO....",
    "...OGMIICCMDO...",
    "..OGMICCICCMSO..",
    "..OMICICICCISO..",
    "..OMICCIOCCCSO..",
    "..OMICCIOTCCSO..",
    "..OMICCCCTCSSO..",
    "..ODICCCCCSSDO..",
    "...ODMSSSSMDO...",
    "....OODDDDOO....",
    "......OOOO......",
    "................",
    "................",
  }
  assertGrid(clockGrid, 16, 16, "clock")
  L.stampGrid(img, 0, 24, clockGrid, clockLeg, nil, false)

  local chevLeg = { O = C.ink, T = C.terra_mid, H = C.terra_sun }
  local chevGrid = {
    "................",
    "................",
    "................",
    "....OO....OO....",
    "...OHO....OHO...",
    "..OHTO....OTHO..",
    ".OHTO......OTHO.",
    ".OTTO......OTTO.",
    "..OTTO....OTTO..",
    "...OTO....OTO...",
    "....OO....OO....",
    "................",
    "................",
    "................",
    "................",
    "................",
  }
  assertGrid(chevGrid, 16, 16, "chevrons")
  L.stampGrid(img, 16, 24, chevGrid, chevLeg, nil, false)

  local mouseLeg = {
    O = C.ink, I = C.paper_ivory, C = C.paper_cream, S = C.plaster_mid,
    T = C.terra_mid, H = C.terra_sun, G = C.emit_gold,
  }
  local mouseGrid = {
    "..GG............",
    ".GG.OOOOOOO.....",
    "...OHTTOIICO....",
    "..OHTTTOICCSO...",
    "..OHTTTOICCSO...",
    "..OHTTTOICCSO...",
    "..OOTTTTOCCSO...",
    "..OICCCCCCCSO...",
    "..OICCCCCCCSO...",
    "..OICCCCCCCSO...",
    "..OICCCCCSSSO...",
    "...OISSSSSSO....",
    "....OOOOOOO.....",
    "................",
    "................",
    "................",
  }
  assertGrid(mouseGrid, 16, 16, "mouse")
  L.stampGrid(img, 32, 24, mouseGrid, mouseLeg, nil, false)

  local roadLeg = {
    O = C.ink, L = C.stone_sun, M = C.stone_mid, D = C.stone_shade,
    T = C.terra_mid, H = C.terra_sun,
  }
  local roadGrid = {
    "........OOO.....",
    ".......OHTTO....",
    "......OHHTTO....",
    ".......OOTTO....",
    "......OO..OO....",
    "....OOOOOO......",
    "..OOLLLLMMOO....",
    ".OLLMLLMMMDMO...",
    "OLLMLLMMDMDDMO..",
    ".OOMLMMDMDDMO...",
    "...OOMMDMMOO....",
    ".....OOOOO......",
    "................",
    "................",
    "................",
    "................",
  }
  assertGrid(roadGrid, 16, 16, "roadCue")
  L.stampGrid(img, 48, 24, roadGrid, roadLeg, nil, false)

  local rotLeg = {
    O = C.ink, G = C.emit_gold, M = C.ochre_mid, T = C.terra_mid,
    H = C.terra_sun, I = C.paper_ivory,
  }
  local rotGrid = {
    ".....OOOOOO.....",
    "...OOGGGGGMOO...",
    "..OGMOOOOOOGMO..",
    ".OGMO..OO..OHTO.",
    ".OMO..OHTO..OHO.",
    ".OMO.OHTTOO..OO.",
    ".OMO..OIIO......",
    "..OO..OIIO..OO..",
    "......OIIO..OMO.",
    ".OO..OOMMO..OMO.",
    ".OHO..OOOO..OMO.",
    ".OTHOOOOOOOGMMO.",
    "..OOGGGGGMMOO...",
    ".....OOOOOO.....",
    "................",
    "................",
  }
  assertGrid(rotGrid, 16, 16, "rotCue")
  L.stampGrid(img, 64, 24, rotGrid, rotLeg, nil, false)

  local ptrLeg = {
    O = C.ink, H = C.terra_sun, T = C.terra_mid, D = C.terra_deep,
    G = C.emit_gold, I = C.emit_core,
  }
  local ptrGrid = {
    ".....OOOOOO.....",
    "....OHHGGDDO....",
    "....OHIGTTDO....",
    "....OHTTTTDO....",
    "....OHTTTTDO....",
    ".OOOOHTTTTDOOOO.",
    "OHHHHTTTTTTDDDDO",
    ".OOHHTTTTTTDDOO.",
    "..OOHHTTTTDDOO..",
    "...OOHHTTDDOO...",
    "....OOHHDDOO....",
    ".....OOHDOO.....",
    "......OOOO......",
    ".......OO.......",
    "................",
    "................",
  }
  assertGrid(ptrGrid, 16, 16, "worldPointer")
  L.stampGrid(img, 80, 24, ptrGrid, ptrLeg, nil, false)

  L.saveAndExport(
    spr,
    app.fs.joinPath(aseDir, "ui_vellum_plate.aseprite"),
    app.fs.joinPath(uiDir, "ui_vellum_plate.png")
  )
end
