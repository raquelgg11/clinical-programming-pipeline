# Mini Specification: ADSL and ADAE

Source SDTM: `pharmaversesdtm` (DM, EX, DS, AE). Standards: CDISC SDTM / ADaM.

## ADSL (one record per subject)

| Variable | Label | Source | Derivation |
|---|---|---|---|
| STUDYID, USUBJID, SUBJID, SITEID | Identifiers | DM | Copied from DM |
| AGE, AGEU, SEX, RACE, ETHNIC, COUNTRY | Demographics | DM | Copied from DM |
| ARM, ACTARM | Planned / actual arm | DM | Copied from DM |
| TRT01P | Planned Treatment | DM.ARM | = ARM |
| TRT01A | Actual Treatment | DM.ACTARM | = ACTARM |
| TRTSDT | Treatment Start Date | EX.EXSTDTC | Date of first valid dose (EXDOSE > 0, or EXDOSE = 0 with placebo) |
| TRTEDT | Treatment End Date | EX.EXENDTC | Date of last valid dose |
| TRTDURD | Treatment Duration (days) | derived | TRTEDT - TRTSDT + 1 |
| SAFFL | Safety Population Flag | derived | "Y" if TRTSDT is not missing, else "N" |
| ITTFL | Intent-to-Treat Flag | DM.ARM | "Y" if randomised (ARM not Screen Failure) |
| AGEGR1 | Age Group | DM.AGE | "<65" if AGE < 65; ">=65" if AGE >= 65 |
| EOSDT | End of Study Date | DS.DSSTDTC | Start date of the disposition event |
| EOSSTT | End of Study Status | DS.DSDECOD | Standardised disposition term (excluding screen failure) |

## ADAE (one record per adverse event)

| Variable | Label | Source | Derivation |
|---|---|---|---|
| All AE variables | | AE | Copied from SDTM AE |
| TRTSDT, TRTEDT, TRT01A, TRT01P, SAFFL, AGE, SEX | Subject-level | ADSL | Merged by STUDYID, USUBJID |
| ASTDT | Analysis Start Date | AE.AESTDTC | ISO date; partial dates imputed to first day, not before TRTSDT |
| AENDT | Analysis End Date | AE.AEENDTC | ISO date; partial dates imputed to last day |
| ASTDY, AENDY | Analysis Study Day | derived | Days relative to TRTSDT (no day 0) |
| TRTEMFL | Treatment-Emergent Flag | derived | "Y" if ASTDT >= TRTSDT and ASTDT <= TRTEDT + 30 days |

## Outputs

| Output | Population | Source |
|---|---|---|
| Table 14.1.1 Demographics | Safety (SAFFL = "Y") | ADSL |
| Table 14.3.1 TEAEs by SOC / PT | Safety | ADAE, ADSL |
| Listing 16.2.1 Serious AEs (AESER = "Y") | Safety | ADAE |
