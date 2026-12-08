function style = defaultStyle(preset)
%DEFAULTSTYLE Select colors, layers and playback defaults.
%   STYLE = ttviz.defaultStyle(NAME) accepts paper, presentation, monochrome
%   and diagnostic. Unknown names raise a validation error. Edit the returned
%   fields before passing STYLE to prepare, play or export.

arguments
    preset (1,1) string {mustBeMember(preset, ["paper","presentation","monochrome","diagnostic"])} = "paper"
end
style.palette = [0.03 0.34 0.58; 0.78 0.31 0.06; 0.00 0.46 0.40; 0.52 0.32 0.65];
style.estimateColor = [0.47 0.17 0.52];
style.measurementColor = [0.12 0.26 0.32];
style.clutterColor = [0.50 0.55 0.58];
style.background = [1 1 1];
style.foreground = [0.12 0.17 0.21];
style.truthLineStyle = '-';
style.estimateLineStyle = '--';
style.lineWidth = 1.8;
style.fontSize = 12;
style.showTruth = true;
style.showMeasurements = true;
style.showClutter = true;
style.showEstimates = true;
style.showHistory = true;
style.showLabels = false;
style.showCovariance = false;
style.confidence = 0.95;
style.axisLimits = [];
style.frameRate = 8;
style.frameStep = 1;
switch preset
    case "presentation"
        style.background = [0.08 0.12 0.16];
        style.foreground = [0.93 0.95 0.96];
        style.palette = [0.39 0.80 1; 1 0.65 0.30; 0.47 0.85 0.63; 0.85 0.64 1];
        style.measurementColor = [0.91 0.94 0.97];
        style.clutterColor = [0.58 0.65 0.69];
        style.estimateColor = [1 0.61 0.82];
        style.fontSize = 14;
        style.lineWidth = 2.5;
    case "monochrome"
        style.palette = [0.10 0.10 0.10; 0.46 0.46 0.46; 0.28 0.28 0.28];
        style.estimateColor = [0.25 0.25 0.25];
        style.measurementColor = [0.10 0.10 0.10];
        style.clutterColor = [0.60 0.60 0.60];
        style.showLabels = true;
    case "diagnostic"
        style.showLabels = true;
        style.showCovariance = true;
end
end
