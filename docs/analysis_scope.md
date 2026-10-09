# Analysis scope and provenance

## Included

- creation of the CDI from the seven prespecified speech features;
- experimental and chronic-condition analyses;
- the primary repeated-measures linear mixed model;
- model diagnostics and estimated marginal means;
- participant-grouped cross-validation;
- hemisphere testing-order sensitivity analysis;
- CDI denominator and normalization robustness checks;
- derivation of prespecified adjusted outcomes for imaging.

## Excluded from the public analysis

- importing and reconciling multiple clinical workbooks;
- manual corrections to order, visit, or demographic fields;
- contact-coordinate and NIfTI path management;
- local Lead-DBS GUI setup and MATLAB state files;
- exploratory clustering, PCA, radar plots, and abandoned models;
- stepwise predictor selection;
- duplicated figure code and superseded output formats.

These excluded operations either concern data governance, depend on local software/filesystem state, or are not required to reproduce the manuscript's inferential results. Their outputs must be frozen and documented upstream.

## Immutable analysis input

The deposited input table should receive a checksum when the manuscript results are frozen. Record it with, for example:

```r
tools::md5sum("data/re_speech_analysis.csv")
```

The checksum printed in the rendered report is the authoritative link between code and data.

