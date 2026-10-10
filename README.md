# RE-SPEECH

Behavioral analyses for *Network determinants of stimulation-induced speech impairment after STN-DBS in Parkinson’s disease*.

## Run the analyses

Download the repository and open `RE_SPEECH_Nature_Communications.Rproj` in RStudio.

```r
source("setup.R")    # install missing packages
source("run_all.R")
browseURL("results/behavioral/index.html")
```

Tested with R 4.6.1 on macOS. Each run saves the package versions alongside the results.

## Contents

| File | Analysis |
|---|---|
| `analysis/manuscript/01_tables.R` | Clinical characteristics and mixed-effects models: Tables 1–2 and S1–S5 |
| `analysis/manuscript/02_figure_1.R` | Chronic and experimental speech outcomes: Figure 1 |
| `analysis/manuscript/03_supplementary_figures.R` | CDI normalization, testing sequence and language: Figures S9, S11 and S12 |
| `data/` | Pseudonymized inputs and variable definitions |
| `R/` | Shared functions, plot labels and data checks |

Results are written to `results/behavioral/` as CSV tables and PNG/PDF figures.
The results page links each output to its figure or table. Lead-DBS imaging analyses
are not included.

## CDI calculation

The statistical tables use unadjusted OFF-normalized CDI where specified in the code.
Figure 1 uses `cleaned_globalscore_agegendlangddchargemoca`, adjusted for age, sex,
language, disease duration, MoCA and contralateral charge per pulse, with a participant
random intercept. Experimental and chronic observations are fitted separately.
The recalculated scores are checked against the saved Figure 1 values.

`re_speech_coded.csv` supplies the tables and supplementary analyses.
`figure_1_coded.csv` preserves the original Figure 1 inputs. The files overlap and
must not be combined. See [data definitions](data/README.md).

## Notes

Time since surgery is converted to months using days / 30. Missing values are not
imputed. The chronic adjustment has a singular random-effects fit; its warning is retained.

The supplied code does not reproduce every manuscript panel. Repeat-trial reliability
and contact-distance analyses need additional source data. Table 1 lead type,
handedness and medication timing still require source confirmation. Figures S9/S11/S12
have not been verified against every value in the submitted figures. Figure S11 uses
experimental conditions; its caption's phrase “all stimulation conditions” needs clarification.
Figure 1a uses a violin/boxplot display rather than the mean/CI description in the caption.

## Data access and reuse

Participant codes are consistent across the two datasets. The private linkage key,
original identifiers, dates and imaging paths are not included. These data are
pseudonymized, not anonymous: exact clinical values remain. Confirm institutional
and consent requirements before making the repository public. A reuse license has
not yet been assigned.
