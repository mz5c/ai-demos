# ai-demos

个人练手项目与交互式 Demo 集合。仓库以**无需构建、打开即玩**的网页小游戏和可视化为主，另外包含一个 Godot 4 项目、Java JVM 诊断示例、Python 坦克大战以及一个 FastAPI SSE 流式阅读器。

- 网页 Demo 绝大多数是单文件、自包含的 HTML（CSS + 原生 JS 内嵌），不依赖 npm、不需要打包
- 3D 场景（Three.js）、物理引擎（Matter.js）以及部分字体通过 CDN 加载，运行时需要联网
- 音效由 Web Audio API 实时合成，无外部音频资源
- 游戏最高分、最佳成绩、设置等通过浏览器 `localStorage` 或 Godot `ConfigFile` 持久化

---

## 快速开始

### 1. 浏览网页 Demo

最简单的方式是直接用浏览器打开对应文件，例如：

```bash
open html/guess-number.html
```

也可以启动本地静态服务器，统一从 `http://localhost:8080/` 访问 `html/` 目录：

```bash
python3 -m http.server 8080 -d html/
# 或使用仓库 .claude/launch.json 中预置的 html-demos 配置
```

根目录的 `watermelon.html`（合成大西瓜）可直接双击打开，或先起服务再访问：

```bash
python3 -m http.server 8080
# http://localhost:8080/watermelon.html
```

如果 8080 端口被占用，可用仓库自带脚本检查并选择是否结束占用进程：

```bash
./check-port.sh 8080
```

> 直接双击打开（`file://` 协议）时，个别依赖网络 CDN、Canvas 或需要读取本地资源的页面行为可能受浏览器限制；遇到问题请改用本地 HTTP 服务。

### 2. 运行 Godot 项目

需要 Godot 4.x（项目使用 Godot 4.8 stable 开发与验证），现有两个项目：猜数字 1A1B 与朱利亚集合。

```bash
# 命令行运行（godot 在 PATH 中）
godot --path godot/guess-number
godot --path godot/julia

# macOS 示例
open -a Godot --args --path "$(pwd)/godot/guess-number"
/Applications/Godot.app/Contents/MacOS/Godot --path godot/julia
```

无头测试：

```bash
godot --headless --path godot/guess-number --script res://test_logic.gd
godot --headless --path godot/julia --script res://test_logic.gd
godot --headless --path godot/julia --script res://test_ui.gd
# 预期输出依次为：all ok / all ok / ui all ok
```

更多说明见 [`godot/guess-number/README.md`](godot/guess-number/README.md) 与 [`godot/julia/README.md`](godot/julia/README.md)。

### 3. 运行 Java 诊断示例

```bash
cd java
javac JvmTest.java
java JvmTest
```

### 4. 运行 Python 坦克大战

需要 Python 3 和 `pygame`：

```bash
python3 -m pip install pygame
python3 py/tank_game/main.py
```

### 5. 运行 SSE 流式阅读器

需要 `fastapi` 和 `uvicorn`：

```bash
python3 -m pip install fastapi uvicorn
python3 test-sse/server.py
# 默认监听 0.0.0.0:8080，可用环境变量指定端口
PORT=9000 python3 test-sse/server.py
```

---

## 目录结构

