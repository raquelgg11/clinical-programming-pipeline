# Clinical Programming Mini-Pipeline (R / pharmaverse)

A small end-to-end example of the work of a clinical Statistical Programmer:
**SDTM → ADaM → TFLs → QC**, built in R with the open-source
[pharmaverse](https://pharmaverse.org/) and following CDISC standards.

## Overview

Starting from SDTM datasets (DM, EX, DS, AE), the pipeline:

1. Documents the derivations in a specification **before** coding
2. Builds two ADaM datasets: **ADSL** (subject-level) and **ADAE** (adverse events)
3. Produces three outputs: a demographics table, a TEAE table by SOC/PT,
   and a listing of serious adverse events
4. Performs QC by comparing my datasets against the published ones

## Example outputs

**Demographics (Safety population)**

![Demographics table](docs/t_demog.png)

**TEAEs by SOC and PT (excerpt; full table in `outputs/`)**

![TEAE table](docs/t_ae_excerpt.png)

**Serious adverse events listing**gi

![SAE listing](docs/l_sae.png)

## Project structure

| Step | Program | Output |
|---|---|---|
| Spec | `spec/adsl_adae_spec.md` | Variable-level derivation rules |
| ADSL | `programs/01_adsl.R` | `adam/adsl.rds`, `adam/adsl.xpt` |
| ADAE | `programs/02_adae.R` | `adam/adae.rds`, `adam/adae.xpt` |
| Demographics table | `programs/03_tfl_demog.R` | `outputs/t_demog.html` |
| TEAE by SOC/PT + SAE listing | `programs/04_tfl_ae.R` | `outputs/t_ae_soc_pt.html`, `outputs/l_sae.html` |
| QC | `programs/05_qc.R` | `qc/diffdf_*.txt`, `qc/qc_log.md` |

## How to run

From the project root folder in R:

```r
source("programs/run_all.R")
```

## Data and standards

- **Input:** SDTM example data from the `pharmaversesdtm` package
  (based on the CDISC pilot study)
- **Standards:** CDISC SDTM and ADaM (ADSL; OCCDS structure for ADAE)
- **Packages:** admiral, dplyr, tidyr, gtsummary, gt, diffdf, haven

## Quality control

I compared my ADSL and ADAE with the published `pharmaverseadam` datasets using
`diffdf` on all common variables. The process took three rounds for ADSL:

1. Two differences found (`AGEGR1`, `EOSSTT`): different category definitions
2. After aligning them, 52 records still differed in `EOSSTT`
3. Cause: screen failures (never treated) were wrongly labelled "ONGOING";
   fixed so that "ONGOING" only applies to treated subjects

Final result: no differences in ADSL or ADAE on the common variables.
Full details in [`qc/qc_log.md`](qc/qc_log.md).

## Good practices demonstrated

- Spec-first workflow, with each variable traced to its SDTM source
- Standard program headers (purpose, inputs, outputs, author, history)
- Independent QC against a reference, with a documented log
- Footnotes on every output stating the source dataset and population
- Version control with step-by-step commits

## Limitations

- SDTM was provided; I did not build it from raw data
- R instead of SAS, and no Pinnacle 21 validation or Define-XML
- Derivations are simplified compared with the published ADaM
- QC covered only the variables present in both my datasets and the reference

## Lessons learned

- **Defaults matter:** `derive_var_trtemfl()` expects datetime variables
  (`AENDTM`) by default; I had to tell it to use my date variables.
- **Categories come from the SAP:** my age groups were valid but did not match
  the reference; in practice the analysis plan defines them.
- **Plausible is not correct:** giving "ONGOING" to screen failures looked
  reasonable but was logically wrong. Only comparing against an independent
  source exposed it.

## Next steps

- Build SDTM domains from raw data
- Repeat ADSL in SAS (SAS OnDemand for Academics)
- Validate datasets with Pinnacle 21 and create Define-XML
- Add a laboratory (BDS) or time-to-event dataset

## Author

<Raquel García> 