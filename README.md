# Network determinants of stimulation-induced speech impairment after STN-DBS in Parkinson’s disease

# Analysis

This repository contains the R notebook for the speech and contact-distance
analyses reported in the RE-SPEECH manuscript. The notebook uses `Source_Data.xlsx`.

## Run the analysis

Install the packages listed at the beginning of `Analysis_source_data.Rmd`.
From the repository folder, run this in the RStudio Console:

```r
rmarkdown::render(
  "Analysis_source_data.Rmd",
  params = list(workbook = normalizePath("Source_Data.xlsx", mustWork = TRUE))
)
```

The command creates an HTML report and saves figure PDFs, CSV tables and R
session information in `results/r_analysis`. To run analyses individually,
open the notebook in RStudio and run Setup and Shared functions first.