```text
ai-demos/
├── README.md                        # 本文件
├── CLAUDE.md                        # 协作约定与项目速览
├── check-port.sh                    # 检查/结束指定端口占用进程的脚本
├── watermelon.html                  # 合成大西瓜（Matter.js 物理合成游戏）
├── html/                            # 网页 Demo 集合
│   ├── guess-number.html            # 猜数字 1A1B（网页版）
│   ├── hanoi.html                   # 汉诺塔
│   ├── 2048.html                    # 2048 经典版
│   ├── 2048-glass/
│   │   └── index.html               # 2048 Glass 玻璃拟态增强版
│   ├── 3d-chinese-chess.html        # 3D 中国象棋（Three.js）
│   ├── gomoku.html                  # 五子棋（双人）
│   ├── minesweeper.html             # 扫雷
│   ├── mario-like.html              # 超级冒险（横版平台跳跃）
│   ├── snake_game/                  # 贪吃蛇大冒险（多文件模块化）
│   │   ├── index.html
│   │   ├── css/style.css
│   │   └── js/
│   │       ├── utils.js             # 音效、本地存储、工具函数
│   │       ├── snake.js             # 蛇实体
│   │       ├── food.js              # 食物与传送门
│   │       ├── enemy.js             # 敌人与碰撞
│   │       ├── level.js             # 10 关配置
│   │       ├── scoreboard.js        # 排行榜
│   │       └── game.js              # 主控制器
│   ├── snake-doodle/
│   │   ├── snake-doodle.html        # 涂鸦风贪吃蛇（经典版）
│   │   ├── snake-doodle-v2.html     # 涂鸦风贪吃蛇 v2（四模式全功能版）
│   │   └── SNAKE_GAMEPLAY.md        # 贪吃蛇玩法说明
│   ├── kids-addition.html           # 儿童算术小达人（加减法 + 水果图示）
│   ├── kids-animal-grid.html        # 动物找家（九宫格儿童益智）
│   ├── merge-sort-viz.html          # 归并排序可视化
│   ├── quick-sort-viz.html          # 快速排序可视化
│   ├── scientific-calculator.html   # 科学计算器
│   ├── mandelbrot.html              # 曼德博分形交互演示
│   ├── julia.html                   # 朱利亚集合交互演示（拖动调参数 c）
│   ├── solar-system.html            # 深空星图（3D 太阳系，Three.js）
│   ├── cool-clock.html              # 酷炫动态时钟
│   ├── colorful-black.html          # 五彩斑斓的黑（创意视觉）
│   ├── test-agnes-image-2.0-flash/  # Agnes 文生图 Web 测试页
│   │   ├── index.html
│   │   └── README.md                # 接口文档与页面说明
│   └── test-agnes-video-v2.0/       # Agnes 文生视频 Web 测试页
│       ├── index.html
│       └── README.md                # 接口文档与页面说明
├── godot/
│   ├── guess-number/                # Godot 4 版猜数字 1A1B
│   │   ├── project.godot
│   │   ├── main.tscn
│   │   ├── main.gd
│   │   ├── test_logic.gd
│   │   └── README.md
│   └── julia/                       # Godot 4 版朱利亚集合（Shader 实时渲染）
│       ├── project.godot
│       ├── main.tscn
│       ├── main.gd
│       ├── julia.gdshader
│       ├── test_logic.gd
│       ├── test_ui.gd
│       └── README.md
├── java/
│   └── JvmTest.java                 # JVM 诊断工具测试程序
├── py/
│   └── tank_game/                   # pygame 坦克大战
│       ├── main.py
│       ├── config.py
│       ├── entities.py
│       ├── managers.py
│       └── game_states.py
└── test-sse/                        # FastAPI SSE 流式阅读器
    ├── server.py
    ├── static/index.html
    └── 全国II卷高考作文.md
```

---

## 网页 Demo 详解

### 一、游戏

#### 1. 猜数字 · 1A1B — `html/guess-number.html`

- **规则**：谜底是 4 位互不重复的数字（可以包含 0，如 `0271`）；每次猜 4 个互不重复的数字，返回 `xAyB`
  - **A**：数字和位置都正确的个数
  - **B**：数字正确但位置不对的个数
  - 例：谜底 `0271`，猜 `1234` → `1A1B`
- **限制**：每局 10 次机会；输入必须为 4 位数字且不能重复，校验失败不扣次数；猜中或次数用完揭晓谜底
- **功能**：实时计时；记录最佳步数和最佳用时；历史记录按最新在上展示；自动猜一次（基于历史反馈过滤全部 5040 种合法数字，从剩余候选中随机选择）；重新开始保留最佳成绩
- **风格**：暗色渐变 UI

#### 2. 2048 经典版 — `html/2048.html`

- 4×4 棋盘，键盘方向键或 WASD 移动，也支持鼠标拖动与触屏滑动
- 相同数字合并，新方块随机出现；到达 2048 显示胜利提示，可选择继续玩
- 实时得分与最高分（`localStorage` 键 `best2048`），游戏结束/无路可走时弹出遮罩
- 方块出现、合并、得分变化带 CSS 动画，适配移动端

#### 3. 2048 Glass 增强版 — `html/2048-glass/index.html`

- 玻璃拟态视觉风格，与经典版玩法一致
- 支持方向键 / WASD / 触屏滑动
- **撤销**：最多保留最近 5 步历史（`↩ 撤销`）
- **合成连击**：连续合并累积 combo，提示徽章显示连击数，连击 ≥ 3 时有特殊音效与加分系数
- **粒子特效**：Canvas 粒子层渲染合并/爆发效果
- **音效**：Web Audio 合成音效，可静音（`localStorage` 键 `mute2048glass`）
- 最高分持久化（`localStorage` 键 `best2048glass`）

