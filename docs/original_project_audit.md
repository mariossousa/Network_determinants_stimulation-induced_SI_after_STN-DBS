# Audit of the original working project

The original R project mixes four different layers: source-database preparation, confirmatory analysis, exploratory analysis, and generated output. A public code archive should not expose all four as if they were one reproducible pipeline.

## Retained and rewritten

The publication workflow consolidates the manuscript-relevant logic found across:

- `RE-SPEECH- Composite Dysarthria Index Analysis.Rmd`
- `RESPEECH_speech features analysis.Rmd`
- the testing-order sensitivity additions developed for the reviewer response
- the CDI denominator-floor and imaging-outcome additions developed for the reviewer response

The code was rewritten rather than copied verbatim because the working notebooks repeatedly redefine objects, mix filtered and unfiltered data, use absolute paths, and contain superseded model and figure versions.

## Excluded as upstream data engineering

The following types of notebooks should remain in the controlled research environment and should not be presented as manuscript analysis code:

- coordinate and database arrangement notebooks;
- clinical-workbook joins and demographic reconciliation;
- manual order/visit corrections;
- threshold-amplitude reshaping from original clinical files;
- NIfTI discovery and local-path construction.

Their validated output is represented by the single frozen input table described in `data/README.md`.

## Excluded as exploratory or superseded

- old speech-feature and radar-chart experiments;
- repeated right-only and left-only copies of the same analysis;
- automated backward-selection calls;
- observation-wise leave-one-out validation that separates rows from the same participant;
- repeated residualization variants not used in the manuscript;
- duplicated plotting functions and date-stamped output directories;
- temporary Lead-DBS and Slicer scripts that depend on GUI state.

## Excluded generated state

- `.RData`, `.Rhistory`, `.Rproj.user`;
- knitted caches and temporary HTML support directories;
- generated PNG, SVG, XLSX, CSV, MAT, and NIfTI derivatives;
- local analysis manifests containing absolute filesystem paths.

## Decisions requiring author confirmation

Before deposit, the authors must confirm:

1. the final primary covariate set exactly matches the manuscript;
2. `testing_sequence` is verified from source records rather than inferred where visits are ambiguous;
3. the chronic-amplitude field is matched from the clinical extended dataset by participant and hemisphere;
4. the shared data comply with consent and ethics restrictions;
5. the final software license and repository citation.

