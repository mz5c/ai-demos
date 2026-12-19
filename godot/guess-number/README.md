# 猜数字 · 1A1B（Godot 版）

网页版 [`html/guess-number.html`](../../html/guess-number.html) 的 Godot 4 复刻：谜底是随机 4 位互不重复的数字（可含 0，如 `0271`），玩家每次猜 4 个互不重复的数字，返回 `xAyB` 提示。

- **A**：数字和位置都猜对的个数
- **B**：数字猜对但位置不对的个数

例：谜底 `0271`，猜 `1234` → `1A1B`。

## 玩法与功能

- 每局 10 次机会，猜中或机会用完结束并揭晓答案
- 输入校验：必须是 4 位数字，且 4 个数字不能重复（校验失败不扣次数）
- 实时计时；最佳成绩分别记录**最少步数**和**最短用时**，刷新任一项即为新纪录
- 历史记录倒序展示（最新在最上方），A 为金色、B 为青色
- **自动猜一次**：按历史反馈过滤所有 5040 种合法数字，从剩余候选中随机挑一个提交
- 重新开始：重置谜底、计时、机会与历史，保留最佳成绩

## 环境要求

- **Godot 4.x**（使用 Godot 4.8 stable 开发与验证；渲染器为 GL Compatibility）
- 无第三方插件、无外部资源依赖；中文字体使用系统字体回退（macOS 为 PingFang SC，也配置了 Windows / Linux 常见中文字体名）
- 支持 macOS / Windows / Linux 桌面端
- 窗口尺寸按 2x HiDPI 物理像素配置：macOS Retina 屏上实际显示为 720×800 点，界面等比缩放；在 1x 屏上会按 1440×1600 显示而过大，需要把 `project.godot` 里的 `window_width_override` / `window_height_override` 减半

## 运行方式

### 方式一：Godot 编辑器

1. 打开 Godot，选择「导入」（Import），选中 `godot/guess-number/project.godot`
2. 按 `F5` 运行主场景

### 方式二：命令行

```bash
# 通用（godot 在 PATH 中，或替换为 Godot 可执行文件完整路径）
godot --path godot/guess-number

# macOS 示例（Godot.app 安装在 /Applications）
/Applications/Godot.app/Contents/MacOS/Godot --path godot/guess-number
```

## 测试

无头模式运行逻辑自检（反馈算法、输入校验、时间格式、5040 候选数、谜底随机生成、自动猜策略在 10 步内命中）：

```bash
godot --headless --path godot/guess-number --script res://test_logic.gd
# 预期输出：all ok
```

## 文件结构

```
godot/guess-number/
├── project.godot    # 项目配置（基准视口 720×940，窗口按 2x 物理像素 1440×1600 打开，canvas_items 等比缩放）
├── main.tscn        # 主场景：单个 Control 根节点，挂载 main.gd
├── main.gd          # 全部逻辑与界面（代码构建 UI、核心逻辑为静态函数）
├── test_logic.gd    # 无头逻辑测试脚本
└── README.md
```

## 数据存储

最佳成绩通过 `ConfigFile` 保存在 `user://guess_number_best.cfg`（macOS 下位于 `~/Library/Application Support/Godot/app_userdata/猜数字 · 1A1B/`）。删除该文件即可重置最佳成绩。
