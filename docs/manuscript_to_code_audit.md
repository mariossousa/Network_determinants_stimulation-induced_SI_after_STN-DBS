# Manuscript and code reconciliation

Reviewed source: Main_text_R1_clean_version.docx, supplied by the author. This is a review of the main text, its figure captions, and two embedded tables. The supplementary document and final saved imaging configurations were not supplied for this review. The manuscript itself is not redistributed in this repository.

## Conclusion

The initial cleaned repository is an organizational draft, not yet a verified reproduction of this manuscript. Several simplifications changed the analysis or omitted reported work. The final archive should be organized around manuscript outputs and preserve the exact analyses that generated them. Database housekeeping can be removed from execution, but scientifically consequential derivations must remain documented and reproducible.

## Results to code coverage

| Manuscript output | Required implementation | Status and next action |
|---|---|---|
| Table 1; demographics Results | Participant-level summaries for age, sex, onset age, disease duration, surgery interval in months, language, MoCA, LEDD, agonist LEDD, MDS-UPDRS III, time since dose; hemisphere-level chronic amplitude, pulse width and frequency; lead type | Current Table 1 is incomplete. Do not use the first repeated row without verifying consistency. Add a participant table and a participant-by-hemisphere stimulation table. |
| Figure 1a; chronic Results | CDI direction counts per hemisphere, mean and 95% CI, paired signed-rank comparison | Missing from current executable notebooks. Counts use 24 hemispheres per side; the paired comparison should use verified bilateral pairs, with its own sample size. |
| Figure 1b and 1d | Spearman association between CDI and normalized blinded self-rating, separately for chronic and experimental data | Missing. Requires self-rating and its hemisphere-specific OFF reference, or a verified normalized rating. Define handling of zero OFF self-ratings. |
| Figure 1c | Condition profile by hemisphere with exact published CDI definition; experimental variance comparison | Profile exists but uses raw globalscore. Manuscript says adjusted CDI is used subsequently: reconcile before claiming equivalence. Levene test missing. |
| Table 2 | Ordered seven-level condition with polynomial contrasts and participant random intercept | Formula structure now present in 01_primary_analysis.Rmd. The outcome identity remains unresolved. Recover the exact model producing linear 7.584 and quadratic 3.454. The broad covariate model is not Table 2. |
| Supplementary Table 1 | Clinical/demographic factors LMM | Obtain the full final formula from the supplement or saved model; the main text refers to the supplement for predictor definitions. Preserve missing-data sample. |
| Supplementary Table 3; Supplementary Figure 11 | Hemisphere-by-testing-sequence interaction and visualization | A candidate model exists, but its limited adjustment set is not established as the model generating beta 0.003 and p 0.998. Separate trial order from hemisphere sequence and visit. |
| Supplementary Table 4 | Individual hemisphere assessment order | Existing helper needs explicit verified sequence and eligibility. Preserve unilateral participants in the cohort table without inventing which hemisphere was tested first. The bilateral sequence comparison is 13 versus 10. |
| Supplementary Table 5; Supplementary Figure 12 | Hemisphere-by-language interaction and condition models within German and French groups | Missing. Recover exact formulas, outcomes and analysis samples. Label exploratory as the manuscript does. |
| Supplementary Figure 1 | Recruitment and exclusions: 30 recruited, five excluded, 25 analyzed | Retain a de-identified inclusion/exclusion summary. Cannot reconstruct excluded participants from the final 25-person table. |
| Supplementary Figure 2 | Seven-feature BT03 repeat correlations and feature variability tests | Missing. Requires unaveraged paired repeats. An already averaged observation table cannot reproduce this result. |
| Supplementary Figures 3 and 5 | Chronic and experimental N-maps | Imaging workflow outputs. Preserve E-field selection, grid, threshold and overlap-count rule. |
| Supplementary Figure 4 | Contact distance from motor STN center; paired signed-rank and median-centered Levene/Brown–Forsythe test | Missing from current public workflow. Source coordinate CSVs have no participant identifier: obtain a verified mapping before pairing. Preserve the reported tests and distinguish any additional dependence-aware sensitivity analysis. |
| Supplementary Figure 6 | Fiber threshold and display-threshold sensitivity | Requires saved Lead-DBS settings/results across the actual grid, not just R plotting. Manuscript ranges are >1–50 V/mm and 10–35%; recover actual tested values. |
| Supplementary Figures 7 and 8 | HCP and PPMI replication | Requires connectome/version, input row order, settings, model outputs and CV assignments for each side. |
| Supplementary Figure 9 | OFF distributions and feature-specific 10th-percentile denominator floor | Implementation now uses per-feature 10th percentiles including zeros. Still verify OFF uniqueness, feature direction, missing features, and whether adjusted CDI was recomputed after flooring. |
| Supplementary Figure 10 | Imaging sensitivity using participant-random-intercept-only CDI | Current imaging notebook has charge-plus-ID and age-containing models instead. Add the exact ID-only outcome and rerun the published imaging workflow using its recorded settings. |
| Figures 2–4 | Chronic/experimental sweet-spot and fiber analyses, permutation and CV plots | Not reproduced by the R repository. Include the custom MATLAB scripts actually used and a settings manifest. A behavioral LMM LOPO analysis does not reproduce these imaging validations. |
| Figures 5–6 | Protocol and analysis schematics | Archive editable artwork and explain data-derived components; no need to fabricate an R statistical script for schematic artwork. |

## Discrepancies requiring resolution before numerical reproduction

### Which CDI is used for which result