#### 4. 五子棋 — `html/gomoku.html`

- 15×15 棋盘，双人本地轮流落子（无 AI），黑方先手
- 悬停显示当前落子预览，最近一步高亮
- 自动检测横、竖、两条对角线方向的五连获胜，以及棋盘下满平局
- 支持「悔棋」（可连续回退）和「重新开始」

#### 5. 扫雷 — `html/minesweeper.html`

- 三种标准难度 + 自定义难度：
  - 初级 9×9 / 10 雷
  - 中级 16×16 / 40 雷
  - 高级 16×30 / 99 雷
  - 自定义行列数与雷数
- 首次点击安全：第一次左键翻开时生成地雷，避开点击格及其周围 8 格
- 支持空白区域自动扩散翻开、右键循环标记（未标记 → 🚩 旗子 → ❓ 问号 → 未标记）
- 支持**和弦（Chord）**操作：在已翻开的数字格上左键 + 右键同时点击（或触屏长按）快速翻开周围，旗子数量与数字相等时生效
- 计时器、剩余雷数统计、笑脸重开按钮
- 按难度记录最佳成绩（时间）并持久化到 `localStorage`（键 `minesweeper_best_scores`）
- 踩雷或胜利时显示全部地雷并标记错误旗子

#### 6. 汉诺塔 — `html/hanoi.html`

- 支持 3–8 个圆盘，目标是把 A 柱整座塔移动到 C 柱
- **操作**：点击柱子选中顶盘（抬起高亮），再点另一根柱子放下；点同一根柱子取消；大盘放小盘会提示「不能把大盘放在小盘上」
- **数据**：步数、理论最少步数 `2ⁿ−1`、用时（第一步开始时计时，完成停表）；以最优步数完成会显示「完美！」
- **功能**：撤销、重新开始、自动演示（按递归最优解播放，步速随盘数自适应，演示中可停止）
- 圆盘用绝对定位 + CSS transition 平滑移动，盘色从金到青渐变，窗口缩放自动重排

#### 7. 贪吃蛇大冒险 — `html/snake_game/`

- **结构**：多文件模块化；`utils.js → snake.js → food.js → enemy.js → level.js → scoreboard.js → game.js` 按依赖顺序加载，类挂载到 `window` 上
- **流程**：输入昵称开始游戏，固定从第 1 关顺序挑战到第 10 关
- **操作**：方向键 / WASD 移动，空格暂停/继续
- **食物**：
  - 红色普通食物：+10 分，蛇身增长
  - 青色缩短食物：+20 分，蛇身缩短 2 格
  - 绿色时间食物：+20 分，额外 +10 秒
  - 金色金币食物：+30 分
- **生存机制**：初始 2 条生命，死亡扣 1 条并在当前关卡重新开始；每累计 1000 分额外 +1 条生命；生命为 0 时游戏结束
- **关卡与传送门**：每关有最低分数要求（第 1 关 40 分起，每关 +10，第 10 关 130 分），达到后出现紫色传送门（第 10 关无传送门），穿过即可过关
- **敌人**：随机巡逻的敌人，碰撞会死亡
- **其他**：HUD 显示分数/关卡/时间/生命/最高分，倒计时条，Web Audio 音效可开关，本地排行榜 Top 10（昵称、分数、最佳关卡、日期），响应式画布

#### 8. 贪吃蛇 Doodle 系列 — `html/snake-doodle/`

- **v1 — `snake-doodle.html`**：20×20 棋盘，笔记本涂鸦风格（牛皮纸背景、淡蓝方格、手绘蛇身与食物），方向键/WASD 或触屏方向键控制，空格暂停，支持 Enter 开始与 R 重开，最高分存入 `localStorage`
- **v2 — `snake-doodle-v2.html`**：在涂鸦风格上扩展的全功能版
  - **四种模式**：Classic 经典、Time Rush 限时竞速（30 秒倒计时，吃食物续时）、Maze 迷宫（4 种迷宫布局）、NoWall 穿墙
  - **五种食物**：苹果 +10 分；蓝莓 +15 分并短暂加速；青柠 +5 分并缩短 3 节；葡萄 +20 分并获得一次边界穿墙；菠萝 +5 分并让接下来 3 次得分翻倍
  - **障碍进化**：按分数阈值逐步出现静态障碍与移动纸飞机
  - **图鉴与设置**：图鉴面板说明食物与障碍；设置面板可调整五种食物出现权重并保存到 `localStorage`
  - 玩法细节见 [`html/snake-doodle/SNAKE_GAMEPLAY.md`](html/snake-doodle/SNAKE_GAMEPLAY.md)

