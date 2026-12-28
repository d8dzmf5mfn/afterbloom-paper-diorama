[English](README.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · **简体中文**

# Afterbloom 纸上微缩世界

这是一套用 Godot 制作 2:1 等距像素场景的 Codex 技能。先用 Aseprite Lua 和 96 色调色板绘制素材，再让树叶、水面、投影、车辆和居民动起来。

**[下载技能 · 简体中文](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/latest/download/afterbloom-paper-diorama-zh-CN.zip)**　[观看渡船往返](examples/Tidepost/proof/Tidepost.mp4)　[观看车辆与居民动画](preview/study.mp4)

![Tidepost — 北岬渡口](examples/Tidepost/proof/dusk.png)

| [白天](examples/Tidepost/proof/day.png) | [夜晚](examples/Tidepost/proof/night.png) |
| --- | --- |
| ![白天](examples/Tidepost/proof/day.png) | ![夜晚](examples/Tidepost/proof/night.png) |

## 使用方法

解压所选语言的 ZIP，将整个 `afterbloom-paper-diorama` 文件夹放进 `~/.codex/skills/`，再开启新会话。四个版本共用同一个技能 ID，安装其中一个即可。

> 使用 `$afterbloom-paper-diorama` 画一间河边面包店。在俯瞰小镇的倍率下，也要让人看得出烤炉和卸货口在哪里。

无需 Codex 也能运行示例。准备好 Python 3.10 或以上版本和 Godot 4.8，在解压后的技能目录中执行以下命令。按 **M** 显示居民和车辆，按 **L** 切换光照，按 **1–5** 切换时代，按**空格**暂停。

```sh
python3 -B scripts/reproduce.py
python3 -B scripts/reproduce.py --out ../paper-view --test --view
```

如需从源码重新生成 120 张 PNG 和 41 份可编辑原稿，还需支持 Lua 的 Aseprite 和 Pillow。每次指定新的输出目录。验证时使用了 Aseprite 1.3.18.6-dev 和 Pillow 12.1.0。

```sh
python3 -B scripts/reproduce.py --out ../paper-proof --rebuild --lint --test --capture
```

[美术规范](skills/afterbloom-paper-diorama/references/taste.zh-CN.md) · [素材制作](skills/afterbloom-paper-diorama/references/making.zh-CN.md) · [渲染流程](skills/afterbloom-paper-diorama/references/rendering.zh-CN.md) · [动画](skills/afterbloom-paper-diorama/references/motion.zh-CN.md) · [交互与验收](skills/afterbloom-paper-diorama/references/play.zh-CN.md) · [复现步骤](skills/afterbloom-paper-diorama/references/reproduction.zh-CN.md)

## [2D 地形图集](skills/afterbloom-paper-diorama/references/terrain.zh-CN.md)

四个语言包均包含地形引擎。共用的运行数据只需下载一次，也可以在解压后的技能文件夹中执行下方命令。可编辑原稿按需下载。

[共用地形数据 · 413 MB](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/download/v1.1.0/Terrain-Data.zip) · [可编辑地形原稿 · 239 MB](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/download/v1.1.0/Terrain-Art.zip)

```sh
python3 -B scripts/terrain.py --out ../atlas --download --view
```

原河岸示例使用固定视角。独立地形查看器支持四方向旋转。 左右方向键切换地点。左键拖动平移，右键单击旋转 90°，Alt 加右键反向旋转，也可按住中键拖动。滚轮缩放 1–4 倍，Home 回到中心，L 切换光照，W 切换冬季，空格暂停。点击可查看格子坐标或在开放水面激起涟漪。

## [Tidepost — 北岬渡口](examples/Tidepost/README.zh-CN.md)

[下载 Tidepost 和离线对比工具](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/latest/download/Tidepost.zip)。解压后打开 `comparison/index.html`，即可按相同倍率对比两幅场景。

独立智能体使用这套技能绘制了岛屿、灯塔、码头和明轮渡船。房屋、树木、居民步行动画和渲染工具来自技能包。固定视角下，渡船往返一趟需要 16 秒。示例附有 19 份可编辑原稿。在仓库根目录执行以下命令即可运行。

```sh
godot --headless --path examples/Tidepost/godot --import
godot --path examples/Tidepost/godot
```

## 构建四种语言的发行包

只用 Python 标准库就能在 `dist/` 中生成四份技能 ZIP、Tidepost.zip 和对应的 SHA-256 校验值。技能指令、制作指南和显示名称均已本地化。代码、控制台消息和图像由四个版本共用。

```sh
python3 -B tools/package.py
```
