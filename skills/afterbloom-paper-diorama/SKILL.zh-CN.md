---
name: afterbloom-paper-diorama
description: 当用户指定 Afterbloom 早期的 2D 纸上微缩世界、96 色等距像素画、居民与车辆动画、Godot 渲染或随附示例时，使用此技能复现、扩展或评审作品。当前的 3D 方向、Blender 和普通游戏开发不属于此技能。 2D 地形、瀑布与四方向镜头. 纸上地球
---

# Afterbloom 纸上微缩世界

在经典技能目录运行 `python3 -B scripts/terrain.py --out ../atlas --download --earth` 进入实时大西洋半球，按 Z 切换视角。独立地球工坊支持离线运行。制作家具时使用 `$afterbloom-paper-furniture`。

按[2D 地形指南](references/terrain.zh-CN.md)从四个方向查看大西洋地图、山脉、山谷、峡谷、瀑布和流域。

只在指定旧版风格时使用。将制作过程放在副本中，让原始样例始终可供对照。与 3D 方案比较时，只改动用户指定的那一侧。

![黄昏中的示例小镇](references/images/study-dusk.png)

## 先看示例

在技能文件夹中运行以下命令。第一条用 Python 3.10 以上版本校验文件，第二条创建独立副本并用 Godot 运行。每次使用新目录。

```sh
python3 -B scripts/reproduce.py
python3 -B scripts/reproduce.py --out ../paper-view --test --view
```

按 **M** 看车辆和居民。示例采用固定视角，含六间房屋、一座桥和一片树林。运行预制图像无需 Aseprite、原游戏、插件或联网。完整构建见[复现步骤](references/reproduction.zh-CN.md)。

## 制作流程

1. 按[美术规范](references/taste.zh-CN.md)查看最接近的参考图。先明确玩家最该认出的形状，再决定哪些区域留白。小镇视角下应能沿路找到入口，顺着水流看到河水穿过桥洞。
2. 按[素材制作](references/making.zh-CN.md)确定占地、轮廓、锚点、颜色梯度和一个表明用途的细节。保留 Lua、可编辑原稿及全部配套贴图。
3. 按[渲染流程](references/rendering.zh-CN.md)对齐像素和投影。阅读[动画](references/motion.zh-CN.md)与[交互和验收](references/play.zh-CN.md)，检查相位、交通、界面和性能。
4. 对新的造型、时代、生态区、材质、界面或动画系列，先交付**一个代表性样例**。替换现有画面时提供同条件对比，获得认可后再批量展开。已有认可仅限原范围。重复运行随附示例可直接进行。
5. 分别说明复用和新制内容、资源检查、无窗口测试、原生截图、实际运动和性能测量结果。指出未验证的部分。技术检查不能代替审美判断。分享前去掉个人路径、账号、日志和存档。

可尝试“用 `$afterbloom-paper-diorama` 做一间第二时代的河畔面包店，让烤炉和卸货口在小镇视角下也能认出来”。
