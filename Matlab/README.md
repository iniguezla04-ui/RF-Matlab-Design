# MATLAB Coursework and RF Analysis

This folder contains MATLAB assignment scripts, selected input data, and exported reports. Files remain grouped by their existing naming conventions; no source or result files need to be moved to run the featured receiver analysis.

## Featured RF receiver analysis

Run [`RF_Receiver_Design_and_Performance_Analysis.m`](RF_Receiver_Design_and_Performance_Analysis.m) in MATLAB. It compares two preselectors and models an LNA, matching networks, image rejection, and receiver noise/gain budget.

### External input files

The script reads three S-parameter files from:

```text
%USERPROFILE%\Desktop\ECE361R_Fa26_Project_Data\
```

Required filenames:

- `Filter_A.txt`
- `Filter_B.txt`
- `LNA_Transistor.txt`

The script expects a header row followed by frequency in MHz and magnitude/phase pairs for S11, S21, S12, and S22. The data must contain exact frequency entries at 800, 1000, and 1200 MHz. These inputs are not stored in the repository.

### Run

Set MATLAB's current folder to this directory, then run:

```matlab
RF_Receiver_Design_and_Performance_Analysis
```

The analysis displays plots and prints tables, matching-network values, and receiver requirement results in the Command Window.

## Folder contents

| Files | Description |
|---|---|
| `lda798_HW1.m` through `lda798_HW10.m` | Individual MATLAB assignment scripts |
| `HW6_data.txt`, `HW7_data.txt`, `HW8_data.txt` | Data files used by selected assignments |
| `signalStage.m` | Signal-stage helper function |
| `*.pdf` | Selected assignment hand-ins and reports |
| `html/*.pdf` | Exported assignment and receiver-analysis reports |

Some assignment scripts may rely on input files or paths specific to their original coursework environment. Review a script's opening section before running it.
