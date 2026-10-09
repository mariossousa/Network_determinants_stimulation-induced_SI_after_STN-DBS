# Frozen analysis data

The publication workflow expects one de-identified CSV:

`data/re_speech_analysis.csv`

One row represents one participant, stimulated hemisphere, and condition observation after prespecified averaging of repeated `BT03` trials. Do not include names, dates of birth, surgery dates, free text, or local file paths.

## Required columns for the primary analysis

| Column | Meaning |
|---|---|
| `subject_id` | Study-specific pseudonymous participant identifier |
| `side` | Stimulated hemisphere: `LEFT` or `RIGHT` |
| `condition` | `BT09`, `BT06`, `BT03`, `OT`, `AT03`, `AT06`, `AT09`, or `CHRONIC` |
| `globalscore` | Unadjusted Composite Dysarthria Index (CDI), in percent |
| `gender` | Prespecified demographic category |
| `age` | Age in years |
| `language` | Speech-assessment language |
| `disease_duration` | Disease duration in years |
| `time_since_surgery` | Time since DBS surgery |
| `ledd` | Levodopa-equivalent daily dose |
| `order` | Within-session trial order |
| `visit` | Hemisphere assessment visit/sequence indicator |
| `chr_amp` | Chronic stimulation amplitude from the clinical extended dataset, matched by participant and hemisphere |
| `contralateral_chargeperpulse` | Contralateral charge per pulse |
| `most_affect_side` | Clinically most affected body side |

## Required for the testing-order sensitivity analysis

Prefer a directly verified column named `testing_sequence`, with values `LEFT_FIRST` and `RIGHT_FIRST`. If it is absent, the code derives it from the earliest `visit` value within each participant and hemisphere and stops when the order is ambiguous.

## Required for CDI normalization sensitivity

The seven raw speech features must retain these exact column names:

- `ArticulationRate.text.`
- `HNR.phonationA.`
- `LTAS_skew_read`
- `MPT.phonationA.`
- `stdF0.text.`
- `Int_std_read`
- `VOT.ddk.`

The `ZERO` observations used as hemisphere-specific OFF references must be included for this sensitivity analysis. They are excluded automatically from the experimental models.

## Optional imaging covariates

`moca` is required only for the fully adjusted imaging outcome. Individual normalized CDI feature columns are created by the analysis code; they do not need to be supplied.

## Quality-control requirements before freezing

- Verify one unique observation per participant × hemisphere × condition after repeat averaging.
- Verify `chr_amp` against `ar1_side`/`ar1_amplitude_actual` and `ar2_side`/`ar2_amplitude_actual` in the clinical extended dataset.
- Resolve missing or conflicting `order` and `visit` values against source records; do not infer them from outcome values.
- Confirm all numeric units and factor labels.
- Confirm that the shared file is allowed under the ethics and consent framework.

