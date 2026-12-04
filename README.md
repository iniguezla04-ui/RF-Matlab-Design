# RF and MATLAB Design Portfolio

This repository collects MATLAB coursework and RF engineering analyses, including a complete receiver-front-end study. The materials cover circuit and signal analysis, RF networks, and documented assignment results.

## Featured project

[`Matlab/RF_Receiver_Design_and_Performance_Analysis.m`](Matlab/RF_Receiver_Design_and_Performance_Analysis.m) evaluates an RF receiver chain through five stages:

1. Compare two RF preselectors using transmission and return loss.
2. Derive and evaluate LNA input and output matching networks.
3. Analyze local-oscillator choices and image-frequency rejection.
4. Cascade each preselector with the matched LNA using ABCD parameters.
5. Estimate receiver gain, noise figure, sensitivity, and requirement margins.

The script prints summary tables and produces frequency-response plots.

## Repository layout

```text
Matlab/
  README.md                 MATLAB coursework and run instructions
  lda798_HW*.m              Assignment analysis scripts
  signalStage.m             Signal-stage helper
  HW*_data.txt              Input data for selected assignments
  *.pdf                     Selected assignment reports
  html/*.pdf                Exported analysis reports
  RF_Receiver_Design_and_Performance_Analysis.m
```

See [`Matlab/README.md`](Matlab/README.md) for a guide to the scripts, data, and reports.

## Run the RF receiver analysis

Use MATLAB with support for `readmatrix`, tables, and standard plotting. The receiver script expects these S-parameter files on your desktop:

```text
%USERPROFILE%\Desktop\ECE361R_Fa26_Project_Data\
  Filter_A.txt
  Filter_B.txt
  LNA_Transistor.txt
```

Each file must have a one-line header followed by frequency in MHz and magnitude/phase pairs for S11, S21, S12, and S22. The data must include measurements at 800, 1000, and 1200 MHz.

From MATLAB, set the current folder to `Matlab` and run:

```matlab
RF_Receiver_Design_and_Performance_Analysis
```

The script opens figures and prints analysis tables and component values in the Command Window. The external S-parameter files are not included in this repository.

## Coursework

The `Matlab` folder also contains assignment scripts and selected exported PDFs. Some assignments depend on data files in the same folder; open the relevant script to confirm its inputs before running it.

