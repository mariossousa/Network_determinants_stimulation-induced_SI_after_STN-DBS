# RE-SPEECH analysis

Reproducible R Markdown analyses for the behavioral results on stimulation-induced
speech impairment after subthalamic nucleus deep brain stimulation (STN-DBS). The
workflow generates the behavioral tables, figures, model summaries, data checks
and selected manuscript-value reconciliations. Imaging and other externally
generated manuscript items are outside its scope; see the coverage table in
[`RE_SPEECH_analysis.Rmd`](RE_SPEECH_analysis.Rmd).

## Reproduce the analysis

Use R and RStudio (or Rscript) with Pandoc available. Install the packages
declared in the report's `required` vector, then run from the repository root:

```r
rmarkdown::render("RE_SPEECH_analysis.Rmd")
```

Or open `RE_SPEECH_analysis.Rmd` in RStudio and select **Knit**. The knitted HTML
report is written to the repository root. Tables, figures, model objects,
diagnostics, input checksum, package versions and session information are written
to `results/behavioral/`.

The report exports figures as vector PDF and 600-dpi LZW-compressed TIFF, plus
300-dpi PNG previews. The HTML uses responsive figure sizing, a floating table of
contents and initially collapsed code chunks. Figure dimensions are set in inches
in the `save_plot()` calls; review the final dimensions and each figure against
the selected journal's current artwork requirements before submission.

## Data and privacy

`RE_SPEECH_data.csv` contains pseudonymized participant-level clinical and speech
measurements. Pseudonymization does not guarantee anonymity: exact clinical
values may permit re-identification. Do not redistribute or publish the dataset
unless the applicable consent, ethics approval, data-use agreement and institutional
sharing rules permit it. The linkage key is not part of this repository. The
analysis performs schema and consistency checks; it is not a privacy or
disclosure-risk assessment.

Variable definitions, transformations, analysis scope and known figure-level
limitations are documented in [`DATA_DICTIONARY.md`](DATA_DICTIONARY.md) and the
R Markdown report.

## Publication handoff

Before depositing or submitting this repository, confirm the target journal's
current code/data-sharing and figure specifications, obtain the required data
sharing approvals, and add the appropriate citation and license information
once those are confirmed by the authors and institution. This repository does
not assert an open license or journal-specific compliance.
