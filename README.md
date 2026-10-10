# RE-SPEECH

Behavioral analyses for *Network determinants of stimulation-induced speech impairment after STN-DBS in Parkinson’s disease*.

## Run

Download the repository and open `RE_SPEECH_Nature_Communications.Rproj` in RStudio.
Install the following packages once:

```r
install.packages(c("broom.mixed", "car", "dplyr", "ggplot2", "here", "Hmisc",
                   "lme4", "lmerTest", "purrr", "tibble", "tidyr", "knitr", "rmarkdown"))
```

Open **RE_SPEECH_analysis.Rmd** and click **Knit**, or run:

```r
rmarkdown::render("RE_SPEECH_analysis.Rmd")
```

The HTML report contains the code, tables and plots. Separate outputs are saved to
`results/behavioral/`. Tested with R 4.6.1 on macOS; each run records package versions.

## Files

- `RE_SPEECH_analysis.Rmd`: all included behavioral analyses, in manuscript order.
- `data/re_speech_coded.csv`: clinical, acoustic and unadjusted CDI data.
- `data/figure_1_coded.csv`: original Figure 1 inputs and saved adjusted CDI.
- `data/README.md`: variable definitions.

The datasets overlap and must not be combined. Figure 1 adjustments are fitted
separately for chronic and experimental observations. Tables use unadjusted CDI
where specified. The document checks data integrity and compares calculated results
with the manuscript. Remaining discrepancies and missing analyses are noted in the report.
Lead-DBS imaging analyses are not included.

## Data and reuse

The datasets are pseudonymized, not anonymous. Original identifiers and the private
linkage key are excluded. Confirm institutional and consent requirements before making
participant-level data public. A reuse license has not yet been assigned.
