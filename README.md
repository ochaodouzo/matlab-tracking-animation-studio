# MATLAB Tracking Animation Studio

Replay **multi-target tracking experiments** in base MATLAB R2023b. Put ground truth, current measurements and your tracker's optional estimates on the same fixed axes. Pause at a crossing, inspect one scan, or export the replay for a paper or a lab meeting.

[简体中文](README.zh-CN.md) · [Data and rendering conventions](docs/spec.md) · [Local verification](docs/acceptance.md)

![Two colored truth trails cross while the current scan's detections and clutter change](assets/crossing.gif)

## Run the crossing demo

Open this repository's root in MATLAB and run the following command.

```matlab
run_demo
```

The desktop player opens paused at scan 1. **Click or drag the timeline below the plot** to jump to a scan. The plot and time label update as you drag. Release to inspect that scan, then click **Play** or press **Space** to continue. Use **Left** and **Right** to step and **Home** and **End** to jump to the first and last scans. [Player screenshot](assets/player-timeline.png)

The demo writes a 30-frame GIF spanning all 80 scans and a PNG at scan 41 (40 s), when both targets occupy (300, 200) m. For batch use, run `run_demo(false)`. [Crossing snapshot](assets/crossing.png)

## Replay your own tracker output

```matlab
addpath('src')
[sequence, result] = ttviz.loadSequence('assets/demo_sequence.mat');
style = ttviz.defaultStyle("paper");
style.frameStep = 2;
player = ttviz.play(sequence, result, style);
player.seek(41)
```

A MAT file supplies `sequence` and may also include `result`. You can pass structs directly. Use `[]` for truth-and-measurement replay. Each `result.estimates{k}` holds objects with a four-component state `x` and optional `id` and `P`. Declare `result.idsPersistent = true` when the tracker supplies stable IDs. Anonymous estimates remain individual points. Missing scans break the corresponding trail. With source labels, clutter and detections have separate markers. Without source labels, all measurements use one neutral marker.

```matlab
style.showLabels = true;
style.showCovariance = true;
style.axisLimits = [0 600 0 400];
ttviz.export(sequence, result, style, 'outputs/scan41.pdf', 41)
ttviz.export(sequence, result, style, 'outputs/short.gif', [1 11 21 31 41])
```

GIF and MP4 take increasing scan indices. PNG, vector PDF and SVG take one scan, defaulting to the last. The MPEG-4 writer is platform-dependent. GIF supports headless export in base MATLAB. File writing uses a temporary file in the destination directory.

## Estimate uncertainty and styles

```matlab
addpath('src','examples')
[sequence, result] = example_estimates();
style = ttviz.defaultStyle("diagnostic");
player = ttviz.play(sequence, result, style);
player.seek(4)
demo_styles();
```

The five-scan fixture uses hand-authored states to demonstrate a missing estimate, an anonymous estimate and a Gaussian covariance contour. The four style previews are written to `outputs/styles/`. Available presets are `paper`, `presentation`, `monochrome` and `diagnostic`. Edit colors, line styles and layer switches on the returned struct. [Diagnostic snapshot](assets/diagnostic.png)

## Verification and citation

```matlab
assertSuccess(runtests('tests/unit'))
assertSuccess(runtests('tests/graphics'))
```

This version supports offline 2-D Cartesian experiments with a linear measurement map. The renderer can project states and covariances into measurement coordinates. Timing always follows the original scan labels, while movie playback runs at the selected frame rate. The [specification](docs/spec.md) gives input sizes, Gaussian coverage and memory costs.

Cite *MATLAB Tracking Animation Studio*, v0.1.0, and identify the dataset and tracker used for your figure. [Citation metadata](CITATION.cff) · [MIT license](LICENSE) · [Sample provenance](THIRD_PARTY_NOTICES.md)
