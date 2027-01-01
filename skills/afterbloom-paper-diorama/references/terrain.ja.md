# 2D 地形アトラス

## 紙の地球

従来版のフォルダーで `python3 -B scripts/terrain.py --out ../atlas --download --earth` を実行すると大西洋から飛び立ちます。Z で表示を切り替えます。地球工房はオフラインでも使えます。家具の制作には `$afterbloom-paper-furniture` を使います。


2026年12月25日時点の 2D 地形モジュールを独立したビューアにつなぎました。384 × 384 の大西洋、96 × 96 の大陸2世代、18・24・28マスの谷を収録。20の開始地点から山稜、谷、峡谷、動く滝、川、緩斜面、砂丘、海岸を見られます。

従来の川辺の作例は固定視点です。地形ビューアは4方向に回転できます。 左右キーで場所を変更。左ドラッグで移動、右クリックで90度回転、Alt と右クリックで逆回転。中央ボタンのドラッグでも回転できます。ホイールで1〜4倍、Home で中央に戻り、L で光、W で冬、スペースで停止。クリックでマスを調べ、水面に波紋を出せます。

## Terrain-Data.zip · Terrain-Art.zip

Python 3.10 以上と Godot 4.8 を使用します。最初のコマンドでデータを取得し、新しいフォルダーで起動します。オフラインならスキルフォルダーと同じ階層に2つの ZIP を置き、代わりに2番目を実行します。閲覧だけなら --with-art を省けます。毎回新しい出力先を指定してください。

```sh
python3 -B scripts/terrain.py --out ../atlas --download --view
python3 -B scripts/terrain.py --out ../atlas-offline --with-art --view
```

- `--data ../Terrain-Data.zip` · 共通地形データ · 6,258
- `--art ../Terrain-Art.zip` · 編集用地形素材 · 1,226 Aseprite + 183 PNG
- `--godot` / `GODOT` · Godot 4.8
- `--lang en|ja|ko|zh-CN` · `--turn 0|1|2|3`
- `--site iguazu|andes|canyon|fjord|alps|alder|willow|iberia|shield|amazon|mississippi|saltwind|plains|jungle|badlands|delta|continent|valley18|valley24|valley28`

## ソースと再生成

投影、地形生成、保護流域、座標選択、天候マップ、水面、風、傾斜道路、4方向の原画を含みます。独立ビューアは地形観察用です。都市ゲーム本体、セーブ、3D 制作物は含みません。地表画像は同梱のシードに対応します。配置変更時は各方向の地形と天候マップを焼き直し、マスクの位置をそろえてください。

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
godot --path godot -- --site=andes --turn=2 --lang=ja
python3 -B tools/check_atlantic_views.py
```
