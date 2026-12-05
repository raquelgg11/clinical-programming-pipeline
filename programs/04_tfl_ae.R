# Program: 04_tfl_ae.R
# Purpose: Table 14.3.1 - TEAEs by SOC and PT; Listing 16.2.1 - Serious AEs
# Input:   adam/adsl.rds, adam/adae.rds
# Output:  outputs/t_ae_soc_pt.html, outputs/l_sae.html
# Author / Date: <your name> / <date>

library(dplyr)
library(tidyr)
library(gt)

adsl <- readRDS("adam/adsl.rds") %>% filter(SAFFL == "Y")
adae <- readRDS("adam/adae.rds") %>% filter(SAFFL == "Y")

# ---- Denominators: subjects per arm in the safety population -----------------
n_arm <- adsl %>%
  count(TRT01A, name = "N") %>%
  mutate(col = paste0(TRT01A, " (N=", N, ")"))

teae <- adae %>% filter(TRTEMFL == "Y")

# ---- Counts: a subject is counted once per row, even with several events -----
any_row <- teae %>%
  distinct(USUBJID, TRT01A) %>%
  count(TRT01A) %>%
  mutate(AEBODSYS = "ANY TEAE", AEDECOD = NA_character_, level = 0L)

soc_row <- teae %>%
  distinct(USUBJID, TRT01A, AEBODSYS) %>%
  count(AEBODSYS, TRT01A) %>%
  mutate(AEDECOD = NA_character_, level = 1L)

pt_row <- teae %>%
  distinct(USUBJID, TRT01A, AEBODSYS, AEDECOD) %>%
  count(AEBODSYS, AEDECOD, TRT01A) %>%
  mutate(level = 2L)

soc_total <- soc_row %>%
  group_by(AEBODSYS) %>%
  summarise(soc_tot = sum(n), .groups = "drop")

res <- bind_rows(any_row, soc_row, pt_row) %>%
  left_join(n_arm, by = "TRT01A") %>%
  left_join(soc_total, by = "AEBODSYS") %>%
  mutate(
    soc_tot = if_else(level == 0L, Inf, soc_tot),
    txt = sprintf("%d (%.1f%%)", n, 100 * n / N),
    label = case_when(
      level == 2L ~ paste0("    ", AEDECOD),
      TRUE        ~ AEBODSYS
    )
  ) %>%
  group_by(AEBODSYS, AEDECOD, level) %>%
  mutate(row_tot = sum(n)) %>%
  ungroup()

wide <- res %>%
  select(label, AEBODSYS, level, soc_tot, row_tot, col, txt) %>%
  pivot_wider(names_from = col, values_from = txt, values_fill = "0") %>%
  arrange(desc(soc_tot), AEBODSYS, level, desc(row_tot)) %>%
  select(label, all_of(n_arm$col))

t_ae <- gt(wide) %>%
  cols_label(label = "System Organ Class / Preferred Term") %>%
  tab_header(
    title = "Table 14.3.1",
    subtitle = "Treatment-Emergent Adverse Events by SOC and PT - Safety Population"
  ) %>%
  tab_source_note("Source: ADAE, ADSL. n (%) = subjects with at least one event; denominator = subjects in the safety population per arm.") %>%
  tab_style(
    style = cell_text(weight = "bold"),
    locations = cells_body(rows = !startsWith(wide$label, " "))
  )

gtsave(t_ae, "outputs/t_ae_soc_pt.html")

# ---- Listing of serious AEs ---------------------------------------------------
sae <- adae %>%
  filter(AESER == "Y") %>%
  arrange(USUBJID, ASTDT) %>%
  select(USUBJID, TRT01A, AEBODSYS, AEDECOD, AESEV, AEREL, ASTDT, AENDT, AEOUT)

l_sae <- gt(sae) %>%
  cols_label(
    USUBJID = "Subject", TRT01A = "Treatment", AEBODSYS = "SOC",
    AEDECOD = "Preferred Term", AESEV = "Severity", AEREL = "Related?",
    ASTDT = "Start", AENDT = "End", AEOUT = "Outcome"
  ) %>%
  tab_header(
    title = "Listing 16.2.1",
    subtitle = "Serious Adverse Events - Safety Population"
  ) %>%
  tab_source_note("Source: ADAE")

gtsave(l_sae, "outputs/l_sae.html")

# ---- Short excerpt for the README (first 15 rows only) ------------------------
wide_short <- head(wide, 15)

t_ae_short <- gt(wide_short) %>%
  cols_label(label = "System Organ Class / Preferred Term") %>%
  tab_header(
    title = "Table 14.3.1 (excerpt)",
    subtitle = "Treatment-Emergent Adverse Events by SOC and PT - Safety Population"
  ) %>%
  tab_source_note("Excerpt: first 15 rows. Full table in outputs/t_ae_soc_pt.html. Source: ADAE, ADSL.") %>%
  tab_style(
    style = cell_text(weight = "bold"),
    locations = cells_body(rows = !startsWith(wide_short$label, " "))
  )

dir.create("docs", showWarnings = FALSE)
gtsave(t_ae_short, "outputs/t_ae_excerpt.html")
message("AE table and SAE listing saved.")