#### 9. 超级冒险 · Super Adventure — `html/mario-like.html`

- Canvas 2D 横版平台跳跃游戏，像素风 HUD 与场景，单文件实现
- **操作**：
  - 键盘：`←/→` 或 `A/D` 移动，`↑/W/空格` 跳跃，`Enter` 开始/重试
  - 触屏设备：屏幕底部提供左右移动与 A 跳跃虚拟按钮
- **玩法**：吃金币、顶问号砖块（金币 / 蘑菇道具）、踩踏敌人、变大/无敌状态、旗杆与城堡终点；单关卡内包含平台、砖块、管道、敌人与粒子效果
- **音效**：Web Audio 实时合成跳跃、金币、踩怪、道具、死亡、过关等音效
- 字体通过 Google Fonts 加载 Press Start 2P（断网时回退等宽字体）

#### 10. 3D 中国象棋 — `html/3d-chinese-chess.html`

- 基于 Three.js（CDN `three@0.163.0`）的 3D 棋盘与棋子，使用 OrbitControls 旋转/缩放视角，CSS2DRenderer 显示棋子文字
- **双人本地对战**（无 AI），红方先手
- 实现了中国象棋走法规则：车/马/炮/相/仕/帅/兵/将的移动限制、过河、九宫、蹩马腿、塞象眼等；包含将军检测、将杀判定、吃子展示
- 点击选中棋子，绿色标记显示可走位置、红色标记显示可吃位置；点击目标格完成走子
- 「重新开始」「旋转视角」按钮；快捷键 `R` 重开、`V` 旋转视角

#### 11. 合成大西瓜 — `watermelon.html`

- 位于仓库根目录的单文件 HTML5 物理合成游戏，使用 Matter.js（CDN）实现刚体物理
- 11 级水果从葡萄 🍇 到大西瓜 🍉，两个相同水果碰撞合成更高一级并计分；水果中心越过顶部警戒线游戏结束
- 鼠标移动/点击或触屏选择落点并投放，带投放冷却
- 显示当前得分、下一个水果预告、重新开始按钮与结算界面

---

### 二、儿童益智游戏

#### 1. 算术小达人 — `html/kids-addition.html`

- **定位**：面向幼儿园到小学低年级的加减法练习，用水果图示帮助建立数量概念
- **难度**：10 以内 / 20 以内 / 100 以内三档
- **运算模式**：加法 / 减法 / 加减混合
  - 加法：`a + b = ?`，`a、b ≥ 1` 且和不超过难度上限
  - 减法：`a - b = ?`，`a ∈ [2, 上限]`，`b ∈ [1, a]`，结果非负（可以为 0）
  - 混合：每题随机选择加法或减法
- **水果图示**：题目中两个数字下方分别用对应数量的**同一种随机水果**表示（12 种水果随机选题），水果尺寸按数量自动分档换行
- **答题**：4 个不重复的非负选项，其中 1 个正确答案和 3 个接近结果的干扰项；答对变绿/鼓励语/上行音效，答错抖动/标出正确答案/提示语，停留后自动进入下一题
- **计分**：答对 +10 分，连对额外加分（最多 +10），显示得分、当前连对与答对题数
- **其他**：右上角音效开关、重新开始、切换难度或模式即重置
- 文件名为 `kids-addition.html`（历史命名，现标题为「🍎 算术小达人」）

#### 2. 动物找家 — `html/kids-animal-grid.html`

- **题目**：3×3 空白九宫格 + 下方「小动物们」托盘
  - 3 种动物（🐰 小兔子、🐷 小猪、🦊 小狐狸）× 3 种衣服颜色（红、黄、绿）= 9 个各不相同的小动物
  - 9 只小动物随机打乱放在托盘里，不按种类分组
- **线索图**：右侧共 6 张小九宫格线索卡
  - 前 3 张「颜色分布」：分别标出红色、黄色、绿色各占哪 3 格
  - 后 3 张「动物分布」：分别标出兔子、小猪、狐狸各占哪 3 格
  - 位置随机散落，不会出现某种颜色或动物整行、整列、整条对角线的“同种类排成一层”形状；同时保证每个颜色区域与每个动物区域恰好交 1 格，每个格子只有唯一答案
- **操作**：
  - 点托盘里的小动物选中，再点空格子放入；点已占用格子会替换，被替换的动物退回托盘
  - 点格子里已放入的小动物选中，再点另一个格子可移动或交换；再点自己取消选中
  - 没有选中动物时点空格子只会提示先选动物
