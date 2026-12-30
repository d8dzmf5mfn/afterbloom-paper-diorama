-- Two ASCII faces. The body is drawn at native size. Counters use the classic bold sheet.
local scriptDir = app.fs.filePath(debug.getinfo(1, "S").source:sub(2))
local L = dofile(app.fs.joinPath(scriptDir, "iso_lib.lua"))
local root, C = L.init()

local aseDir = app.fs.joinPath(root, "aseprite", "iso")
local uiDir  = app.fs.joinPath(root, "godot", "assets", "iso", "ui")

local INK_COL = C.paper_ivory -- #FCF9EF (252, 249, 239) — locked palette slot #6

local function jsonEscape(s)
  local out = s:gsub("\\", "\\\\"):gsub("\"", "\\\"")
  return out
end

-- Original 11-pixel capitals and 8-pixel lowercase for 1:1 tray lettering.
-- Each pair of hex digits is one horizontal ink mask, read from left to right.
-- Shorter letters sit on the baseline. The optional last argument is the drop.
local REG_GLYPHS = {}
local function glyph(key, rows, drop)
  local bitmap = {}
  for row in rows:gmatch("%x%x") do
    local line, bits = "", tonumber(row, 16)
    for i = 7,0,-1 do
      line = line .. ((bits & (1 << i)) ~= 0 and "#" or ".")
    end
    table.insert(bitmap, line)
  end
  local desc = drop or 0
  REG_GLYPHS[key] = { y=12-#bitmap+desc, r=bitmap, tabular=key:match("^%d$") ~= nil }
end

glyph("A","0814142222223e41414141")
glyph("B","7e414141417e414141417e")
glyph("C","3e4141404040404041413e")
glyph("D","7c4241414141414141427c")
glyph("E","7f404040407c404040407f")
glyph("F","7f404040407c4040404040")
glyph("G","3e414140404f414141433d")
glyph("H","41414141417f4141414141")
glyph("I","1f0404040404040404041f")
glyph("J","0f0202020202020222221c")
glyph("K","4142444850605048444241")
glyph("L","404040404040404040407f")
glyph("M","81c3c3a5a5999981818181")
glyph("N","4161615151494945454341")
glyph("O","3e4141414141414141413e")
glyph("P","7e414141417e4040404040")
glyph("Q","3e4141414141414149453e01",1)
glyph("R","7e414141417e4844444241")
glyph("S","3e414140201c020141413e")
glyph("T","7f08080808080808080808")
glyph("U","414141414141414141413e")
glyph("V","4141414122222214140808")
glyph("W","81818181819999a5a54242")
glyph("X","4141222214081422224141")
glyph("Y","4141222214080808080808")
glyph("Z","7f0102040408101020407f")

glyph("a","1e21011f2121231d")
glyph("b","2020202e3121212121312e")
glyph("c","1e2120202020211e")
glyph("d","0101011d2321212121231d")
glyph("e","1e21213f2020211e")
glyph("f","0708081e08080808080808")
glyph("g","1d2321212121231d01211e",3)
glyph("h","2020202e31212121212121")
glyph("i","0100000101010101010101")
glyph("j","0100000101010101010101010106",3)
glyph("k","2020202224283028242221")
glyph("l","0202020202020202020201")
glyph("m","b6c9898989898989")
glyph("n","2e31212121212121")
glyph("o","1e2121212121211e")
glyph("p","2e3121212121312e202020",3)
glyph("q","1d2321212121231d010101",3)
glyph("r","0b0c080808080808")
glyph("s","1e21201c0201211e")
glyph("t","08081e08080808080809 06")
glyph("u","212121212121231d")
glyph("v","2121211212120c0c")
glyph("w","8181898989555522")
glyph("x","2121120c0c122121")
glyph("y","2121212112120c0c080830",3)
glyph("z","3f0102040810203f")
glyph("0","1e2121232525293121211e")
glyph("1","040c14040404040404041f")
glyph("2","1e2121010102040810203f")
glyph("3","1e210101020c020121211e")
glyph("4","0206060a0a1212223f0202")
glyph("5","3f2020203e01010101211e")
glyph("6","1e212020203e212121211e")
glyph("7","3f01010202040408081010")
glyph("8","1e212121211e212121211e")
glyph("9","1e212121211f010101211e")

glyph("!","0101010101010101000101")
glyph('"',"050505",-8)
glyph("#","1212123f12123f121212",-1)
glyph("$","083e4948281c0a09493e08")
glyph("%","61 92 94 64 08 10 10 26 29 49 86")
glyph("&","1824242418324945424639")
glyph("'","010101",-8)
glyph("(","010204040404040404040201",1)
glyph(")","040201010101010101010204",1)
glyph("*","082a1c2a08",-5)
glyph("+","0808087f080808",-2)
glyph(",","03030204",2)
glyph("-","1f",-4)
glyph(".","0303")
glyph("/","0101020204040808101020")
glyph(":","03030000000303")
glyph(";","030300000003030204",2)
glyph("<","010204081008040201",-1)
glyph("=","3f0000003f",-3)
glyph(">","100804020102040810",-1)
glyph("?","1e21210102040808000808")
glyph("@","7e81819da5a5a59e80817e")
glyph("[","070404040404040404040407",1)
glyph(string.char(92),"2020101008080404020201")
glyph("]","070101010101010101010107",1)
glyph("^","08142241",-7)
glyph("_","3f",1)
glyph(string.char(96),"040201",-8)
glyph("{","030404040408040404040403",1)
glyph("|","010101010101010101010101",1)
glyph("}","060101010102010101010106",1)
glyph("~","314946",-4)

local BOLD_GLYPHS = {
  -- Punctuation & Symbols (33..47)
  ["!"] = { y = 1, r = {
    "##",
    "##",
    "##",
    "##",
    "##",
    "..",
    "##",
  }},
  ['"'] = { y = 1, r = {
    "##.##",
    "##.##",
    "##.##",
  }},
  ["#"] = { y = 1, r = {
    ".#..#.",
    ".#..#.",
    "######",
    ".#..#.",
    "######",
    ".#..#.",
    ".#..#.",
  }},
  ["$"] = { y = 1, r = {
    "..##..",
    ".#####",
    "##.#..",
    ".####.",
    "..#.##",
    "#####.",
    "..##..",
  }},
  ["%"] = { y = 1, r = {
    "##....##",
    "##...##.",
    "....##..",
    "...##...",
    "..##....",
    ".##...##",
    "##....##",
  }},
  ["&"] = { y = 1, r = {
    ".####..",
    "##..##.",
    ".####..",
    "##.##.#",
    "##..##.",
    "##..##.",
    ".####.#",
  }},
  ["'"] = { y = 1, r = {
    "##",
    "##",
    "#.",
  }},
  ["("] = { y = 1, r = {
    "..##",
    ".##.",
    "##..",
    "##..",
    "##..",
    ".##.",
    "..##",
  }},
  [")"] = { y = 1, r = {
    "##..",
    ".##.",
    "..##",
    "..##",
    "..##",
    ".##.",
    "##..",
  }},
  ["*"] = { y = 2, r = {
    "..##..",
    "#.##.#",
    ".####.",
    "#.##.#",
    "..##..",
  }},
  ["+"] = { y = 2, r = {
    "..##..",
    "..##..",
    "######",
    "..##..",
    "..##..",
  }},
  [","] = { y = 6, r = {
    ".##",
    ".##",
    "##.",
  }},
  ["-"] = { y = 4, r = {
    "#####",
  }},
  ["."] = { y = 6, r = {
    "##",
    "##",
  }},
  ["/"] = { y = 1, r = {
    "...##",
    "...##",
    "..##.",
    ".##..",
    ".##..",
    "##...",
    "##...",
  }},

  -- Strictly Tabular Digits 0..9 (48..57, advance = 7)
  ["0"] = { y = 1, tabular = true, r = {
    ".####.",
    "##..##",
    "##.###",
    "###.##",
    "##..##",
    "##..##",
    ".####.",
  }},
  ["1"] = { y = 1, tabular = true, r = {
    "..##",
    ".###",
    "..##",
    "..##",
    "..##",
    "..##",
    "####",
  }},
  ["2"] = { y = 1, tabular = true, r = {
    ".####.",
    "##..##",
    "....##",
    "..###.",
    ".##...",
    "##....",
    "######",
  }},
  ["3"] = { y = 1, tabular = true, r = {
    ".####.",
    "##..##",
    "....##",
    "..###.",
    "....##",
    "##..##",
    ".####.",
  }},
  ["4"] = { y = 1, tabular = true, r = {
    "....##",
    "...###",
    ".##.##",
    "##..##",
    "######",
    "....##",
    "....##",
  }},
  ["5"] = { y = 1, tabular = true, r = {
    "######",
    "##....",
    "#####.",
    "....##",
    "....##",
    "##..##",
    ".####.",
  }},
  ["6"] = { y = 1, tabular = true, r = {
    ".####.",
    "##....",
    "##....",
    "#####.",
    "##..##",
    "##..##",
    ".####.",
  }},
  ["7"] = { y = 1, tabular = true, r = {
    "######",
    "....##",
    "...##.",
    "..##..",
    ".##...",
    ".##...",
    ".##...",
  }},
  ["8"] = { y = 1, tabular = true, r = {
    ".####.",
    "##..##",
    "##..##",
    ".####.",
    "##..##",
    "##..##",
    ".####.",
  }},
  ["9"] = { y = 1, tabular = true, r = {
    ".####.",
    "##..##",
    "##..##",
    ".#####",
    "....##",
    "...##.",
    ".###..",
  }},

  -- Punctuation (58..64)
  [":"] = { y = 2, r = {
    "##",
    "##",
    "..",
    "..",
    "##",
    "##",
  }},
  [";"] = { y = 2, r = {
    ".##",
    ".##",
    "...",
    "...",
    ".##",
    ".##",
    "##.",
  }},
  ["<"] = { y = 2, r = {
    "...##",
    "..##.",
    "##...",
    "..##.",
    "...##",
  }},
  ["="] = { y = 3, r = {
    "#####",
    ".....",
    "#####",
  }},
  [">"] = { y = 2, r = {
    "##...",
    ".##..",
    "...##",
    ".##..",
    "##...",
  }},
  ["?"] = { y = 1, r = {
    ".####.",
    "##..##",
    "....##",
    "..###.",
    "..##..",
    "......",
    "..##..",
  }},
  ["@"] = { y = 1, r = {
    ".#####.",
    "##...##",
    "##.###.",
    "##.#.##",
    "##.####",
    "##.....",
    ".#####.",
  }},

  -- Uppercase A..Z (65..90)
  ["A"] = { y = 1, r = {
    ".####.",
    "##..##",
    "##..##",
    "######",
    "##..##",
    "##..##",
    "##..##",
  }},
  ["B"] = { y = 1, r = {
    "#####.",
    "##..##",
    "##..##",
    "#####.",
    "##..##",
    "##..##",
    "#####.",
  }},
  ["C"] = { y = 1, r = {
    ".####.",
    "##..##",
    "##....",
    "##....",
    "##....",
    "##..##",
    ".####.",
  }},
  ["D"] = { y = 1, r = {
    "#####.",
    "##..##",
    "##..##",
    "##..##",
    "##..##",
    "##..##",
    "#####.",
  }},
  ["E"] = { y = 1, r = {
    "######",
    "##....",
    "##....",
    "#####.",
    "##....",
    "##....",
    "######",
  }},
  ["F"] = { y = 1, r = {
    "######",
    "##....",
    "##....",
    "#####.",
    "##....",
    "##....",
    "##....",
  }},
  ["G"] = { y = 1, r = {
    ".####.",
    "##..##",
    "##....",
    "##.###",
    "##..##",
    "##..##",
    ".####.",
  }},
  ["H"] = { y = 1, r = {
    "##..##",
    "##..##",
    "##..##",
    "######",
    "##..##",
    "##..##",
    "##..##",
  }},
  ["I"] = { y = 1, r = {
    "####",
    ".##.",
    ".##.",
    ".##.",
    ".##.",
    ".##.",
    "####",
  }},
  ["J"] = { y = 1, r = {
    "..####",
    "...##.",
    "...##.",
    "...##.",
    "##.##.",
    "##.##.",
    ".###..",
  }},
  ["K"] = { y = 1, r = {
    "##..##",
    "##.##.",
    "####..",
    "###...",
    "####..",
    "##.##.",
    "##..##",
  }},
  ["L"] = { y = 1, r = {
    "##....",
    "##....",
    "##....",
    "##....",
    "##....",
    "##....",
    "######",
  }},
  ["M"] = { y = 1, r = {
    "##...##",
    "###.###",
    "##.#.##",
    "##.#.##",
    "##...##",
    "##...##",
    "##...##",
  }},
  ["N"] = { y = 1, r = {
    "##..##",
    "###.##",
    "###.##",
    "##.###",
    "##.###",
    "##..##",
    "##..##",
  }},
  ["O"] = { y = 1, r = {
    ".####.",
    "##..##",
    "##..##",
    "##..##",
    "##..##",
    "##..##",
    ".####.",
  }},
  ["P"] = { y = 1, r = {
    "#####.",
    "##..##",
    "##..##",
    "#####.",
    "##....",
    "##....",
    "##....",
  }},
  ["Q"] = { y = 1, r = {
    ".####.",
    "##..##",
    "##..##",
    "##..##",
    "##.###",
    "##.##.",
    ".###.#",
  }},
  ["R"] = { y = 1, r = {
    "#####.",
    "##..##",
    "##..##",
    "#####.",
    "##.##.",
    "##..##",
    "##..##",
  }},
  ["S"] = { y = 1, r = {
    ".####.",
    "##..##",
    "##....",
    ".####.",
    "....##",
    "##..##",
    ".####.",
  }},
  ["T"] = { y = 1, r = {
    "######",
    "..##..",
    "..##..",
    "..##..",
    "..##..",
    "..##..",
    "..##..",
  }},
  ["U"] = { y = 1, r = {
    "##..##",
    "##..##",
    "##..##",
    "##..##",
    "##..##",
    "##..##",
    ".####.",
  }},
  ["V"] = { y = 1, r = {
    "##..##",
    "##..##",
    "##..##",
    "##..##",
    "##..##",
    ".####.",
    "..##..",
  }},
  ["W"] = { y = 1, r = {
    "##...##",
    "##...##",
    "##...##",
    "##.#.##",
    "##.#.##",
    "###.###",
    "##...##",
  }},
  ["X"] = { y = 1, r = {
    "##..##",
    "##..##",
    ".####.",
    "..##..",
    ".####.",
    "##..##",
    "##..##",
  }},
  ["Y"] = { y = 1, r = {
    "##..##",
    "##..##",
    ".####.",
    "..##..",
    "..##..",
    "..##..",
    "..##..",
  }},
  ["Z"] = { y = 1, r = {
    "######",
    "....##",
    "...##.",
    "..##..",
    ".##...",
    "##....",
    "######",
  }},

  -- Brackets & Symbols (91..96)
  ["["] = { y = 1, r = {
    "####",
    "##..",
    "##..",
    "##..",
    "##..",
    "##..",
    "####",
  }},
  ["\\"] = { y = 1, r = {
    "##...",
    "##...",
    ".##..",
    ".##..",
    "..##.",
    "...##",
    "...##",
  }},
  ["]"] = { y = 1, r = {
    "####",
    "..##",
    "..##",
    "..##",
    "..##",
    "..##",
    "####",
  }},
  ["^"] = { y = 1, r = {
    "..##..",
    ".####.",
    "##..##",
  }},
  ["_"] = { y = 8, r = {
    "######",
  }},
  ["`"] = { y = 1, r = {
    "##.",
    ".##",
  }},

  -- Lowercase a..z (97..122, x-height 5px on rows 3..7, descenders rows 8..9)
  ["a"] = { y = 3, r = {
    ".####.",
    "....##",
    ".#####",
    "##..##",
    ".#####",
  }},
  ["b"] = { y = 1, r = {
    "##....",
    "##....",
    "#####.",
    "##..##",
    "##..##",
    "##..##",
    "#####.",
  }},
  ["c"] = { y = 3, r = {
    ".####.",
    "##..##",
    "##....",
    "##..##",
    ".####.",
  }},
  ["d"] = { y = 1, r = {
    "....##",
    "....##",
    ".#####",
    "##..##",
    "##..##",
    "##..##",
    ".#####",
  }},
  ["e"] = { y = 3, r = {
    ".####.",
    "##..##",
    "######",
    "##....",
    ".#####",
  }},
  ["f"] = { y = 1, r = {
    "..###",
    ".##..",
    "#####",
    ".##..",
    ".##..",
    ".##..",
    ".##..",
  }},
  ["g"] = { y = 3, r = {
    ".#####",
    "##..##",
    "##..##",
    ".#####",
    "....##",
    "##..##",
    ".####.",
  }},
  ["h"] = { y = 1, r = {
    "##....",
    "##....",
    "#####.",
    "##..##",
    "##..##",
    "##..##",
    "##..##",
  }},
  ["i"] = { y = 1, r = {
    ".##.",
    "....",
    "###.",
    ".##.",
    ".##.",
    ".##.",
    "####",
  }},
  ["j"] = { y = 1, r = {
    "..##",
    "....",
    ".###",
    "..##",
    "..##",
    "..##",
    "..##",
    "#.##",
    ".##.",
  }},
  ["k"] = { y = 1, r = {
    "##...",
    "##...",
    "##.##",
    "####.",
    "###..",
    "####.",
    "##.##",
  }},
  ["l"] = { y = 1, r = {
    "###.",
    ".##.",
    ".##.",
    ".##.",
    ".##.",
    ".##.",
    ".###",
  }},
  ["m"] = { y = 3, r = {
    ".##.##.",
    "##.#.##",
    "##.#.##",
    "##.#.##",
    "##.#.##",
  }},
  ["n"] = { y = 3, r = {
    "#####.",
    "##..##",
    "##..##",
    "##..##",
    "##..##",
  }},
  ["o"] = { y = 3, r = {
    ".####.",
    "##..##",
    "##..##",
    "##..##",
    ".####.",
  }},
  ["p"] = { y = 3, r = {
    "#####.",
    "##..##",
    "##..##",
    "#####.",
    "##....",
    "##....",
    "##....",
  }},
  ["q"] = { y = 3, r = {
    ".#####",
    "##..##",
    "##..##",
    ".#####",
    "....##",
    "....##",
    "....##",
  }},
  ["r"] = { y = 3, r = {
    "##.##",
    "###..",
    "##...",
    "##...",
    "##...",
  }},
  ["s"] = { y = 3, r = {
    ".#####",
    "##....",
    ".####.",
    "....##",
    "#####.",
  }},
  ["t"] = { y = 1, r = {
    ".##..",
    ".##..",
    "#####",
    ".##..",
    ".##..",
    ".##..",
    "..###",
  }},
  ["u"] = { y = 3, r = {
    "##..##",
    "##..##",
    "##..##",
    "##..##",
    ".#####",
  }},
  ["v"] = { y = 3, r = {
    "##..##",
    "##..##",
    "##..##",
    ".####.",
    "..##..",
  }},
  ["w"] = { y = 3, r = {
    "##...##",
    "##...##",
    "##.#.##",
    "##.#.##",
    ".##.##.",
  }},
  ["x"] = { y = 3, r = {
    "##..##",
    ".####.",
    "..##..",
    ".####.",
    "##..##",
  }},
  ["y"] = { y = 3, r = {
    "##..##",
    "##..##",
    "##..##",
    ".#####",
    "....##",
    "##..##",
    ".####.",
  }},
  ["z"] = { y = 3, r = {
    "######",
    "...##.",
    "..##..",
    ".##...",
    "######",
  }},

  -- Braces & Tilde (123..126)
  ["{"] = { y = 1, r = {
    "..##",
    ".##.",
    ".##.",
    "##..",
    ".##.",
    ".##.",
    "..##",
  }},
  ["|"] = { y = 1, r = {
    "##",
    "##",
    "##",
    "##",
    "##",
    "##",
    "##",
  }},
  ["}"] = { y = 1, r = {
    "##..",
    ".##.",
    ".##.",
    "..##",
    ".##.",
    ".##.",
    "##..",
  }},
  ["~"] = { y = 4, r = {
    ".##..#",
    "##.##.",
  }},
}

local function buildFontAsset(spec)
  local cols = 16
  local rows = 6
  local cellW = spec.cellW
  local cellH = spec.cellH
  local atlasW = cols * cellW
  local atlasH = rows * cellH
  local baselineRow = spec.cap or 7
  local baselineY = baselineRow + 1

  local spr = L.newSprite(atlasW, atlasH, { spec.layerName })
  local img = L.getLayerImage(spr, spec.layerName, 1)

  local metrics = {}

  for cp = 32, 126 do
    local ch = string.char(cp)
    local idx = cp - 32
    local col = idx % cols
    local row = math.floor(idx / cols)
    local cellX = col * cellW
    local cellY = row * cellH

    if cp == 32 then
      metrics[cp] = {
        char = " ",
        x = cellX,
        y = cellY,
        w = 0,
        h = 0,
        ox = 0,
        oy = 0,
        advance = spec.spaceAdvance,
      }
    else
      local g = spec.glyphs[ch]
      if not g then
        error("Missing glyph in " .. spec.name .. " for ASCII " .. tostring(cp) .. " ('" .. ch .. "')")
      end
      local yStart = g.y or 1
      local pattern = g.r

      -- Measure tight ink bounds inside the pattern
      local minC, maxC = 999, -1
      local minR, maxR = 999, -1
      for rIdx = 1, #pattern do
        local line = pattern[rIdx]
        for cIdx = 1, #line do
          if line:sub(cIdx, cIdx) == "#" then
            if cIdx < minC then minC = cIdx end
            if cIdx > maxC then maxC = cIdx end
            if rIdx < minR then minR = rIdx end
            if rIdx > maxR then maxR = rIdx end
          end
        end
      end
      if maxC < minC or maxR < minR then
        error("Empty glyph pattern in " .. spec.name .. " for ASCII " .. tostring(cp))
      end

      local inkW = maxC - minC + 1
      local inkH = maxR - minR + 1

      -- Stamp pixels with 1px left guard margin inside cell (x in [cellX+1 .. cellX+cellW-2])
      local atlasX = cellX + 1
      local atlasY = cellY + yStart + (minR - 1)
      if atlasX + inkW > cellX + cellW - 1 then
        error("Glyph '" .. ch .. "' overflows cell width in " .. spec.name .. " (w=" .. tostring(inkW) .. ")")
      end
      if atlasY < cellY + 1 or atlasY + inkH > cellY + cellH - 1 then
        error("Glyph '" .. ch .. "' overflows cell vertical guard margin in " .. spec.name .. " (y=" .. tostring(yStart) .. ", h=" .. tostring(inkH) .. ")")
      end

      for rIdx = minR, maxR do
        local line = pattern[rIdx]
        for cIdx = minC, maxC do
          if line:sub(cIdx, cIdx) == "#" then
            local px = atlasX + (cIdx - minC)
            local py = atlasY + (rIdx - minR)
            L.px(img, px, py, INK_COL)
          end
        end
      end

      local ox = 0
      local adv = g.adv or (inkW + (spec.cap and 2 or 1))
      if g.tabular then
        adv = spec.digitAdvance
        local slotInk = spec.digitAdvance - 1
        if inkW < slotInk then
          ox = math.floor((slotInk - inkW) / 2)
        end
      end
      local oy = (yStart + (minR - 1)) - baselineY

      metrics[cp] = {
        char = ch,
        x = atlasX,
        y = atlasY,
        w = inkW,
        h = inkH,
        ox = ox,
        oy = oy,
        advance = adv,
      }
    end
  end

  local asePath  = app.fs.joinPath(aseDir, spec.fileStem .. ".aseprite")
  local pngPath  = app.fs.joinPath(uiDir,  spec.fileStem .. ".png")
  local jsonPath = app.fs.joinPath(uiDir,  spec.fileStem .. ".json")

  L.saveAndExport(spr, asePath, pngPath)
  spr:close()

  -- Emit clean deterministic JSON metrics
  local lines = {}
  table.insert(lines, "{")
  table.insert(lines, '  "name": "' .. spec.name .. '",')
  table.insert(lines, '  "style": "' .. spec.style .. '",')
  table.insert(lines, '  "atlas_png": "' .. spec.fileStem .. '.png",')
  table.insert(lines, '  "atlas_width": ' .. tostring(atlasW) .. ",")
  table.insert(lines, '  "atlas_height": ' .. tostring(atlasH) .. ",")
  table.insert(lines, '  "cols": ' .. tostring(cols) .. ",")
  table.insert(lines, '  "rows": ' .. tostring(rows) .. ",")
  table.insert(lines, '  "cell_width": ' .. tostring(cellW) .. ",")
  table.insert(lines, '  "cell_height": ' .. tostring(cellH) .. ",")
  table.insert(lines, '  "fixed_size": ' .. tostring(spec.fixedSize) .. ",")
  table.insert(lines, '  "ascent": ' .. tostring(baselineY) .. ",")
  table.insert(lines, '  "descent": 3,')
  table.insert(lines, '  "line_height": ' .. (baselineY+3) .. ',')
  table.insert(lines, '  "cap_height": ' .. baselineRow .. ',')
  table.insert(lines, '  "x_height": ' .. (spec.lower or 5) .. ',')
  table.insert(lines, '  "baseline_row": ' .. tostring(baselineRow) .. ",")
  table.insert(lines, '  "space_advance": ' .. tostring(spec.spaceAdvance) .. ",")
  table.insert(lines, '  "digit_advance": ' .. tostring(spec.digitAdvance) .. ",")
  table.insert(lines, '  "palette_hex": "#FCF9EF",')
  table.insert(lines, '  "first_codepoint": 32,')
  table.insert(lines, '  "last_codepoint": 126,')
  table.insert(lines, '  "glyph_count": 95,')
  table.insert(lines, '  "glyphs": {')
  for cp = 32, 126 do
    local m = metrics[cp]
    local comma = (cp < 126) and "," or ""
    table.insert(lines, string.format(
      '    "%d": { "char": "%s", "x": %d, "y": %d, "w": %d, "h": %d, "ox": %d, "oy": %d, "advance": %d }%s',
      cp, jsonEscape(m.char), m.x, m.y, m.w, m.h, m.ox, m.oy, m.advance, comma
    ))
  end
  table.insert(lines, "  }")
  table.insert(lines, "}")

  local f = io.open(jsonPath, "w")
  if not f then
    error("Cannot write JSON metrics: " .. tostring(jsonPath))
  end
  f:write(table.concat(lines, "\n") .. "\n")
  f:close()

  print(string.format("[OK] %s -> %s (%dx%d) + %s (95 glyphs)", spec.fileStem, pngPath, atlasW, atlasH, jsonPath))
end

buildFontAsset({
  name = "paper_town_body",
  style = "regular",
  fileStem = "ui_pixel_font_reg",
  layerName = "font_reg",
  cellW = 10,
  cellH = 16,
  cap = 11, lower = 8,
  fixedSize = 15,
  spaceAdvance = 4,
  digitAdvance = 8,
  glyphs = REG_GLYPHS,
})

buildFontAsset({
  name = "afterbloom_pixel_bold",
  style = "bold",
  fileStem = "ui_pixel_font_bold",
  layerName = "font_bold",
  cellW = 10,
  cellH = 12,
  fixedSize = 10,
  spaceAdvance = 4,
  digitAdvance = 7,
  glyphs = BOLD_GLYPHS,
})
