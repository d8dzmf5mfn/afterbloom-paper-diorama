[English](README.md) / [日本語](README.ja.md) / [한국어](README.ko.md) / **简体中文**

# Afterbloom Paper Diorama

用 Godot 搭一座等距像素小镇。从画一间小屋、沿草地铺出河岸，到连通街道、点亮夜里的窗户，八个独立技能把每一步都做成了可以动手试的例子。

这个项目花了我很多时间。如果你喜欢，请留下一颗 ⭐，我会很感谢。

**[下载技能合集](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/Afterbloom-Paper-Kit.zip)**　/　[看 19 秒实机演示](examples/PaperTown/proof/PaperTown.mp4)　/　[浏览八个技能合集](docs/kit/README.md)　/　[查找 v1.1.0 经典版](docs/classic/README.md)

![夕阳下的 Paper Town，五座临溪小屋沿路连向广场](examples/PaperTown/proof/dusk.png)

## [纸上地球](skills/afterbloom-paper-earth/guide.zh-CN.md) / [像素家具工坊](skills/afterbloom-paper-furniture/guide.zh-CN.md)

打开[地球立体模型](skills/afterbloom-paper-earth/model/Atlantic.glb)，或在互动半球中查看游戏的大西洋地图。家具工坊包含六件样例、24 份可编辑原稿和一套 Aseprite Lua 制作工具。

| [纸上地球](skills/afterbloom-paper-earth/guide.zh-CN.md) | [像素家具工坊](skills/afterbloom-paper-furniture/guide.zh-CN.md) |
| --- | --- |
| ![纸上地球](skills/afterbloom-paper-earth/proof/Earth.png) | ![像素家具工坊](skills/afterbloom-paper-furniture/references/images/quilt.gif) |

[观看地球到河岸的镜头](preview/Earth.mp4) · [三张书桌的盲测对比](docs/field-test/README.md) · [Atlantic.glb](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/skills/afterbloom-paper-earth/model/Atlantic.glb)

在经典技能目录运行 `python3 -B scripts/terrain.py --out ../atlas --download --earth` 进入实时大西洋半球，按 Z 切换视角。独立地球工坊支持离线运行。制作家具时使用 `$afterbloom-paper-furniture`。

## 先玩一局 Paper Town

在 **Godot 4.7.2** 中用 Forward+ 打开 `examples/PaperTown/godot/project.godot`，按 **F5**。贴图已备齐，可以离线游玩，无需智能体、插件或额外资源包。也可以在仓库或合集根目录运行以下命令。

```sh
godot --headless --path examples/PaperTown/godot --import
godot --path examples/PaperTown/godot
```

选 **Cottage** 建两间新屋，再选 **Road**，用最多十格路把五间屋子接到金色广场。只有共用一条边才算连通。按 **G** 查看屋顶下的道路，**Z** 撤销，**L** 切换光照。[看看前四格路的效果](examples/PaperTown/proof/route.png)，或[查看完整操作说明](examples/PaperTown/README.md)。

| 动工前的白天 | 街道连通后的夜晚 |
| --- | --- |
| ![动工前的白天](examples/PaperTown/proof/start.png) | ![街道连通后的夜晚](examples/PaperTown/proof/night.png) |

## 从四个角度塑造峡湾

经典地形图集已收录峡湾瀑布。在[自然奇观工坊](skills/afterbloom-paper-wonders/README.md)里，可以按参数重绘峡湾，对照两组山脊轮廓，导出高度图和瀑布起落点坐标。装好 Python、Pillow、Lua 5.4 和 Godot 4.7.2 后即可离线操作，无需下载完整图集。单独安装时请解压工坊 ZIP，其中已包含共享源文件。

![从四个角度塑造峡湾](skills/afterbloom-paper-wonders/saddle.png)

## 按需选择技能

**全部下载**可选 [Afterbloom-Paper-Kit.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/Afterbloom-Paper-Kit.zip)，内含八个独立技能文件夹和一份 Paper Town。**只想试玩**可选 [PaperTown.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/PaperTown.zip)。**专注一个主题**可直接阅读下面的指南，或解压对应的独立包。