- **反馈**：放对位置的格子显示绿框 + ✓ 并播放轻快音效；放错不锁定，可随时交换调整；全部 9 格正确后显示祝贺语与胜利音效并锁定操作
- **其他**：步数统计、换一题（重新生成 6 张随机线索图并打乱托盘）、Web Audio 音效开关、移动端上下布局

---

### 三、可视化与工具

#### 1. 排序可视化 — `html/merge-sort-viz.html` / `html/quick-sort-viz.html`

- Canvas 柱状图动画，分别演示**归并排序**与**快速排序**
- 控件：生成新数组、排序/暂停、重置、数组规模滑条（8–60）、速度滑条（1–10）
- 统计：比较次数、移动/交换次数、当前数组长度；下方步骤文字实时解释当前操作（比较、交换、基准值归位、合并等）
- 颜色图例区分默认/左半/右半/比较中/正在合并/基准/已排序等状态
- 归并排序展示左右分区合并过程；快速排序展示基准值 pivot、左右指针与交换过程
- 适配 HiDPI（按 devicePixelRatio 缩放 Canvas）

#### 2. 科学计算器 — `html/scientific-calculator.html`

- 支持四则运算、括号、小数、正负号、退格、清空等基础输入，上方同步显示表达式与结果
- 科学函数：`sin`、`cos`、`tan`、`log`（以 10 为底）、`ln`、`√`、`x²`、`x³`、`10ˣ`、`n!`、`1/x`、`|x|`、π、e
- 角度/弧度模式切换（DEG / RAD，按钮或快捷键 `M` / `F1`）
- 支持键盘输入：数字、运算符、括号、`=`、Backspace、Esc 等；函数快捷键 `s/c/t/l/n`
- 玻璃质感深色 UI、按钮涟漪与跟随光标的径向高光、结果过大/过小自动转科学计数法

#### 3. 曼德博分形交互演示 — `html/mandelbrot.html`

- Canvas 实时渲染 Mandelbrot 集合，迭代次数随缩放深度动态增加
- **交互**：左键点击以点击处为中心放大；右键点击缩小；鼠标滚轮在光标位置缩放；空格键重置视图
- 加载时显示「渲染中...」提示，适配窗口尺寸变化

#### 4. 朱利亚集合交互演示 — `html/julia.html`

- 与曼德博集合同源的复平面迭代分形：像素坐标作为初始值 `z₀`，反复迭代 `z → z² + c`；固定不同的参数 `c` 会得到形态差异很大的朱利亚集合
- **操作**：
  - 鼠标/手指**拖动画面**：默认把指针位置映射到 `c ∈ [-2, 2] × [-2, 2]`，实时调整参数 `c` 并看到图形变化；面板上的「拖动调 c / 拖动移动视图」按钮可切换拖动行为为平移视图（画面跟随指针移动）
  - 拖动「实部 Re(c)」「虚部 Im(c)」两个滑条精确调节 `c`
  - 预设 `c` 下拉菜单：经典树枝、螺旋、闪电、羽毛、兔子、漩涡、雪花；另有「随机」按钮生成随机参数
  - 滚轮在光标位置缩放视图；面板提供放大、缩小、重置视图按钮
  - 键盘：空格重置视图，`R` 恢复默认 `c = (-0.8, 0.156)`
- **渲染与性能**：
  - 拖动或滑动时先用 0.28 倍低分辨率通过 `requestAnimationFrame` 实时预览，停止操作 260ms 后自动渲染全分辨率图像
  - 带平滑逃逸时间着色（2048 级 HSL 调色板），集合内部为深黑，迭代次数随缩放深度自动增加（最高 600）
  - 左下角实时显示缩放倍数、当前迭代次数、参数 `c` 与视图中心；全分辨率渲染时显示「渲染中...」
- 与曼德博演示保持一致的暗色全屏 Canvas 与悬浮控制面板风格

#### 5. 深空星图 · Celestial Atlas — `html/solar-system.html`

- 基于 Three.js（CDN `three@0.160.0`）的 3D 太阳系展示，包含太阳与八大行星（水星、金星、地球、火星、木星、土星、天王星、海王星）的公转、轨道与 3D 标签
- **交互**：
  - 鼠标拖动旋转、滚轮缩放视角（OrbitControls，带阻尼）
  - 点击星球弹出信息面板，显示中英文名、公转周期、距太阳距离、轨道速度与简介；点击空白处取消选中
  - 底部控制栏：播放/暂停、时间倍率滑条（0.1×–5×）、重置视角
