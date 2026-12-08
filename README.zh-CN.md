# MATLAB Tracking Animation Studio

本工具面向**多目标跟踪研究**，用于在基础 MATLAB R2023b 中回放真值、当帧量测和跟踪器估计。整段回放使用固定坐标轴，方便在目标交汇、漏检或航迹中断处停下来检查，也可以直接导出组会动画和论文插图。

[English](README.md) · [数据与绘图约定](docs/spec.md) · [本地验收记录](docs/acceptance.md)

![双目标交汇的真值轨迹与每帧的检测、杂波](assets/crossing.gif)

## 一键运行

将 MATLAB 当前文件夹切换到本项目根目录并运行以下命令。

```matlab
run_demo
```

桌面播放器从第 1 帧暂停。**点击图下方的进度条**即可跳到对应帧，按住拖动可向前或向后浏览，图中的轨迹、量测和仿真时间会随之更新。松开后停在选中帧，点击 **Play** 或按空格继续播放。左右方向键按设定步长前进或后退，Home 和 End 跳到首末帧。[查看播放器截图](assets/player-timeline.png)

批处理运行用 `run_demo(false)`。示例随仓库提供，采用 P1 的种子 42 交汇数据，可独立运行。

| 输出 | 内容 |
| --- | --- |
| `outputs/crossing.gif` | 从 80 次扫描中选取 30 帧，包含首帧、交汇帧和末帧 |
| `outputs/crossing.png` | 第 41 帧（40 s），两个目标在 (300, 200) m 相遇 |

[查看交汇静态图](assets/crossing.png)

## 接入自己的估计结果

```matlab
addpath('src')
[sequence, result] = ttviz.loadSequence('assets/demo_sequence.mat');
style = ttviz.defaultStyle("paper");
style.frameStep = 2;
p = ttviz.play(sequence, result, style);
p.seek(41)
```

可以直接传入结构体，也可以从 MAT 读取 `sequence` 和可选的 `result`。传入 `[]` 即可只回放场景。每个 `result.estimates{k}` 都是当帧估计的结构体数组，必需字段为四维列向量 `x`，可选字段为 `id` 和四维状态协方差 `P`。跟踪器提供跨帧持续 ID 时设置 `result.idsPersistent = true`，无 ID 的估计显示为当帧点，缺失帧处断开轨迹。提供来源标签时，可独立显示或隐藏杂波。没有来源标签时，全部量测使用统一符号。

```matlab
style.showLabels = true;
style.showCovariance = true;
style.axisLimits = [0 600 0 400];
ttviz.export(sequence, result, style, 'outputs/scan41.pdf', 41)
ttviz.export(sequence, result, style, 'outputs/short.gif', [1 11 21 31 41])
```

GIF 和 MP4 可指定递增帧号，PNG、矢量 PDF 和 SVG 每次导出一帧，默认末帧。MP4 需要系统提供 MPEG-4 编码器。GIF 可直接无界面导出。

## 估计协方差与四种绘图风格

```matlab
addpath('src','examples')
[sequence, result] = example_estimates();
style = ttviz.defaultStyle("diagnostic");
p = ttviz.play(sequence, result, style);
p.seek(4)
demo_styles();
```

这个五帧示例使用手工设置的估计点，演示匿名估计、缺失帧与高斯协方差区域。四种预设为 `paper`、`presentation`、`monochrome` 和 `diagnostic`，效果图写入 `outputs/styles/`。可在配置中修改颜色、线型和显示图层。[查看带估计和协方差的示例图](assets/diagnostic.png)

## 复核与引用

```matlab
assertSuccess(runtests('tests/unit'))
assertSuccess(runtests('tests/graphics'))
```

本版处理可装入内存的二维笛卡尔离线序列，支持线性量测映射。时间标签使用原始扫描时间，视频按设定帧率播放。使用本工具生成论文插图时，可引用 *MATLAB Tracking Animation Studio* v0.1.0，同时注明数据集和产生估计结果的算法。[模型与范围](docs/spec.md) · [引用信息](CITATION.cff) · [许可证](LICENSE) · [样例数据来源](THIRD_PARTY_NOTICES.md)
