# RE-SPEECH

Analysis code for **Network determinants of stimulation-induced speech impairment after STN-DBS in Parkinson’s disease**.

## Open the analyses

| File | Contents |
|---|---|
| [01 Primary analysis](analysis/01_primary_analysis.Rmd) | Cohort description, condition dose-response mixed model, estimated marginal means, diagnostics and condition profiles |
| [02 Testing order and normalization](analysis/02_testing_order_and_normalization.Rmd) | Hemisphere × testing-sequence model, participant plots, OFF-reference distributions and CDI normalization sensitivity |
| [03 Imaging outcomes](analysis/03_imaging_outcomes.Rmd) | Derivation and export of adjusted CDI and individual speech-feature outcomes |

These files contain the available R analyses. Reproduction of all manuscript results is still being verified. Lead-DBS spatial mapping and imaging cross-validation are not executed by these notebooks.

## Run in RStudio

1. Open [RE_SPEECH_Nature_Communications.Rproj](RE_SPEECH_Nature_Communications.Rproj).
2. Place the analysis dataset at `data/re_speech_analysis.csv`; see the [data instructions](data/README.md) and [variable dictionary](data/schema.csv).
3. Install the dependencies listed in [DESCRIPTION](DESCRIPTION).
4. Open an analysis above to inspect its code, or run all three from the project root:

```r
source("run_all.R")
```

Reports are saved in `results/`, figures in `results/figures/`, tables in `results/tables/`, and model objects in `results/models/`. Shared functions are in [R/functions.R](R/functions.R).

## Data and software

Extracted study data are available upon reasonable request from the corresponding author, as described in the manuscript. Raw voice recordings are not publicly available for privacy reasons. Participant data are not included in this repository.

Each rendered notebook records its R and package versions with `sessionInfo()`. The code is currently a development version; a software license and a frozen software environment remain to be finalized before public release.
