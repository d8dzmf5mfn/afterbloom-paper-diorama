-- Three miniature stamps on a dedicated strip.
local scriptDir = app.fs.filePath(debug.getinfo(1, "S").source:sub(2))
local L = dofile(app.fs.joinPath(scriptDir, "iso_lib.lua"))
local root, C = L.init()

local aseDir = app.fs.joinPath(root, "aseprite", "iso")
local uiDir  = app.fs.joinPath(root, "godot", "assets", "iso", "ui")
do
  local spr = L.newSprite(96, 32, { "stamps" })
  local img = L.getLayerImage(spr, "stamps", 1)

  -- Helper: draw a crisp 2:1 miniature diamond plinth (width W=24, height H=12, thickness T=3)
  -- Centered at (ox + 16, oy + cy)
  local function drawMiniDiamondSlab(ox, oy, topY, W, thick, topFn, swCol, seCol)
    local H = math.floor(W / 2)
    local halfW = math.floor(W / 2)
    local xOff = 16 - halfW
    -- Top diamond face
    for r = 0, H - 1 do
      local xl, xr = L.diamondSpan(r, W)
      for lx = xl, xr do
        local col = topFn(lx, r, W, H)
        if col then
          L.px(img, ox + xOff + lx, oy + topY + r, col)
        end
      end
    end
    -- SW & SE cutaway plinth faces
    local midR = math.floor(H / 2)
    for dx = 0, halfW - 1 do
      local yTop = topY + midR + math.floor(dx / 2)
      for t = 1, thick do
        L.px(img, ox + xOff + dx, oy + yTop + t, swCol)
        L.px(img, ox + xOff + W - 1 - dx, oy + yTop + t, seCol)
      end
    end
  end

  -- Helper: draw a crisp 2:1 isometric cuboid (uLen along SE, vLen along SW, hPx tall)
  -- Bottom-most front corner is at (bx, by)
  local function drawIsoBox(ox, oy, bx, by, uLen, vLen, hPx, topCol, swCol, seCol, clip)
    -- Top diamond parallelogram
    for u = 0, uLen do
      for v = 0, vLen do
        local px = ox + bx + (u - v)
        local py = oy + by - hPx - math.floor((u + v) / 2)
        local c = (type(topCol) == "function") and topCol(u, v) or topCol
        if c then L.px(img, px, py, c, clip) end
      end
    end
    -- SW wall (left-front, u = 0, v = 0..vLen)
    for v = 0, vLen do
      local px = ox + bx - v
      local yBase = oy + by - math.floor(v / 2)
      for z = 0, hPx do
        local c = (type(swCol) == "function") and swCol(v, z) or swCol
        if c then L.px(img, px, yBase - z, c, clip) end
      end
    end
    -- SE wall (right-front, v = 0, u = 0..uLen)
    for u = 0, uLen do
      local px = ox + bx + u
      local yBase = oy + by - math.floor(u / 2)
      for z = 0, hPx do
        local c = (type(seCol) == "function") and seCol(u, z) or seCol
        if c then L.px(img, px, yBase - z, c, clip) end
      end
    end
  end

  -- Stamp 0: PATH (24x12 diamond slab with cobblestone road crossing sunlit meadow)
  do
    local ox, oy = 0, 0
    drawMiniDiamondSlab(ox, oy, 11, 24, 3, function(lx, ly, W, H)
      local dx = lx - (W / 2 - 0.5)
      local dy = ly - (H / 2 - 0.5)
      local u = dy + dx * 0.5 + 6
      local v = dy - dx * 0.5 + 6
      if math.abs(u - 6.0) <= 2.6 then
        return L.cobblePixel(u * 1.2, v * 1.2, 3001)
      elseif math.abs(u - 6.0) <= 3.2 then
        return C.stone_mortar
      else
        return ((lx + ly) % 3 == 0) and C.grass_mid or C.grass_sun
      end
    end, C.stone_light, C.stone_mid)
    L.addOutline(img, ox + 1, oy + 6, ox + 30, oy + 29, C.ink, false)
  end

  -- Stamp 1: COTTAGE (miniature 2:1 half-timbered terracotta cottage!)
  do
    local ox, oy = 32, 0
    local clip = { ox + 1, oy + 1, ox + 30, oy + 30 }
    -- Cottage walls box (bx=15, by=28, uLen=10 SE, vLen=10 SW, hPx=10)
    drawIsoBox(ox, oy, 15, 28, 10, 10, 10,
      C.plaster_sun,
      -- SW sunlit half-timber wall
      function(v, z)
        if z == 0 or z == 1 then return C.stone_light end
        if z == 10 or v == 0 or v == 10 or v == 5 then return C.timber_dark end
        if v >= 2 and v <= 4 and z >= 2 and z <= 6 then return C.timber_mid end -- door
        if v >= 7 and v <= 8 and z >= 5 and z <= 7 then return C.emit_gold end -- warm window
        if z == 6 then return C.timber_dark end
        return (z >= 7) and C.plaster_sun or C.plaster_mid
      end,
      -- SE shaded half-timber wall
      function(u, z)
        if z == 0 or z == 1 then return C.stone_mid end
        if z == 10 or u == 0 or u == 10 or u == 5 then return C.timber_dark end
        if u >= 2 and u <= 4 and z >= 5 and z <= 7 then return C.emit_gold end
        if u >= 7 and u <= 8 and z >= 5 and z <= 7 then return C.window_glass end
        if z == 6 then return C.timber_dark end
        return C.plaster_shade
      end,
      clip
    )
    -- Pitched terracotta gable roof (ridge running SW->NE along v axis, sloping down along u)
    -- Front-SW gable triangle (v = 10 -> sits on SW wall; ridge rises up to z = 18 at u = 5)
    for u = -1, 11 do
      local ridgeDist = math.abs(u - 5)
      local roofZ = 18 - math.floor(ridgeDist * 1.35)
      for v = -1, 11 do
        local px = ox + 15 + (u - v)
        local py = oy + 28 - roofZ - math.floor((u + v) / 2)
        local col
        if u == 5 then
          col = C.terra_sun -- sunlit roof ridge highlight
        elseif u < 5 then
          col = ((v + u) % 2 == 0) and C.terra_sun or C.terra_mid -- sunlit upper-left slope
        else
          col = ((v + u) % 2 == 0) and C.terra_mid or C.terra_shade -- shaded SE slope
        end
        L.px(img, px, py, col, clip)
        L.px(img, px, py + 1, (u < 5) and C.terra_mid or C.terra_deep, clip)
      end
    end
    -- Fill SW gable cream plaster triangle beneath eaves
    for u = 1, 9 do
      local ridgeDist = math.abs(u - 5)
      local roofZ = 17 - math.floor(ridgeDist * 1.35)
      local px = ox + 15 + u - 10
      local yBase = oy + 28 - math.floor((u + 10) / 2)
      for z = 11, roofZ - 1 do
        local c = (u == 5) and C.timber_dark or C.plaster_sun
        L.px(img, px, yBase - z, c, clip)
      end
    end
    -- Cute miniature brick chimney near top crest
    L.rect(img, ox + 18, oy + 5, 3, 5, C.brick_warm, clip)
    L.hline(img, ox + 18, oy + 5, 3, C.stone_sun, clip)
    L.vline(img, ox + 20, oy + 6, 4, C.terra_deep, clip)
    L.addOutline(img, ox + 1, oy + 2, ox + 30, oy + 30, C.ink, false)
  end

  -- Stamp 2: DEMOLISH / CLEAR SPADE (cozy tilted garden spade over 2:1 terracotta dashed diamond!)
  do
    local ox, oy = 64, 0
    local clip = { ox + 1, oy + 1, ox + 30, oy + 30 }
    -- Draw spade first and outline it cleanly, THEN paint delicate terracotta dashed diamond on empty bg pixels
    local blade = {
      "......OO....",
      ".....OSMO...",
      "....OSSMMO..",
      "...OSSMMMO..",
      "..OSSMMMMO..",
      "..OSMMMMDO..",
      "...OMMMDO...",
      "....OMDO....",
      ".....OO.....",
    }
    local bLeg = { O = C.ink, S = C.stone_crown, M = C.stone_light, D = C.stone_mortar }
    L.stampGrid(img, ox + 6, oy + 14, blade, bLeg, clip, false)
    -- Wooden shaft going diagonally up-right from blade collar (12, 15) to (22, 5)
    for i = 0, 9 do
      L.px(img, ox + 12 + i, oy + 15 - i, C.timber_warm, clip)
      L.px(img, ox + 13 + i, oy + 15 - i, C.timber_mid, clip)
    end
    -- D-grip handle at top-right (21..25, 4..8)
    L.hline(img, ox + 21, oy + 4, 4, C.ochre_light, clip)
    L.vline(img, ox + 24, oy + 4, 4, C.timber_warm, clip)
    L.hline(img, ox + 21, oy + 7, 4, C.timber_mid, clip)
    -- Crisp ink outline strictly around the spade
    L.addOutline(img, ox + 5, oy + 2, ox + 27, oy + 25, C.ink, false)
    -- Subtle 2:1 terracotta clearing diamond outline behind spade (drawn only on transparent pixels)
    for r = 0, 11 do
      local xl, xr = L.diamondSpan(r, 24)
      if r % 2 == 0 then
        local pts = {
          { ox + 4 + xl,     oy + 17 + r },
          { ox + 4 + xl + 1, oy + 17 + r },
          { ox + 4 + xr,     oy + 17 + r },
          { ox + 4 + xr - 1, oy + 17 + r },
        }
        for _, pt in ipairs(pts) do
          if not L.isOpaque(L.getPx(img, pt[1], pt[2])) then
            L.px(img, pt[1], pt[2], C.terra_mid, clip)
          end
        end
      end
    end
  end

  L.saveAndExport(
    spr,
    app.fs.joinPath(aseDir, "ui_tools.aseprite"),
    app.fs.joinPath(uiDir, "ui_tools.png")
  )
  spr:close()
  print("Built ui_tools.png")
end