- 星空背景、行星配色、土星光环、加载动画与响应式样式

#### 6. 酷炫动态时钟 — `html/cool-clock.html`

- Canvas 2D 绘制的实时模拟时钟：刻度、小时数字、时针/分针/秒针
- 发光指针效果、每秒粒子爆发特效、数字时间与日期显示
- 单文件无依赖，全屏自适应

#### 7. 五彩斑斓的黑 — `html/colorful-black.html`

- 全屏 Canvas 创意视觉 Demo：在极深黑色背景上通过极微弱色彩混合与残影拖尾，呈现“黑中透彩”的效果
- 鼠标移动产生引力/扰动交互，随机色偏持续变化，无外部依赖

#### 8. Agnes 模型 Web 测试页

- **文生图 — `html/test-agnes-image-2.0-flash/index.html`**
  - 调用 Agnes `agnes-image-2.0-flash` 文生图接口（`POST https://apihub.agnes-ai.com/v1/images/generations`）
  - 提示词多行输入（Enter 生成）、5 种尺寸选择、1–4 张批量生成
  - 图片展示：单张全屏 / 多张 2×2 网格，点击图片灯箱预览（ESC 关闭），悬停下载与复制链接
  - 历史记录保存最近 20 条到 `localStorage`，支持复用提示词重新生成、清空历史
  - 接口文档详见 [`html/test-agnes-image-2.0-flash/README.md`](html/test-agnes-image-2.0-flash/README.md)
- **文生视频 — `html/test-agnes-video-v2.0/index.html`**
  - 调用 Agnes `agnes-video-v2.0` 文生视频接口（创建任务 → 每 5 秒轮询 → 完成后取视频 URL）
  - 提示词、时长（5/10/15/18/20 秒）、画面比例（16:9 / 9:16 / 1:1）、模式（std / pro）可选
  - 生成进度条与百分比、HTML5 视频播放、下载 MP4、复制链接
  - 历史记录保存最近 20 条到 `localStorage`，支持历史回放与重新生成
  - 接口文档详见 [`html/test-agnes-video-v2.0/README.md`](html/test-agnes-video-v2.0/README.md)
- **注意**：两个页面的 `API_KEY` 目前为占位符 `'your_key'`，需要自行填写有效的 Bearer Token；页面会从浏览器直接请求 Agnes API，仅适合本地测试，勿将真实 API Key 提交到仓库或部署到公网；如遇 CORS 限制需自备代理。

---

## Godot 版猜数字 · 1A1B — `godot/guess-number/`

网页版 `html/guess-number.html` 的 Godot 4 复刻，玩法规则一致：

- 4 位互不重复数字谜底（可含 0），玩家每次猜 4 个互不重复数字，返回 `xAyB`
- 每局 10 次机会；输入校验失败不扣次数
- 实时计时，分别记录最少步数与最短用时（刷新任一项即新纪录）
- 历史记录倒序展示，A 为金色、B 为青色
- 自动猜一次：过滤 5040 种合法候选后随机选一个提交
- 重新开始保留最佳成绩

**实现要点**（详见 [`godot/guess-number/README.md`](godot/guess-number/README.md)）：

- `main.gd` 以代码构建全部 UI，核心逻辑写成静态函数便于无头测试
- 基准视口 720×940，窗口按 2x HiDPI 物理像素 1440×1600 打开（`canvas_items` + `expand`）；在 1x 屏上窗口会过大，跨平台分发前需调整 `window_width_override` / `window_height_override` 或按屏幕缩放动态计算
- 数字输入间距通过 `FontVariation.spacing_glyph = 16` 设置；回车提交后使用 `LineEdit.keep_editing_on_text_submit = true` 保持编辑状态，并配合 `focus_exited` 延迟重新获取焦点作为兜底
- 最佳成绩保存于 `user://guess_number_best.cfg`（macOS 路径：`~/Library/Application Support/Godot/app_userdata/猜数字 · 1A1B/guess_number_best.cfg`）
- 无头测试：`godot --headless --path godot/guess-number --script res://test_logic.gd` → `all ok`
- 当前未包含导出模板与导出预设；如需打包，需安装与引擎版本匹配的 Godot 4.8 导出模板，并在编辑器中添加 macOS/Windows/Linux 导出预设后执行命令行 `--export-release`

---

## Godot 版朱利亚集合 — `godot/julia/`

网页版 `html/julia.html` 的 Godot 4 复刻，功能基本对齐：

