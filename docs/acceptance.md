# P2 v0.1.0 本地验收

环境为 Windows 64 位、基础 MATLAB R2023b。演示使用与 P1 v0.1.0 发布标签逐字节一致的 MAT 数据。仓库自带了回放所需的全部数据和代码。

| 项目 | 可复核的结果 |
| --- | --- |
| 一键演示 | `run_demo` 在批处理模式正常结束。80 次扫描取 30 帧，包含第 1、41、80 帧。GIF 可读出 30 帧，每帧 720 × 520 像素。第 41 帧 PNG 为 1080 × 780 像素。 |
| 交汇位置 | 第 41 帧，40 s，两目标真值均为 (300, 200) m。该帧有 5 个量测，其中 1 个来自目标。 |
| 数值与输入 | 22 项自动化测试通过。覆盖协议、跨帧 ID、输入顺序、出生消失、量测坐标投影、缺失字段、固定范围、二维及退化高斯区域。 |
| 图形、控件与文件 | 9 项自动化测试通过。100 帧回放保持句柄和坐标范围稳定。用 10,001 帧非等间隔序列驱动鼠标回调，核对点击跳转、双向拖动、松手暂停和当帧时间。另测窗口缩放、单帧和按钮同步。GIF、PNG、PDF、SVG 和 MP4 导出均已复核。 |
| MP4 | 本机提供 MPEG-4 profile。用 `VideoReader` 逐帧读回 3 帧，帧率为 8 fps。 |
| 四种风格 | `demo_styles` 写出 paper、presentation、monochrome、diagnostic 四份 PNG。示例中的估计点为手工构造的显示样例。 |
| 依赖与静态检查 | `matlab.codetools.requiredFilesAndProducts` 检查 17 个 MATLAB 文件，仅报告 MATLAB。对同一组文件运行 `checkcode` 共 0 条消息。 |
| GitHub Actions | 已配置 R2023b 数值测试工作流。远端执行状态待项目首次推送后核对。 |

## 复现

在项目根目录执行以下命令。无参数的 `run_demo` 在桌面模式打开播放器，批处理模式只写文件。

```sh
matlab -batch "restoredefaultpath; run_demo"
matlab -batch "restoredefaultpath; r = runtests('tests','IncludeSubfolders',true); assertSuccess(r)"
matlab -batch "restoredefaultpath; addpath('examples'); demo_styles"
```

[30 帧动图](../assets/crossing.gif) · [交汇帧](../assets/crossing.png) · [估计与协方差图](../assets/diagnostic.png) · [测试工作流](../.github/workflows/test.yml)

## 文件与复核范围

| 文件或目录 | 职责 |
| --- | --- |
| `run_demo.m`、`assets/` | 自包含入口、固定样例、可直接查看的图像 |
| `src/+ttviz/loadSequence.m`、`prepare.m` | 导入数据、验证序列和估计、投影与固定坐标范围 |
| `src/+ttviz/defaultStyle.m`、`covarianceEllipse.m` | 绘图配置、高斯区域计算 |
| `src/+ttviz/play.m`、`export.m`、`private/` | 交互控制、复用句柄、文件导出和共用内部函数 |
| `examples/`、`tests/unit/`、`tests/graphics/` | 教学估计、四种风格、数值测试与本地图形测试 |

代码审查覆盖公共函数帮助、命名、输入检查、图形资源清理和错误传播。导出的像素外观可能随平台字体和渲染器变化，MP4 编码取决于系统 profile。协方差模型、数值秩和内存开销见规格。[规格说明](spec.md) · [MathWorks 编码指南](https://github.com/mathworks/MATLAB-Coding-Guidelines) · [Google 开源项目风格指南中文版](https://github.com/zh-google-styleguide/zh-google-styleguide)
