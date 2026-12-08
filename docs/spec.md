# Tracking Animation Studio v0.1.0

## Purpose and data

Replay two-dimensional multi-target experiments in base MATLAB R2023b. The renderer reads completed scans and optional tracker output without changing them. The bundled crossing experiment comes from Tracking Scenario Lab v0.1.0 and works with this repository alone.

| Input | Interpretation |
| --- | --- |
| `sequence.meta` | TrackingSequence-v1 schema `"1.0"`, `Cartesian2D`, state layout `[px; py; vx; vy]`, position in metres and time in seconds. |
| `time`, `measurements` | A finite, strictly increasing 1-by-K time row and K cells of 2-by-N measurements. A scan with no measurements contains `zeros(2,0)`. |
| `truth` | Optional K cells of objects with a positive integer `id` and finite 4-by-1 state `x`. A missing target leaves a gap in its trail. |
| `oracle` | Optional K rows of source IDs aligned with measurement columns. Zero marks clutter. Without labels all measurements share a neutral marker. |
| `sensor.H` | Optional finite 2-by-4 linear map. Its default selects position. For a different map, both states and covariance are projected into measurement coordinates, and the axes are labeled accordingly. |
| `result.estimates` | Optional, passed separately. Each scan has a struct array with `x` and optional `id`, `P` (4-by-4 state covariance). Empty scans and anonymous estimates are supported. |
| `result.idsPersistent` | Set this logical scalar to true only when the producing method assigns stable estimate IDs. Only identified estimates under this declaration have trails. Truth and estimate IDs belong to separate namespaces. |

## Replay and export

Draw the current scan's measurements, current objects and optional histories. Compute axis limits once over the displayed sequence or accept explicit `[xmin xmax ymin ymax]`. Reuse graphics handles when playing, seeking and exporting. A backward seek rebuilds the visible trail up to the selected scan. Histories break when an ID is absent. Current estimates with missing covariance or ID remain visible.

For a supplied covariance, project into the plotted coordinates as `C = H*P*H'`. With `C = V*D*V'`, transform the unit circle by `r*V*sqrt(D)`. For two positive eigenvalues the standardized Gaussian radius has cumulative probability `1-exp(-r^2/2)`, so `r = sqrt(-2*log(1-confidence))`. For rank one the central Gaussian segment uses `r = sqrt(2)*erfinv(confidence)`. At rank zero the region is a single point carrying all the probability. Eigenvalues within 64 units of floating-point spacing at the largest eigenvalue are treated as zero. Each boundary uses 65 points, including the repeated endpoint. These regions describe estimate uncertainty. [Chi-square distribution, NIST](https://www.itl.nist.gov/div898/handbook/eda/section3/eda3666.htm) · [Inverse error function, MathWorks](https://www.mathworks.com/help/matlab/ref/erfinv.html)

The player supports play, pause, forward and backward stepping, and a configurable scan stride. Its interactive timeline is linear in scan index. Clicking or dragging pauses playback and displays the nearest scan, including scans between stride steps. Releasing the pointer leaves that scan selected. The time label always reports the original timestamp, including for unevenly spaced scans.

The headless exporter writes GIF and platform-supported MPEG-4 at the chosen playback rate. PNG, vector PDF and SVG each show one specified scan. Exporting a subset of scans does not interpolate samples.

The history arrays store two coordinates per scan per distinct persistent ID. For K scans and L such IDs, their memory grows as O(KL) in addition to observations and optional contours. Drawing scan k with full histories can transfer O(kL) coordinates to the graphics system. This implementation targets offline experiments that fit in memory.

## Acceptance

The clean-path demo must read the bundled MAT, write a 30-frame GIF spanning all 80 scans, and write a PNG at the two-target crossing on scan 41. Additional checks exercise 100 scans with fixed limits, handle reuse, empty measurements, births, deaths, missing IDs and missing covariance. Four style presets and separate numerical and graphics tests are included. MP4 playback is checked on a system reporting an MPEG-4 writer.