- 使用 fragment shader（`julia.gdshader`）在 GPU 上全屏实时渲染朱利亚集合，平滑逃逸时间着色（HSL 调色板公式与网页版一致），集合内部为深黑
- 两个「拖动模式」按钮可切换拖动行为：**拖动调 c**（指针映射到 `c ∈ [-2, 2] × [-2, 2]`）或 **拖动移动视图**（平移视图，不改变 `c`）
- 「实部 Re(c)」「虚部 Im(c)」滑条；预设下拉（经典树枝、螺旋、闪电、羽毛、兔子、漩涡、雪花）+ 随机按钮；手动修改后显示「自定义」
- 滚轮以光标位置为锚点缩放（0.4×–300×）；放大、缩小、重置视图按钮；快捷键 `空格` 重置视图、`R` 恢复默认 `c = (-0.8, 0.156)`
- 左侧固定侧栏放置全部配置项，实时参数显示在侧栏底部；右侧画布占满剩余空间
- 实时显示缩放倍数、迭代次数、`c` 与视图中心；迭代次数随缩放深度增长，上限 600
- 窗口按 2x HiDPI 配置：基准视口 1000×640、窗口 2000×1280 物理像素（`canvas_items` + `expand`）；1x 屏同样需要减半窗口 override；当前未包含导出模板/预设
- Shader 使用 32 位浮点，极限深缩放会有精度限制；网页版为 64 位 JS 精度
- 纯逻辑（坐标映射、缩放锚点、平移公式、迭代次数、预设查找、边界钳制）位于 `main.gd` 静态函数，由 `test_logic.gd` 无头测试覆盖（输出 `all ok`）
- 按钮、预设下拉与滑条支持 Tab 键盘聚焦并带强调色焦点框；画布支持点击聚焦
- `test_ui.gd` 通过无头模式向根视口注入真实 GUI 输入事件，覆盖侧栏布局、画布坐标换算、点击 / 拖动调 `c`、平移、滚轮锚点、丢失鼠标松开、失焦取消拖动、按钮、滑条、预设与快捷键（输出 `ui all ok`）

**实现要点**（详见 [`godot/julia/README.md`](godot/julia/README.md)）：

- 界面以代码构建：`HBoxContainer` 分为左侧 320 像素侧栏（配置 + 底部实时参数）与右侧 `ColorRect` 画布（挂 `ShaderMaterial`）
- 画布 `gui_input` 处理滚轮与左键按下，直接使用控件局部坐标；拖动中的鼠标移动与松开在 `_input` 中全局跟踪并换算为画布局部坐标，不拦截松开事件以免 GUI `mouse_focus` 卡在画布；鼠标在窗口外松开（motion 无左键掩码）或窗口失焦时自动结束拖动
- 窗口尺寸变化时更新 `u_aspect`，保持复平面比例

---

## 其他语言项目

### Java · JVM 诊断工具测试程序 — `java/JvmTest.java`

用于演示 `jps`、`jinfo`、`jstat`、`jstack`、`jmap`、`jhsdb` 等 JVM 诊断工具的测试程序：

- 启动后打印 PID、JVM 参数与内存池信息
- 注册优雅关闭钩子，启动多个测试线程
- 持续制造内存压力（用于 `jstat` / `jmap` 观察）
- 构造两个锁对象与线程制造死锁场景（用于 `jstack` 查看线程堆栈与死锁）
- 控制台直接打印常用诊断命令提示
- 兼容 Java 8 的 PID 获取方式

```bash
cd java
javac JvmTest.java
java JvmTest
```

### Python · 坦克大战 — `py/tank_game/`

基于 `pygame` 的 800×600 / 60FPS 经典坦克大战：

- **状态机**：`MenuState`（标题页，空格开始）→ `PlayingState`（战斗）→ 关卡完成/游戏结束提示（空格进入下一关或返回菜单）
- **操作**：`←↑→↓` 或 `WASD` 移动，`空格` 发射子弹
- **玩家**：绿色坦克，3 点生命，移动速度 4，独立射击冷却
- **敌人**：红色坦克，1 点生命，从顶部 3 个出生点分批出现；每关基础 10 辆、逐关 +2 辆，场上同时最多 4 辆
- **地图与目标**：三面边界墙、随机砖墙障碍，以及底部黄色基地的 U 形保护墙；子弹可破坏砖墙，基地被击中或玩家生命耗尽即游戏结束
- **计分**：击毁一辆敌方坦克 +100 分；清空当前波次即过关，可继续下一关
- **模块划分**：`config.py` 常量配置、`entities.py` 实体（Tank / Bullet / BrickWall / Base）、`managers.py` 波次与碰撞管理、`game_states.py` 状态与绘制、`main.py` 主循环

