# Program: 01_adsl.R
# Purpose: Create ADSL (Subject-Level Analysis Dataset), one row per subject
# Input:   pharmaversesdtm::dm, ex, ds
# Output:  adam/adsl.rds, adam/adsl.xpt
# Spec:    spec/adsl_adae_spec.md
# Author / Date: <your name> / <date>
# Change history: v1 initial version

library(admiral)
library(dplyr)
library(stringr)

# ---- 1. Read SDTM inputs ----------------------------------------------------
# SDTM stores empty values as "" ; ADaM uses NA, so we convert them.
dm <- convert_blanks_to_na(pharmaversesdtm::dm)
ex <- convert_blanks_to_na(pharmaversesdtm::ex)
ds <- convert_blanks_to_na(pharmaversesdtm::ds)

# ---- 2. Start from DM (demographics) ----------------------------------------
adsl <- dm %>% select(-DOMAIN)

# ---- 3. Planned / actual treatment ------------------------------------------
adsl <- adsl %>%
  mutate(
    TRT01P = ARM,     # planned treatment
    TRT01A = ACTARM   # actual treatment received
  )

# ---- 4. Treatment start / end dates from EX (exposure) ----------------------
# Convert the text dates (ISO 8601) in EX into real R dates
ex_ext <- ex %>%
  derive_vars_dt(dtc = EXSTDTC, new_vars_prefix = "EXST") %>%
  derive_vars_dt(dtc = EXENDTC, new_vars_prefix = "EXEN")

adsl <- adsl %>%
  # First valid dose -> TRTSDT
  derive_vars_merged(
    dataset_add = ex_ext,
    filter_add = (EXDOSE > 0 | (EXDOSE == 0 & str_detect(EXTRT, "PLACEBO"))) &
      !is.na(EXSTDT),
    new_vars = exprs(TRTSDT = EXSTDT),
    order = exprs(EXSTDT, EXSEQ),
    mode = "first",
    by_vars = exprs(STUDYID, USUBJID)
  ) %>%
  # Last valid dose -> TRTEDT
  derive_vars_merged(
    dataset_add = ex_ext,
    filter_add = (EXDOSE > 0 | (EXDOSE == 0 & str_detect(EXTRT, "PLACEBO"))) &
      !is.na(EXENDT),
    new_vars = exprs(TRTEDT = EXENDT),
    order = exprs(EXENDT, EXSEQ),
    mode = "last",
    by_vars = exprs(STUDYID, USUBJID)
  ) %>%
  # Treatment duration in days (end - start + 1)
  derive_vars_duration(
    new_var = TRTDURD,
    start_date = TRTSDT,
    end_date = TRTEDT
  )

# ---- 5. Population flags -----------------------------------------------------
adsl <- adsl %>%
  mutate(
    # Safety population: received at least one valid dose
    SAFFL = if_else(!is.na(TRTSDT), "Y", "N"),
    # Intent-to-treat: randomised (not a screen failure)
    ITTFL = if_else(!is.na(ARM) & ARM != "Screen Failure", "Y", "N")
  )

# ---- 6. Age group -------------------------------------------------------------
# Age group (aligned with the reference ADSL)
adsl <- adsl %>%
  mutate(
    AGEGR1 = case_when(
      AGE < 18  ~ "<18",
      AGE <= 64 ~ "18-64",
      AGE > 64  ~ ">64",
      TRUE      ~ NA_character_
    )
  )

# ---- 7. End of study status from DS (disposition) ---------------------------
ds_ext <- ds %>%
  derive_vars_dt(dtc = DSSTDTC, new_vars_prefix = "DSST")

# End of study status: group the disposition term into 3 categories
adsl <- adsl %>%
  derive_vars_merged(
    dataset_add = ds_ext,
    filter_add = DSCAT == "DISPOSITION EVENT" & DSDECOD != "SCREEN FAILURE",
    new_vars = exprs(EOSDT = DSSTDT, DSDECOD),
    order = exprs(DSSTDT, DSSEQ),
    mode = "last",
    by_vars = exprs(STUDYID, USUBJID)
  ) %>%
  mutate(
    EOSSTT = case_when(
      DSDECOD == "COMPLETED"        ~ "COMPLETED",
      !is.na(DSDECOD)               ~ "DISCONTINUED",
      SAFFL == "Y"                  ~ "ONGOING",
      TRUE                          ~ NA_character_
    )
  ) %>%
  select(-DSDECOD)

# ---- 8. Sanity checks (print to console) ------------------------------------
stopifnot(!anyDuplicated(adsl$USUBJID))   # one row per subject
print(count(adsl, TRT01A, SAFFL))

# ---- 9. Save -------------------------------------------------------------------
saveRDS(adsl, "adam/adsl.rds")
haven::write_xpt(adsl, "adam/adsl.xpt")
message("ADSL created: ", nrow(adsl), " subjects.")
