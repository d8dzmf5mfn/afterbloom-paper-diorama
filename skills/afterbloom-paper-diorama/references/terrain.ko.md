# 2D 지형 지도

## 종이 지구

기존 스킬 폴더에서 `python3 -B scripts/terrain.py --out ../atlas --download --earth`로 대서양 지도와 연결합니다. Z로 화면을 바꿉니다. 지구 공방은 오프라인에서도 작동합니다. 가구 제작에는 `$afterbloom-paper-furniture`를 사용하세요.


2026년 12월 25일 기준 2D 지형 모듈에 독립 뷰어를 연결했습니다. 384 × 384 대서양, 96 × 96 대륙 두 버전, 18·24·28칸 골짜기를 포함합니다. 시작 지점 20곳에서 산등성이, 계곡, 협곡, 움직이는 폭포, 강, 언덕, 모래언덕과 해안을 봅니다.

기존 강변 예제는 고정 시점입니다. 별도의 지형 뷰어에서는 네 방향으로 돌려 볼 수 있습니다. 좌우 방향키로 장소를 바꿉니다. 왼쪽 드래그로 이동하고 오른쪽 클릭으로 90도 회전합니다. Alt와 오른쪽 클릭은 역회전이며 가운데 버튼 드래그도 가능합니다. 휠은 1~4배, Home은 중심 복귀, L은 빛, W는 겨울, 스페이스는 정지입니다. 클릭하면 칸을 확인하거나 물결을 만들 수 있습니다.

## Terrain-Data.zip · Terrain-Art.zip

Python 3.10 이상과 Godot 4.8을 사용합니다. 첫 명령은 데이터를 내려받고 새 폴더에서 실행합니다. 오프라인에서는 스킬 폴더와 같은 위치에 두 ZIP을 놓고 대신 두 번째 명령을 실행합니다. 보기만 하려면 --with-art를 뺍니다. 출력 폴더는 매번 새 이름을 지정하세요.

```sh
python3 -B scripts/terrain.py --out ../atlas --download --view
python3 -B scripts/terrain.py --out ../atlas-offline --with-art --view
```

- `--data ../Terrain-Data.zip` · 공통 지형 데이터 · 6,258
- `--art ../Terrain-Art.zip` · 편집용 지형 원본 · 1,226 Aseprite + 183 PNG
- `--godot` / `GODOT` · Godot 4.8
- `--lang en|ja|ko|zh-CN` · `--turn 0|1|2|3`
- `--site iguazu|andes|canyon|fjord|alps|alder|willow|iberia|shield|amazon|mississippi|saltwind|plains|jungle|badlands|delta|continent|valley18|valley24|valley28`

## 소스와 재생성

투영, 지형 생성, 보호 유역, 좌표 선택, 날씨 맵, 물결, 나무의 바람 반응, 경사 도로와 네 방향 원화를 포함합니다. 뷰어는 지형 관찰용입니다. 도시 게임 본체, 저장 파일, 3D 작업물은 제외했습니다. 표면 그림은 제공된 시드에 맞춰져 있습니다. 배치를 바꾸면 네 방향 지형과 날씨 맵을 다시 생성하고 마스크 위치를 맞추세요.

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
godot --path godot -- --site=andes --turn=2 --lang=ko
python3 -B tools/check_atlantic_views.py
```
