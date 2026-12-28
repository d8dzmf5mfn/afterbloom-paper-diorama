# 复现与验证

解压后进入包含 `SKILL.md` 的目录。要在 Codex 中使用，请把整个 `afterbloom-paper-diorama` 文件夹放进 `~/.codex/skills/`，新开会话并选择 `$afterbloom-paper-diorama`。以下操作也可单独运行。

| 目的 | 命令 |
| --- | --- |
| 检查分发文件 | `python3 -B scripts/reproduce.py` |
| 检查像素规范 | `python3 -B scripts/reproduce.py --lint` |
| 建立工作副本 | `python3 -B scripts/reproduce.py --out ../paper-copy` |
| 直接看预制素材 | `python3 -B scripts/reproduce.py --out ../paper-view --test --view` |
| 只生成原稿与贴图 | `python3 -B scripts/reproduce.py --out ../paper-art --rebuild` |
| 只运行无窗口测试 | `python3 -B scripts/reproduce.py --out ../paper-test --test` |

完整复现会生成全部素材、导入 Godot 脚本类、测试场景，再短暂打开原生窗口，输出三张截图。

```sh
python3 -B scripts/reproduce.py --out ../paper-proof --rebuild --lint --test --capture
```

要求 Python 3.10 或以上版本。验证环境为 macOS、Python 3.13.5、Aseprite 1.3.18.6-dev、Pillow 12.1.0 和 Godot 4.8 stable 的 Forward+ 与 Metal。其他平台需实测。Windows 可将 `python3` 换成 `py -3`。检查画稿或比较不同 PNG 编码时需要 Pillow，可在虚拟环境中运行 `python3 -m pip install Pillow==12.1.0`。找不到程序时用 `--godot` 和 `--aseprite` 指定可执行文件，或设置 `GODOT` 和 `ASEPRITE` 环境变量。工具本身另行安装。

## 判断结果

- `SHA256SUMS` 校验所列文件。输出目录须在技能目录之外且尚不存在。重建时不会复制标准 PNG。输出应为 120 张 PNG、41 份可编辑原稿。本次基准的 PNG 字节全部相同。若编码不同，须逐一核对尺寸和 RGBA 像素。原稿仅检查文件名、文件头、帧数和图层结构，元数据可能不同。
- 预期看到 `Bank checks: 3489 passed, 0 failed` 及 `Motion: 281 samples, 0 failures`。检查四方向坐标逆变换、干燥地基、桥位、时代、光照、风姿和节点释放。若出现脚本或着色器错误、跳过检查或汇总缺失，即使进程返回零也视为失败。
- 将新 `godot/` 中的截图与[白天](images/study-day.png)、[黄昏](images/study-dusk.png)和[夜晚](images/study-night.png)对照。基准是时代 I、静止、着色器时间零、1280 × 720、2 倍。脚本检查尺寸以及三张图是否不同。显卡或驱动引起的差异需要肉眼判断。
- 打开 `godot/project.godot`，或执行 `godot --path ../paper-proof/godot`。按 **L** 切换光照，**1–5** 切换时代，**M** 显示[动画](motion.zh-CN.md)，**空格**暂停。第一时代混用两套房型，后四个时代展示两地的第二套房型。

`aseprite/palettes/` 和 `aseprite/scripts_iso/` 保存调色板与生成器。生成后可在 `aseprite/iso/` 编辑原稿。`godot/assets/iso/` 存放贴图，`bank.gd` 和 `checks.gd` 位于 `godot/`。五个着色器和投影代码分别位于 `godot/shaders/iso/` 和 `godot/scripts/iso/`。

校验失败先重新解压。手工运行测试前先导入类。无显示环境省略 `--capture` 和 `--view`。受限环境下若出现系统证书查询或用户目录错误，请在正常桌面会话中换新目录重试，无需更改证书。

这是 14 × 14 的单视角研究场景，结合早期地块、后期地区建筑和新的示例控制器。倒影采用简化投影。完整城建、经济、存档、音频、天气和界面只在指南中讨论。
