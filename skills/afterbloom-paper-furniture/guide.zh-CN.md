# 像素家具工坊

先看[家具比例](references/images/scale.png)和[抽屉四面图](references/images/drawer.png)。用同一套模型绘制四个方向，室内每格 20 单位。横向为 s，朝使用者为 f，向上为 h。旋转后得到 u、v，投影坐标为 x = 112 + u − v，y = 104 + (u + v)/2 − h。

在本目录执行 `python3 -B scripts/workbench.py --out ../piece --build`，在副本中修改 `design.lua`，然后在副本目录执行 `aseprite -b --script "$PWD/build.lua"`。回到本目录执行 `python3 -B scripts/check_piece.py ../piece`。需要 Python 3.10 以上、Pillow 和支持 Lua 的 Aseprite。若只看现有原稿，可去掉 `--build` 并加上 `--piece window` 等选项。

茶几高 22，椅面约 24，坐姿工作台面可从 38–42 开始设计。给膝盖留出高至少 29、宽约 36 的空间。深抽屉向侧边偏移。用 `post` 做车制立柱，`boards` 做拼板，`crest` 做弧顶背板，`tray` 做带底板、侧板和拉手的活动抽屉。为用途设计一个标志性轮廓和一个生活细节，背面也要能看出结构。木纹、镶嵌和反光要随物体旋转。

保留原茶几的粗像素比例。茶杯在桌面与特写共用一套 40 帧动画。被子先掀角再卷折，窗扇先解锁再依次打开，电视柜先升起再点亮。换方向或反转时保留当前帧。核对脚点、投影、碰撞和隐藏面。先展示一件的四个方向和动画，获认可后再扩展。[零件与动作参数](references/furniture.md) · [离线查看](gallery.html)

许可范围见 [README 的许可说明](README.md#licenses)。
