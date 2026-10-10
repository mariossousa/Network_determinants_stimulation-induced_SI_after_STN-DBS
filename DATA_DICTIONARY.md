# Data dictionary

One row per participant, hemisphere and condition. Definitions also apply to
`figure1_` columns, which retain the original Figure 1 data. `figure1_included`
selects those observations; `figure1_row` records their original row order.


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

Acoustic features retain their source scales and directions. Measurement units
not specified in the source are not inferred from variable names.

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
contributed one eligible lead each. Only bilateral participants enter the paired
test. The participant outside the clinical cohort is excluded.
Distance is Euclidean distance to the
original script's reference: left (−12.6, −15.0, −7.1), right (12.6, −15.0, −7.1) mm.
The original active-contact images were produced in MATLAB. The R Markdown exports
coordinate tables and distance statistics, not replacement contact images.

## Additional Figure 1 fields

| Column | Definition |
|---|---|
| subsp_norm | Original saved OFF-normalized subjective speech score, percent; upstream normalization is not reconstructed by the shared workflow |
| cleaned_globalscore_agegendlangddchargemoca | Saved conditional residual of the adjustment model below |

```r
globalscore ~ age + gender + language + disease_duration +
  contralateral_chargeperpulse + moca + (1 | subject_id)
```

Models are fitted separately for experimental and chronic observations; the chronic
fit is singular. Recomputed residuals are checked against saved scores. Adjusted CDI
retains percentage-point units, not a new percentage normalization. Model tables
use unadjusted `globalscore` where specified.
