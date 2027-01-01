# 2D 地形图集

## 纸上地球

在经典技能目录运行 `python3 -B scripts/terrain.py --out ../atlas --download --earth` 进入实时大西洋半球，按 Z 切换视角。独立地球工坊支持离线运行。制作家具时使用 `$afterbloom-paper-furniture`。


使用 2026 年 12 月 25 日的 2D 地形模块和新建的独立查看器。包含 384 × 384 大西洋地图、两版 96 × 96 大陆和 18、24、28 格山谷。可从 20 个地点查看山脊、河谷、峡谷、动态瀑布、流域、缓坡、沙丘和海岸。

原河岸示例使用固定视角。独立地形查看器支持四方向旋转。 左右方向键切换地点。左键拖动平移，右键单击旋转 90°，Alt 加右键反向旋转，也可按住中键拖动。滚轮缩放 1–4 倍，Home 回到中心，L 切换光照，W 切换冬季，空格暂停。点击可查看格子坐标或在开放水面激起涟漪。

## Terrain-Data.zip · Terrain-Art.zip

使用 Python 3.10 或以上版本和 Godot 4.8。第一条命令下载数据并在新目录启动。离线时请把两个 ZIP 放在技能文件夹旁边，改用第二条命令。只运行时可以去掉 --with-art。每次使用新的输出目录。

```sh
python3 -B scripts/terrain.py --out ../atlas --download --view
python3 -B scripts/terrain.py --out ../atlas-offline --with-art --view
```

- `--data ../Terrain-Data.zip` · 共用地形数据 · 6,258
- `--art ../Terrain-Art.zip` · 可编辑地形原稿 · 1,226 Aseprite + 183 PNG
- `--godot` / `GODOT` · Godot 4.8
- `--lang en|ja|ko|zh-CN` · `--turn 0|1|2|3`
- `--site iguazu|andes|canyon|fjord|alps|alder|willow|iberia|shield|amazon|mississippi|saltwind|plains|jungle|badlands|delta|continent|valley18|valley24|valley28`

## 源码与重建

包含投影、地形生成、流域保护、选取、天气图、水面模拟、树木风动、坡道与四方向原画。独立查看器用于查看地形，不含城建游戏本体、存档或 3D 工作。地表贴图与随附种子匹配。修改布局后要重新生成四方向地块与天气贴图，并检查每一层遮罩的配准。

| | |
| --- | --- |
| Godot | [terrain.gd](../terrain/godot/terrain.gd), [sites.gd](../terrain/godot/sites.gd), [woodland.gd](../terrain/godot/woodland.gd) |
| 384 × 384 | [Atlantic](../terrain/godot/scripts/sim/atlantic_world.gd), [relief](../terrain/godot/scripts/sim/atlantic_wonders.gd) |
| 96 × 96 | [BiomeWorldGen](../terrain/godot/scripts/sim/biome_world_gen.gd), [CityGrid](../terrain/godot/scripts/sim/city_grid.gd) |
| 0° / 90° / 180° / 270° | [IsoChunkRenderer](../terrain/godot/scripts/iso/iso_chunk_renderer.gd), [IsoCameraRotation](../terrain/godot/scripts/iso/iso_camera_rotation.gd) |
| 24 fps | [Iguazú](../terrain/godot/scripts/iso/iso_iguazu.gd), [Fjord](../terrain/godot/scripts/iso/iso_fjord_view.gd), [Andes](../terrain/godot/scripts/iso/iso_andes.gd) |
| Aseprite Lua | [Alps](../terrain/aseprite/scripts_iso/build_alpine.lua), [Valley](../terrain/aseprite/scripts_iso/build_iso_valley_slabs.lua), [Continent](../terrain/aseprite/scripts_iso/build_iso_continent_slabs.lua), [Iguazú](../terrain/aseprite/atlantic/iguazu/basin.lua) |
| Python · Pillow · NumPy | [Atlas](../terrain/tools/check_atlantic_views.py), [Snow / Ice](../terrain/tools/bake_iso_snow_ice.py), [Andes](../terrain/tools/bake_andes.py) |

```sh
cd ../atlas-offline
godot --headless --path godot --import
godot --path godot -- --site=andes --turn=2 --lang=zh-CN
python3 -B tools/check_atlantic_views.py
```
