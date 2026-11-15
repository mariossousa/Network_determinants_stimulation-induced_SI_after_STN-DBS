# Network determinants of stimulation-induced speech impairment after STN-DBS in Parkinson’s disease

Reproducible R Markdown analyses for the results on stimulation-induced
speech impairment after subthalamic nucleus deep brain stimulation (STN-DBS). The
workflow generates the tables, figures and model summaries. Imaging and other externally
generated manuscript items are outside its scope.

## Reproduce the analysis

Use R and RStudio (or Rscript) with Pandoc available. Install the packages
declared in the report's `required` vector, then run from the repository root:

```r
rmarkdown::render("Analysis_source_data.Rmd")
```

Or open `Analysis_source_data.Rmd` in RStudio and select **Knit**. The knitted HTML
report is written to the repository root. Tables, figures, model objects,
diagnostics, input checksum, package versions and session information are written
to `results/`.

The report exports figures as vector PDF and 600-dpi LZW-compressed TIFF, plus
300-dpi PNG previews. The HTML uses responsive figure sizing, a floating table of
contents and initially collapsed code chunks.

## Data and privacy

`Source_data.csv` contains pseudonymized participant-level clinical and speech
measurements. Pseudonymization does not guarantee anonymity. The linkage key is not 
part of this repository. 
