# 纸上地球

直接打开 [Atlantic.glb](model/Atlantic.glb) 查看静态模型。贴图已嵌入。正面是游戏里的大西洋，测绘范围外为海洋。模型不含云层或地形位移。

用 Python 3.10 以上和 Godot 4.8 运行 `python3 -B scripts/earth.py --out ../orbit --test --view --lang zh-CN`。单击陆地接近目标，拖动倾斜，Z 反向，Esc 返回，Home 复位，空格暂停天气。离线版使用固定地图和动态大气。

在经典技能目录执行 `python3 -B scripts/terrain.py --out ../atlas --site alder --download --earth` 可从实时地图进入半球。只对 384 × 384 大西洋地图开放。添加标记时用同一组正反投影，排除海洋、天空和背面。坐标 (114,225) 与 (307,115) 可用于验证。[完整说明](README.md)

加上 `--view --pin 114,225` 显示可点击的标记。按 W 切换水面高光，用 `--film` 录制并核对水面在动、岸线不动。

许可范围见 [README 的许可说明](README.md#licenses)。
