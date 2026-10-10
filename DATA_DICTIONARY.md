# Data dictionary

The definitions below apply to the standard columns and their `figure1_` counterparts.
The prefix distinguishes historical Figure 1 values, not a different unit or new participant.
`figure1_included` is TRUE only for the observations used in Figure 1.
`figure1_row` preserves their original analysis row order; it is not a participant identifier.


## Identifiers and design

| Column | Definition |
|---|---|
| subject_id | Replacement participant code P001–P025; consistent across all analysis views |
| side | Stimulated hemisphere, LEFT or RIGHT |
| condition | ZERO: OFF reference; CHRONIC: chronic stimulation; BIL: bilateral condition; BT09/BT06/BT03: 0.9/0.6/0.3 mA below speech-impairment threshold; OT: threshold; AT03/AT06/AT09: 0.3/0.6/0.9 mA above threshold |
| testing_sequence | LEFT_FIRST or RIGHT_FIRST; blank when unavailable |
| visit | Recorded hemisphere-assessment visit/sequence indicator |
| order | Recorded within-session assessment order |

## Clinical and stimulation variables

| Column | Definition |
|---|---|
| gender | Recorded sex category, F or M |
| age | Age, years |
| language | Assessment language, DE (German) or FR (French) |
| onset_age | Age at disease onset, years |
| disease_duration | Disease duration, years |
| days_since_surgery | Time since DBS surgery, days; Table 1 months = days / 30 |
| ledd | Levodopa-equivalent daily dose |
| ledd_ago | Dopamine-agonist component of levodopa-equivalent daily dose |
| mdsupdrsIII | MDS-UPDRS part III score |
| moca | Montreal Cognitive Assessment score |
| time_since_last_dose | Recorded elapsed time since last medication dose, minutes; retained for the original model |
| time_since_last_dose_hours | Participant-level demographic source medication interval divided by 60, for Table 1 |
| lead_type | DIR: directional; NON_DIR: non-directional, from the clinical stimulation source |
| handedness | LEFT or RIGHT, transcribed from submitted Supplementary Table S4 |
| most_affect_side | Clinically most affected body side |
| chr_amp | Chronic amplitude matched to participant and hemisphere, mA |
| chr_wid | Chronic pulse width, microseconds |
| chr_freq | Chronic stimulation frequency, Hz |
| contralateral_chargeperpulse | Contralateral amplitude × pulse width; mA × microseconds (numerically nC) |
| subsp | Original subjective speech-rating value; source scale retained |

## Acoustic features and CDI

The master table retains raw acoustic-feature directions. Measurement scales are
retained from the source extraction; do not infer or convert acoustic units from
column names alone.

| Column | Feature |
|---|---|
| ArticulationRate.text. | Articulation rate during reading |
| HNR.phonationA. | Harmonics-to-noise ratio during sustained phonation |
| LTAS_skew_read | Long-term average spectrum skewness during reading |
| MPT.phonationA. | Maximum phonation time |
| stdF0.text. | Fundamental-frequency variability during reading |
| Int_std_read | Intensity variability during reading |
| VOT.ddk. | Voice onset time during diadochokinesis |
| globalscore | Unadjusted OFF-normalized Composite Dysarthria Index, percent |

For each participant and hemisphere, the ZERO observation supplies the reference.
Articulation rate, HNR, MPT, stdF0 and intensity variability are multiplied by −1
before normalization. Each component is `100 * (feature - OFF) / abs(OFF)`.
The CDI averages available normalized components. Positive values indicate worsening
and negative values improvement under this direction convention. The workflow checks
that this calculation reproduces the stored unadjusted CDI.

## Repeated measurements and contacts

`repeat_<feature>_BT03_1` and `repeat_<feature>_BT03_2` contain separate raw
measurements, populated only on BT03 rows. The seven repeatability features are
`HNR.phonationA.`, `VOT.ddk.`, `MPT.phonationA.`, `stdF0.text.`, `stdPWR.text.`,
`ArticulationRate.text.` and `LTAS_skew_read`. Source units and directions are
unchanged. In particular, repeatability uses `stdPWR.text.` whereas CDI uses
`Int_std_read`; these are distinct source columns.

`contact_X`, `contact_Y`, `contact_Z` are active-contact MNI coordinates in mm,
repeated across conditions for each participant and hemisphere. There are 48 eligible
contacts (24 per hemisphere): 23 participants contributed both leads and two
contributed one eligible lead each. The non-included leads are not missing-data
cases and are not imputed. Only bilateral participants enter the paired test.
An additional participant present in the historical coordinate export is outside
the clinical cohort and is excluded, as confirmed by the study author.
Distance is Euclidean distance to the
original script's reference: left (−12.6, −15.0, −7.1), right (12.6, −15.0, −7.1) mm.

## Additional Figure 1 fields

| Column | Definition |
|---|---|
| subsp_norm | Original saved OFF-normalized subjective speech score, percent; upstream normalization is not reconstructed by the shared workflow |
| cleaned_globalscore_agegendlangddchargemoca | Saved conditional residual of the adjustment model below |

```r
globalscore ~ age + gender + language + disease_duration +
  contralateral_chargeperpulse + moca + (1 | subject_id)
```

Fit separately for experimental and chronic observations. The chronic fit has a
singular random-effects structure; this is recorded, not suppressed. The analysis
refits both models and verifies residuals against the saved scores. The figures label
these residuals adjusted CDI (%); they retain percentage-point units but are not a
new percentage normalization. The numerical model tables use unadjusted `globalscore`
where specified in the analysis code.
