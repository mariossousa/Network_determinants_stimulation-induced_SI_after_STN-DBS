# Network determinants of stimulation-induced speech impairment after STN-DBS in Parkinson’s disease

Place Analysis_source_data.Rmd and Source_data.zip in the same folder.
Install dependencies once:

```r
install.packages(c("rmarkdown", "readxl", "dplyr", "tidyr", "ggplot2", "lmerTest", "car", "ggbeeswarm", "patchwork"))
```

Run from that folder:

```r
rmarkdown::render("Analysis_source_data.Rmd")
```

The notebook reads the individual Excel files directly from the ZIP after temporary extraction. It also accepts the previous combined workbook through the workbook parameter. Figure PDFs, CSV results and session information are saved in results/r_analysis.

These files reproduce the supplied R analyses. Lead-DBS model training, imaging maps, cross-validation and permutation analyses require their original image data inputs and workflows.