| 指南 | 可以离线练习的内容 | 独立压缩包 |
| --- | --- | --- |
| [纸上地球](skills/afterbloom-paper-earth/guide.zh-CN.md) | 离线探索地球并导出带贴图的 GLB。 | [afterbloom-paper-earth.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-earth.zip) |
| [像素家具工坊](skills/afterbloom-paper-furniture/guide.zh-CN.md) | 制作一件新家具，检查四方向的可逆动画。 | [afterbloom-paper-furniture.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-furniture.zip) |
| [美术与模型](skills/afterbloom-paper-art/README.md) | 编辑分层小屋，对齐色彩、法线和发光贴图。 | [afterbloom-paper-art.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-art.zip) |
| [地形与渲染](skills/afterbloom-paper-terrain/README.md) | 拆解连续河岸、五张配套贴图和五个着色器。 | [afterbloom-paper-terrain.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-terrain.zip) |
| [自然奇观](skills/afterbloom-paper-wonders/README.md) | 降低一侧山脊，调宽水流，观察倒影的变化。 | [afterbloom-paper-wonders.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-wonders.zip) |
| [界面与交互](skills/afterbloom-paper-ui/README.md) | 检查像素字距、工具栏状态和时钟的反向动画。 | [afterbloom-paper-ui.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-ui.zip) |
| [建造流程](skills/afterbloom-paper-construction/README.md) | 验证占地、排查断路、撤销编辑。 | [afterbloom-paper-construction.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-construction.zip) |
| [音乐制作](skills/afterbloom-paper-music/README.md) | 编写原创循环音乐需求和交叉淡化方案。仅含文字。 | [afterbloom-paper-music.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-music.zip) |

[核对十个压缩包的校验值](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/SHA256SUMS) / [v1.4.0](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/blob/main/CHANGELOG.md)

## 安装到 Codex

从 `skills/` 里选择需要的文件夹，复制到个人目录 `~/.agents/skills/` 或项目的 `.agents/skills/`。单独下载时，解压后第一层就是技能文件夹。请保留名称，确保其下直接包含 `SKILL.md`。如果工具已读取 `~/.codex/skills/`，也可以沿用原目录，避免重复安装。开启新会话后试试这句话。

> 使用 `$afterbloom-paper-art` 为 2 × 2 的地块设计一间面包店。在 2 倍缩放下能看清正门，并标出夜晚亮灯的窗户。

两个新工坊提供四语入门指南，详细技术说明和游戏界面使用英文。

## 点下鼠标后，画面如何更新

工具栏确定当前工具，程序将鼠标位置换算为格子，棋盘检查整块占地并更新连通关系，渲染器随之刷新模型、投影、灯光和倒影。可以对照同一位置的[预览](examples/PaperTown/proof/placement.png)、[放置](examples/PaperTown/proof/placed.png)和[撤销](examples/PaperTown/proof/undo.png)。

[重建美术资源](examples/PaperTown/BUILD.md) / [逐项查看来源](examples/PaperTown/SOURCES.md) / [更新内容](CHANGELOG.md)

## 本地打包与校验

在仓库根目录使用 Python 3.10 或更新版本运行以下命令。打包和校验仅需标准库。

```sh
python3 -B tools/package.py
python3 -B tools/check_packages.py dist --legacy
```

Linux 参考测试重建了 14 个可编辑原稿和 28 张运行时贴图，283 项无窗口检查全部通过。在相同的软件 Vulkan 驱动上，11 张实机截图逐字节一致。尚未测试硬件性能和原生 Aseprite。 [测试步骤与局限](docs/verification.md)

## 已经在用 v1.1.0？

保留已有的 `afterbloom-paper-diorama` 即可。旧版四种语言共用一个 ID，只安装其中一种。原有河岸示例、地形图集和 Tidepost 面向 Godot 4.8。仅地形图集需要单独的 Terrain-Data，Terrain-Art 可选。

[经典版简体中文 ZIP](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/download/v1.4.0/afterbloom-paper-diorama-zh-CN.zip) / [地形图集](skills/afterbloom-paper-diorama/references/terrain.zh-CN.md) / [Tidepost](examples/Tidepost/README.zh-CN.md) / [车辆与行人](preview/study.mp4)

河岸美术、图集技法、小屋模型和着色器沿用经典工作流。Paper Town 新增了独立设计的建造谜题，不含正式游戏模拟、私人地图、原声或新版原型。[列明的代码采用 MIT 许可](docs/verification.md#licenses)，指定美术和媒体采用 [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)。请署名 Banana / Afterbloom Project，并说明所做的修改。