Methods states that sex, language, disease duration, MoCA and contralateral charge per pulse were regressed out, and that adjusted CDI was used in subsequent analyses. Earlier working code includes age in the similarly named cleaned outcome. The current imaging notebook still includes age. These are different models. The manuscript text is evidence of intended reporting, but is not enough to establish which saved outcome generated each figure.

Create one explicit outcome registry: cdi_raw, cdi_adjusted_manuscript, cdi_id_only, and cdi_floor10 (plus its adjusted version if that was used). For each, record formula, training rows, treatment of random effects, missing-data handling, and whether chronic and experimental conditions were fit together or separately. Do not infer the formula from the column name or silently overwrite an existing cleaned score.

Residual zero means the fitted model's expectation, whereas raw normalized CDI zero is the OFF reference. The improvement/worsening counts and figure labels must identify which zero is being interpreted. Confirm this before reproducing the reported 11/24 and 13/24 counts.

### Table 2 versus the clinical factors model

Table 2 lists only condition polynomial terms and the intercept. Reproduce it using an ordered factor with all seven levels and the same contrast normalization. The clinical predictor model belongs to Supplementary Table 1. The first cleanup merged these purposes and should not be treated as an equivalent analysis. Confirm the precise CDI outcome and REML setting from the saved model.

### Normalization

The initial draft's common floor derived from fifth percentiles did not match the manuscript. The current helper supports separate feature floors and the notebook uses the tenth percentile. The percentile must be calculated on one absolute OFF reference per participant and hemisphere; duplicate rows must not change the weights. Features have different units, so a shared numerical floor is inappropriate.

Exact zero denominators, missing OFF references and all-missing feature rows need an explicit policy. The current mean(..., na.rm=TRUE) permits varying numbers of components: determine whether that matches the manuscript's seven-feature definition. Source feature columns may already have been sign-inverted by an earlier pipeline; the input contract must identify whether supplied values are original physical measurements or direction-aligned values to prevent double inversion.

### Repeated observations and validation

Keep both individual BT03 repeats for reliability and a documented averaged table for analyses using one condition observation. Record whether trial order was averaged for repeated trials. Do not silently infer testing sequence from a numeric visit field unless visit semantics and both hemispheres are verified.

For imaging validation retain participant-fold assignments, random seeds, 1,000 repeated five-fold iterations where reported, and permutation definitions. Establish whether five-fold splits and permutations were grouped by participant. Record whether covariate adjustment was performed before or inside validation: full-data residualization can use held-out outcome information, so it cannot automatically be described as a fully held-out end-to-end procedure.

### Imaging settings

Preserve the manuscript's stated units provisionally; this audit has not verified a GUI unit conversion. Archive NIfTI units/provenance, Lead-DBS version or commit, mean E-field metric, exact fiber threshold, coverage threshold, and FDR implementation. Distinguish a fraction of streamlines from a cutoff relative to peak correlation: the phrase 'top 25% ... relative to the peak' does not uniquely specify an algorithm.

Verify the voxel-coverage denominator: the manuscript equates 5% with >9 conditions. That depends on the precise cohort and selected observation count and should be calculated from the actual input. Coverage by condition is not necessarily coverage by independent participant.

## Recommended archive structure

```text
README.md
renv.lock                         # generated in the final analysis environment
config/analysis_specification.R   # outcomes, contrasts, units, inclusion rules
data/README.md                    # request-access procedure and schemas
R/                               # shared validated helpers
analysis/01_cohort_and_table1.Rmd
analysis/02_cdi_derivation.Rmd
analysis/03_figure1_and_table2.Rmd
analysis/04_clinical_factors.Rmd
analysis/05_testing_order_and_language.Rmd
analysis/06_reliability_and_normalization.Rmd
analysis/07_contact_geometry.Rmd
analysis/08_imaging_outcomes.Rmd
matlab/                          # custom sweet-spot/fiber and grouped CV scripts
imaging/settings/                # run manifests, software versions, thresholds
figures/                         # editable schematics and plotting code
docs/result_to_code_map.md
run_all.R
```

This is the target organization, not a claim that all listed modules currently exist. Each statistical module should export the manuscript table or panel under a recognizable name and report its own observation and participant counts.

Use separate input schemas for participants, observations, unaveraged speech repeats, and contact coordinates. One giant frozen table is convenient for some models but cannot replace the repeat data or eligibility records. Preserve explicit observation IDs for joins and export-to-NIfTI alignment.

## Keep outside the paper workflow

Keep manual spreadsheet reconciliation, duplicate exploratory notebooks, absolute-path discovery, workspace dumps, old plots, automated backward-selection variants, and unused clustering/radar analyses outside the release. Keep the seven-component CDI derivation and its reliability tests inside it.

The manuscript presents individual speech-domain imaging as future work. The seven separate adjusted-feature imaging exports and Slicer coloring utilities therefore belong in an optional separate project unless the supplement actually reports them. Likewise, charge-plus-ID residualization is not the ID-only sensitivity specified in this manuscript.

Custom MATLAB validation scripts cannot all be excluded merely because they use Lead-DBS: they are necessary to understand participant grouping and reproduce the reported CV figures. Local absolute paths can be replaced with configurable roots and relative manifests.

## What is needed to close the audit

Obtain the supplementary document, the final code or saved model objects used for Tables 2/S1/S3/S5 and Figure 1, and the final custom MATLAB validation scripts/settings. Compare generated coefficients, sample counts, test statistics and figure source data to the reported values. No numerical reproduction has been performed in this review; the existing private CSVs have not been declared the final approved analysis inputs.

The manuscript states that extracted data are available on request and recordings are private. The public code README should reflect that exact access model rather than promise downloadable participant data. Add a Code availability statement with the actual repository/archive identifier only once it exists.
