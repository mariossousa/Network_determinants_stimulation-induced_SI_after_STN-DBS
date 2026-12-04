# RE-SPEECH analysis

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

The ZIP must include models_Supplementary_tables.xlsx, with a sheet named models_Supplementary_tables, to reproduce Supplementary Tables 1, 2, 3 and 5. If absent, the notebook warns and skips those tables. Table 2 uses Figure S12.xlsx.

These files reproduce the supplied R analyses. Lead-DBS model training, imaging maps, cross-validation and permutation analyses require their original inputs and workflows.
