[English](README.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · **简体中文**

# Tidepost — 北岬渡口

![黄昏](proof/dusk.png)

[观看 16 秒动画](proof/Tidepost.mp4) · [白天](proof/day.png) · [夜晚](proof/night.png)

灯塔下方的绿门是守塔人出发的地方。他沿折线路径走到东码头，等明轮停转后返回。渡船单程 6 秒，每端停靠 2 秒。

## 运行

在本目录使用 Godot 4.8、Forward+、1280 × 720。贴图已包含在内。

```sh
godot --headless --path godot --import
godot --path godot
```

空格暂停风、水、光和交通，L 切换黄昏、夜晚和白天，R 回到起点。

## 复现与编辑

```sh
godot --headless --path godot --script res://checks.gd
godot --path godot -- --proof
godot --path godot -- --sequence
ffmpeg -framerate 24 -i proof/frame_%03d.png -an -map_metadata -1 -c:v libx264 -crf 12 -pix_fmt yuv420p -movflags +faststart proof/replay.mp4
```

预期 385 个采样时刻共 4,389 项检查通过。七张截图中白天、黄昏、夜晚取第 3.15 秒，西岸、接近、东岸、回程分别为 0、4.75、6.5、10.25 秒。序列共有 384 帧，可追加 `--from=154` 从指定帧恢复。录制帧率不代表实机性能。

`aseprite/iso/` 包含 19 份原稿。将 Aseprite 加入 PATH 或设置 `ASEPRITE`。用副本运行 `python3 -B rebuild.py` 和 `python3 -B check_art.py`。生成器会覆盖原稿和 PNG。验证环境使用 Aseprite 1.3.18.6-dev 和 Pillow 12.1.0。61 张运行贴图中，60 张通过技能画稿检查，水深数值图单独验证。

| 物体 | 生成器 | 登记信息 |
| --- | --- | --- |
| 灯塔 | `build_light.lua` | 80 × 140，锚点 (40,120) |
| 渡船 | `build_packet.lua` | 八帧 80 × 56，锚点 (40,43)，按距离转动明轮 |
| 码头 | `build_pier.lua` | 96 × 84，局部锚点 (18,30)，前栏杆独立 |
| 海湾 | `build_spit.lua` | 15 × 15 网格，512 × 320 画布，中心 (256,144) |

地形、灯塔、船、码头、路线和信号是新制的。调色板、绘图库、三间住宅、十种树、居民步态和五个着色器来自技能包。码头按水线分段倒映，灯塔有两次明暗脉冲。其余倒影采用压缩投影。固定视角，无音频、寻路或经济模拟。
