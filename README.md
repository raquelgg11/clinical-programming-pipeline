# Clinical Programming Mini-Pipeline (R / pharmaverse)

A small end-to-end example of the work of a clinical Statistical Programmer:
**SDTM -> ADaM -> TFLs -> QC**, using CDISC standards and the open-source
[pharmaverse](https://pharmaverse.org/).

## What it does

| Step | Program | Output |
|---|---|---|
| ADSL (subject-level dataset) | `programs/01_adsl.R` | `adam/adsl.rds/.xpt` |
| ADAE (adverse events dataset) | `programs/02_adae.R` | `adam/adae.rds/.xpt` |
| Demographics table | `programs/03_tfl_demog.R` | `outputs/t_demog.html` |
| TEAE by SOC/PT table + SAE listing | `programs/04_tfl_ae.R` | `outputs/t_ae_soc_pt.html`, `outputs/l_sae.html` |
| QC vs published ADaM | `programs/05_qc.R` | `qc/diffdf_*.txt`, `qc/qc_log.md` |

The derivations are documented **before** coding in `spec/adsl_adae_spec.md`.

## How to run

From the project root folder in R:

```r
source("programs/run_all.R")
```

## Data and standards

- Input: SDTM example datasets from the `pharmaversesdtm` package (CDISC pilot-style data).
- Standards: CDISC SDTM and ADaM (ADSL, OCCDS structure for ADAE).
- Packages: admiral, dplyr, gtsummary, gt, diffdf, haven.

## Good practices shown

- Spec-first workflow with variable-level traceability to SDTM
- Standard program headers (purpose, inputs, outputs, author, history)
- Independent QC against reference datasets with a documented log
- Output footnotes with source dataset and population

## Limitations (honest notes)

- SDTM was provided, not built from raw data.
- R instead of SAS; no Pinnacle 21 validation or Define-XML.
- Derivations are simplified compared with the published ADaM.

## Lessons learned / next steps

- (Write here what was hard and what you learned.)
- Next: build SDTM from raw data, repeat ADSL in SAS (SAS OnDemand for Academics),
  validate with Pinnacle 21, add a time-to-event or lab dataset.
