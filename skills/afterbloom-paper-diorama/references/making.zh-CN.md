# 素材制作

先明确一件可在游戏中验证的事。例如，玩家能否看见面包店入口和卸货位置？标出占地、正面、画布、锚点、时代和活动范围。把轮廓与邻居并排比较。若仍像住宅，先改体块或退台，再画标志。

## 建筑

1. 参考[两地住宅](../assets/aseprite/scripts_iso/build_iso_atlantic_cottages.lua)和[第二套房型](../assets/aseprite/scripts_iso/architecture/houses.lua)。2 × 2 地块在局部坐标中占 32 × 32，放在 80 × 80 画布上。中心为 (40,58)，最前端为 (40,74)，北角为 (40,42)。四周至少留一像素。增加高度时向上扩展。
2. [建筑库](../assets/aseprite/scripts_iso/iso_bldg_lib.lua)投影公式为 `x = ox + u - v`、`y = oy + floor((u+v)/2) - z`。高度每增加一单位向上移一像素。[绘制平面](../assets/aseprite/scripts_iso/architecture/planes.lua)按深度同时写入颜色、法线和灯光。
3. 由下向上排出台阶、门、通道、工具、阳台和挑檐。参考[屋顶](../assets/aseprite/scripts_iso/architecture/roof.lua)的错缝和[配件](../assets/aseprite/scripts_iso/architecture/fittings.lua)的凹槽。前栏杆应挡住人物的下半身。
4. 从两套库按名称取色。陶瓦可用 `#8C3A28 → #A34730 → #C85F40 → #DF7B57`。瓦唇下最暗，露出的边缘最亮。砂浆对比度低于门口。
5. `day`、`normal` 和 `emit` 尺寸相同。法线 +X 向右、+Y 向上、+Z 朝镜头。轮廓法线取邻近面。只让可见窗格发光，遮挡玻璃的柱子也要挡住灯光。
6. 保留隐藏底稿。[收尾步骤](../assets/aseprite/scripts_iso/finish_iso_buildings.lua)给主住宅增加花园、侧翼或老虎窗，并处理两种朝向的桥石。每次从隐藏源层开始，避免重复加工。底稿变动后重新生成再收尾。第二套房型自行完成收尾。

## 树和河岸

从[枫树生成器](../assets/aseprite/scripts_iso/build_iso_maples.lua)依次看[枝干](../assets/aseprite/scripts_iso/maples/boughs.lua)、[叶簇](../assets/aseprite/scripts_iso/maples/sprays.lua)、[亮点](../assets/aseprite/scripts_iso/maples/accents.lua)与[分槽绘制](../assets/aseprite/scripts_iso/woodland/paint.lua)。枝梢偏离中心。先画背阴面，再画扇形叶簇、断续亮边和相连的叶尖。点号保留下层，数字选择色阶。

枫树原稿为 448 × 64，七个 64 × 64 槽位。按 1 后枝、0 树干、2–6 叶簇依次绘制，脚点均为 (32,56)。其他树种也有 48 × 64 的槽位。由[叶尖脚本](../assets/aseprite/scripts_iso/iso_leaf_tips.lua)生成五行。第 0 行静止，1、2 向右，3、4 向左。只交换同格内水平相邻的像素。同步处理法线和雪图。冬季先画后枝再画树干。

对每个槽位取五行共同的不透明像素，再合并所有槽位。核心必须四连通，每个可选像素须与核心相邻。此检查能发现不同相位混合时脱落的叶尖。

[地块脚本](../assets/aseprite/scripts_iso/build_iso_diorama_canvas.lua)把像素中心映射回网格。绘制连续表面、石灰岩和土层，桥台附近降低河道弯曲幅度。河床向岸下多伸几像素，共享遮罩，裁切区避开外轮廓。坡度先于路面。可旋转场景需要为每个方向提供相应地形。

## 修改练习

在[工作副本](reproduction.zh-CN.md)根目录运行。操作会覆盖生成文件，先另存手工修改。

```sh
aseprite -b --script aseprite/scripts_iso/architecture/houses.lua
godot --headless --path godot --import
godot --headless --path godot --script res://checks.gd
godot --path godot
```

要改第二时代阿尔加维住宅，找到 `houses.lua` 的 `elseif E==2 then` 和内部 `if east then`，修改瓦檐上方的山花，保持门、阳台和脚点。此脚本重写十套第二房型。检查以 `bldg_return_e2_cottage_algarve` 开头的三张图，启动后按 **2** 对照另一地区。枫树修改只需运行 `build_iso_maples.lua`。完整顺序见[生成脚本](../scripts/reproduce.py)中的 `STAGES`。在技能目录运行 `python3 -B scripts/check_art.py ../paper-copy/godot/assets/iso` 检查修改结果。基准哈希只用于未改动的样例。
