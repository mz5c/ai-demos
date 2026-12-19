# 朱利亚集合 · Julia Set（Godot 版）

网页版 [`html/julia.html`](../../html/julia.html) 的 Godot 4 复刻：使用 fragment shader 在 GPU 上实时渲染朱利亚集合，支持拖动调参数 `c`、平移视图、以光标为中心缩放、滑条、预设与随机参数。

## 玩法与功能

- **复平面迭代**：像素坐标作为初始 `z₀`，反复迭代 `z → z² + c`；集合内部为深黑，外部按平滑逃逸时间着色（2048 级 HSL 调色板，色彩公式与网页版一致）
- **拖动模式切换**（面板顶部两个按钮）：
  - 「拖动调 c」：拖动画面，把指针位置映射到 `c ∈ [-2, 2] × [-2, 2]`，实时调整参数 `c`
  - 「拖动移动视图」：拖动画面平移视图，画面跟随鼠标移动，不改变 `c`
- **参数调节**：
  - 「实部 Re(c)」「虚部 Im(c)」滑条（范围 -2 ~ 2，步进 0.001）
  - 预设下拉：经典树枝、螺旋、闪电、羽毛、兔子、漩涡、雪花；数值与预设一致时自动同步，手动修改后显示「自定义」
  - 「随机」按钮：在 `Re ∈ [-1.6, 1.6]`、`Im ∈ [-1.2, 1.2]` 内随机生成 `c`
  - 快捷键 `R`：恢复默认 `c = (-0.8, 0.156)`
- **视图控制**：
  - 鼠标滚轮：以光标所指的复平面位置为锚点缩放（缩放倍数范围 0.4× ~ 300×）
  - 面板按钮：放大（×1.5）、缩小（÷1.5）、重置视图
  - 快捷键 `空格`：重置视图（缩放 1×、视图中心 (0, 0)）
- **布局**：左侧为固定侧栏（配置项在上，实时参数固定在下），右侧为分形画布，控制栏不再遮挡分形
- **键盘可访问性**：按钮、预设下拉与滑条均可通过 Tab 聚焦（带强调色焦点框），画布点击后获取焦点
- **状态显示**：左侧栏底部实时显示缩放倍数、迭代次数、当前 `c` 与视图中心
- **迭代次数**：`floor(80 + log10(zoom + 1) * 160)`，上限 600（1× 时为 128）

## 环境要求

- **Godot 4.x**（使用 Godot 4.8 stable 开发与验证；渲染器为 GL Compatibility）
- 无第三方插件、无外部资源依赖；中文字体使用系统字体回退（macOS 为 PingFang SC，另配置 Windows / Linux 常见中文字体名），数值使用 Menlo / SF Mono / Consolas 等宽字体回退
- 支持 macOS / Windows / Linux 桌面端
- 窗口按 2x HiDPI 物理像素配置：基准视口 1000×640，窗口 2000×1280 物理像素（`canvas_items` + `expand`），在 macOS Retina 屏上实际显示为 1000×640 点；在 1x 屏上会以 2000×1280 显示而过大，跨平台分发前需把 `project.godot` 中的 `window_width_override` / `window_height_override` 减半或改为按屏幕缩放动态设置

## 运行方式

### 方式一：Godot 编辑器

1. 打开 Godot，选择「导入」（Import），选中 `godot/julia/project.godot`
2. 按 `F5` 运行主场景

### 方式二：命令行

```bash
# 通用（godot 在 PATH 中，或替换为 Godot 可执行文件完整路径）
godot --path godot/julia

# macOS 示例（Godot.app 安装在 /Applications）
/Applications/Godot.app/Contents/MacOS/Godot --path godot/julia
```

## 测试

无头模式运行核心逻辑自检（`c` 坐标映射、缩放锚点、平移公式、迭代次数、预设查找、边界钳制）：

```bash
godot --headless --path godot/julia --script res://test_logic.gd
# 预期输出：all ok
```

无头模式运行 GUI 回归测试（通过 `root.push_input(event, true)` 注入真实 GUI 输入事件，覆盖侧栏布局、画布局部坐标换算、点击/拖动调 `c`、平移、滚轮锚点、窗口失焦与丢失松开事件、拖动后侧栏按钮可点击、滑条、预设与快捷键）：

```bash
godot --headless --path godot/julia --script res://test_ui.gd
# 预期输出：ui all ok
```

## 文件结构

```text
godot/julia/
├── project.godot      # 项目配置（基准视口 1000×640，窗口按 2x 物理像素 2000×1280 打开，canvas_items + expand）
├── main.tscn          # 主场景：单个 Control 根节点，挂载 main.gd
├── main.gd            # 全部界面构建、输入交互、状态同步与纯逻辑静态函数
├── julia.gdshader     # 全屏 fragment shader：Julia 迭代 + 平滑着色
├── test_logic.gd      # 无头逻辑测试脚本
├── test_ui.gd         # 无头 GUI 输入回归测试脚本
└── README.md
```

## 技术说明

- **Shader 渲染**：`ColorRect` 铺满窗口并挂载 `ShaderMaterial`（`julia.gdshader`）；uniform 包括 `u_c`、`u_center`、`u_zoom`、`u_aspect`、`u_base_span`、`u_max_iter`。坐标映射为
  `z = (UV - 0.5) * (base_span * aspect, base_span) / zoom + center`
- **布局**：根节点使用 `HBoxContainer`，左侧 320 像素宽的深色 `PanelContainer` 侧栏纵向排列配置项与底部实时参数，右侧 `ColorRect` 画布以 `SIZE_EXPAND_FILL` 占满剩余空间
- **输入**：画布 `ColorRect` 的 `gui_input` 事件位置本身就是画布局部坐标，直接用于 `c` 映射和缩放锚点；拖动过程中的 `InputEventMouseMotion` / 松开在 `_input` 中全局跟踪，并用画布全局变换逆矩阵把视口坐标换算为画布局部坐标，因此拖到侧栏上方也不会中断。松开事件不标记为已处理，确保 GUI 能清除 `mouse_focus`（否则拖动后侧栏按钮会失灵）；收到无左键掩码的移动事件或窗口失焦通知时自动结束拖动，避免在窗口外松开后卡住
- **精度限制**：Godot shader 使用 32 位浮点，深度放大到很高倍数后会出现精度伪影；网页版 JS 使用 64 位浮点。当前最大缩放 300× 在普通使用范围内表现正常；如需更深缩放，需改用 CPU 高精度渲染或双精度拆分 shader
- **适配**：窗口尺寸变化时更新 `u_aspect`，保持复平面比例不被拉伸；界面使用 Godot Control 锚点与容器布局
- 当前未包含导出模板与导出预设；如需打包，需安装与引擎版本匹配的 Godot 4.8 导出模板，并在编辑器中添加 macOS / Windows / Linux 导出预设后执行命令行 `--export-release`
