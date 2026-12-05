# Program: 03_tfl_demog.R
# Purpose: Table 14.1.1 - Demographics, Safety Population
# Input:   adam/adsl.rds
# Output:  outputs/t_demog.html
# Author / Date: <your name> / <date>

library(dplyr)
library(gtsummary)
library(gt)

adsl <- readRDS("adam/adsl.rds") %>%
  filter(SAFFL == "Y")

tbl <- adsl %>%
  select(TRT01A, AGE, AGEGR1, SEX, RACE) %>%
  tbl_summary(
    by = TRT01A,
    type = list(AGE ~ "continuous2"),
    statistic = list(
      AGE ~ c("{mean} ({sd})", "{median} ({min}, {max})"),
      all_categorical() ~ "{n} ({p}%)"
    ),
    digits = list(AGE ~ 1),
    label = list(AGE ~ "Age (years)", AGEGR1 ~ "Age group",
                 SEX ~ "Sex", RACE ~ "Race")
  ) %>%
  add_overall() %>%
  modify_header(label ~ "**Characteristic**")

out <- as_gt(tbl) %>%
  tab_header(
    title = "Table 14.1.1",
    subtitle = "Demographic and Baseline Characteristics - Safety Population"
  ) %>%
  tab_source_note("Source: ADSL. Percentages are based on the number of subjects in each column.")

gtsave(out, "outputs/t_demog.html")
message("Demographics table saved.")
