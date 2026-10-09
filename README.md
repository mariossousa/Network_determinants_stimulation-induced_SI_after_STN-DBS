# RE-SPEECH analysis code

**Manuscript reconciliation status: development draft.** Read `docs/manuscript_to_code_audit.md` before running or depositing this archive. The manuscript review identifies missing analyses and unresolved outcome definitions; syntax checks do not establish reproduction of the paper's numerical results. No patient data or manuscript text is included in this code archive.

This repository contains the statistical code supporting the RE-SPEECH manuscript. It is deliberately analysis-focused: the workflow begins with a frozen, de-identified analysis table and does not reproduce the internal clinical-database assembly process.

## Reproducible workflow

1. Place the de-identified input file at `data/re_speech_analysis.csv`.
2. Review the required fields in `data/README.md`.
3. Open `RE_SPEECH_Nature_Communications.Rproj`.
4. Install the packages declared in `DESCRIPTION`.
5. Run `source("run_all.R")` from the project root.

The workflow renders, in order:

- `analysis/01_primary_analysis.Rmd`: cohort description, manuscript Table 2 dose-response mixed model, estimated marginal means, and diagnostics.
- `analysis/01b_reported_secondary_analyses.Rmd`: chronic and experimental CDI summaries, objective-subjective correlations, repeatability, language sensitivity, and contact-distance analyses.
- `analysis/02_reviewer_sensitivity_analyses.Rmd`: hemisphere testing-order interaction and CDI normalization robustness analyses.
- `analysis/03_imaging_outcomes.Rmd`: prespecified residualized CDI and individual speech-feature outcomes used for imaging.

All generated material is written to `results/`. No results are read back as inputs.

## What was intentionally excluded

The original working project contains essential research records as well as exploratory and administrative material. The following are not part of the publication workflow:

- manual spreadsheet corrections and database-merging notebooks;
- duplicated, dated, and superseded analysis notebooks;
- `.RData`, `.Rhistory`, `.Rproj.user`, caches, and rendered temporary files;
- hard-coded local paths and local Lead-DBS/NIfTI manifests;
- patient dates, names, medical-record fields, and other direct identifiers;
- stepwise model selection and repeated versions of the same plot;
- intermediate figures and tables produced during exploration.

The frozen input must therefore be created and quality-controlled before release. This separation prevents local database operations from silently changing the published analysis.

## Statistical principles

- The primary outcome is the unadjusted Composite Dysarthria Index (CDI), `globalscore`.
- Repeated observations are handled using a participant random intercept.
- Experimental condition is modeled categorically in its prespecified order.
- Missing model variables are handled by explicit complete-case selection, with the retained sample reported for every model.
- Lead-DBS cross-validation holds out an entire participant, not a single observation.
- Automated backward selection is not used.
- The testing-order sensitivity model contains the direct `side × testing_sequence` interaction requested during peer review.
- Imaging residuals are secondary derived outcomes; they are not substituted for the CDI in the primary behavioral model.

## Data availability and privacy

`subject_id` must be a study-specific pseudonym. Before depositing data, confirm that sharing the row-level table is permitted by the consent, ethics approval, and journal data-availability agreement. If row-level data cannot be shared, deposit the code, data dictionary, and an access procedure rather than identifiable source data.

## Software environment

Package requirements are listed in `DESCRIPTION`. The rendered analysis records `sessionInfo()` so that the exact R and package versions used for the publication are preserved. For the final archived release, create and commit an `renv.lock` file from the machine used to generate the reported results.

## Before public release

- Verify the outcome direction and all condition labels against the manuscript.
- Replace the placeholder author and repository information in `DESCRIPTION`.
- Add the approved software license.
- Confirm that the frozen CSV contains no direct identifiers or local filesystem paths.
- Render all notebooks in a clean R session and compare every reported value with the manuscript.