```bash
python3 -m pip install pygame
python3 py/tank_game/main.py
```

### FastAPI · SSE 流式阅读器 — `test-sse/`

把 `test-sse/全国II卷高考作文.md`（《守其体者终复明》）去掉 Markdown 标记后，通过 Server-Sent Events 逐字推送到前端模拟流式输出：

- **后端** `test-sse/server.py`（FastAPI + uvicorn）
  - `GET /`：返回前端页面 `static/index.html`
  - `GET /api/info`：返回标题与总字数
  - `GET /api/stream?speed=10`：SSE 端点，`speed` 为每字间隔毫秒数（1–100，默认 10）
  - 事件类型：`start`（总字数与标题）、`char`（单个字符与索引）、`done`（完成标记）
  - 响应头设置 `Cache-Control: no-cache`、`X-Accel-Buffering: no`、`Access-Control-Allow-Origin: *`
  - 端口取环境变量 `PORT`，默认 `8080`
- **前端** `test-sse/static/index.html`
  - 复古纸张排版风格；速度滑条 1–100（慢/中/快，对应约 200ms–30ms 每字的本地渲染节奏）
  - 点击「开始阅读」建立 `EventSource` 连接，后端按 10ms 逐字推送进缓冲区，前端按所选速度逐字渲染
  - 显示已输出字数、进度条与百分比；完成后按钮变为「重新阅读」；出错时显示错误信息

```bash
python3 -m pip install fastapi uvicorn
python3 test-sse/server.py
# 浏览器访问 http://localhost:8080
```

---

## 通用技术说明

- **前端**：纯 HTML + CSS + 原生 JavaScript，无框架、无构建步骤；Canvas 2D 用于时钟、排序可视化、分形、扫雷/游戏渲染等；Three.js 用于 3D 象棋与太阳系；Matter.js 用于合成大西瓜
- **持久化**：
  - 网页游戏使用 `localStorage` 保存最高分、最佳成绩、排行榜、历史记录、静音设置、食物权重等
  - Godot 使用 `ConfigFile` 保存最佳成绩
- **音效**：网页项目大多用 Web Audio API 合成提示音/背景音效，无音频文件；浏览器通常要求用户先发生点击或按键才能激活音频
- **响应式**：网页 Demo 基本都适配窄屏/移动端（媒体查询、触屏按钮、滑动操作、Canvas 按 DPR 缩放）
- **风格**：各 Demo 独立设计视觉风格，包括暗色渐变、明亮儿童向、涂鸦手绘、玻璃拟态、像素复古、复古纸张等

## 已知限制与注意事项

1. **CDN 依赖**：`3d-chinese-chess.html`（jsDelivr Three.js）、`solar-system.html`（unpkg Three.js）、`watermelon.html`（jsDelivr Matter.js）以及部分字体（Google Fonts：贪吃蛇涂鸦版、超级冒险）需要联网加载；断网时会无法渲染 3D/物理场景或回退字体。
2. **AI 测试页**：需要自行在 `index.html` 中填写 `API_KEY`；生成资源 URL 可能有有效期，建议及时下载；API Key 不要提交到 Git。
3. **文档与文件名的历史差异**：
   - `html/snake-doodle/SNAKE_GAMEPLAY.md` 中 v1 文件名写作 `snake.html`，实际文件为 `snake-doodle.html`
   - `html/test-agnes-video-v2.0/README.md` 中页面文件写作 `video_test.html`，实际入口为 `index.html`
   - 儿童算术游戏实际标题为「算术小达人」，文件名仍保留 `kids-addition.html`
4. **Godot 高 DPI**：窗口按 2x 物理像素配置（猜数字 1440×1600、朱利亚集合 2000×1280），在非 Retina（1x）屏幕上会显示过大；导出独立可执行文件前需先安装导出模板并处理窗口尺寸。
5. **测试覆盖**：仓库没有统一的自动化测试套件；两个 Godot 项目均配有 `test_logic.gd` 无头测试，朱利亚集合另有 `test_ui.gd` GUI 回归测试，其余项目主要靠浏览器/手工验证。
6. **Python 依赖**：`pygame`、`fastapi`、`uvicorn` 未在仓库中固定版本，请使用 Python 3 环境安装。
7. **提交约定**：`docs/` 目录与 `.godot/` 缓存不纳入版本控制；提交信息使用 `feat:`、`fix:` 等中文前缀。
