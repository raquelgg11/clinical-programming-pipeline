# Program: 02_adae.R
# Purpose: Create ADAE (Adverse Events Analysis Dataset)
# Input:   pharmaversesdtm::ae, adam/adsl.rds
# Output:  adam/adae.rds, adam/adae.xpt
# Spec:    spec/adsl_adae_spec.md
# Author / Date: <your name> / <date>
# Change history: v1 initial version

library(admiral)
library(dplyr)

# ---- 1. Read inputs ---------------------------------------------------------
ae   <- convert_blanks_to_na(pharmaversesdtm::ae)
adsl <- readRDS("adam/adsl.rds")

# ---- 2. Bring subject-level variables from ADSL -----------------------------
adsl_vars <- exprs(TRTSDT, TRTEDT, TRT01A, TRT01P, SAFFL, AGE, SEX)

adae <- ae %>%
  derive_vars_merged(
    dataset_add = adsl,
    new_vars = adsl_vars,
    by_vars = exprs(STUDYID, USUBJID)
  )

# ---- 3. Analysis start / end dates ------------------------------------------
# Partial dates are imputed: start -> first day, end -> last day.
# Start date is never allowed before treatment start when only month is known.
adae <- adae %>%
  derive_vars_dt(
    new_vars_prefix = "AST",
    dtc = AESTDTC,
    highest_imputation = "M",
    date_imputation = "first",
    min_dates = exprs(TRTSDT)
  ) %>%
  derive_vars_dt(
    new_vars_prefix = "AEN",
    dtc = AEENDTC,
    highest_imputation = "M",
    date_imputation = "last"
  )

# ---- 4. Study days relative to first dose ------------------------------------
adae <- adae %>%
  derive_vars_dy(
    reference_date = TRTSDT,
    source_vars = exprs(ASTDT, AENDT)
  )

# ---- 5. Treatment-emergent flag (TEAE) --------------------------------------
# TEAE = starts on/after first dose and up to 30 days after last dose
adae <- adae %>%
  derive_var_trtemfl(
    new_var = TRTEMFL,
    start_date = ASTDT,
    end_date = AENDT,
    trt_start_date = TRTSDT,
    trt_end_date = TRTEDT,
    end_window = 30
  )

# ---- 6. Sanity checks -------------------------------------------------------
print(count(adae, TRT01A, TRTEMFL))

# ---- 7. Save -----------------------------------------------------------------
saveRDS(adae, "adam/adae.rds")
haven::write_xpt(adae, "adam/adae.xpt")
message("ADAE created: ", nrow(adae), " records.")
