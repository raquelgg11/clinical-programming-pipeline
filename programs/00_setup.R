# Program: 00_setup.R
# Purpose: Install required packages (run once)
# Input:   none
# Output:  none
# Author / Date: <your name> / <date>

pkgs <- c("admiral", "pharmaversesdtm", "pharmaverseadam",
          "dplyr", "stringr", "tidyr", "gtsummary", "gt",
          "diffdf", "haven")

to_install <- setdiff(pkgs, rownames(installed.packages()))
if (length(to_install) > 0) install.packages(to_install)

for (d in c("adam", "outputs", "qc")) dir.create(d, showWarnings = FALSE)
message("Setup done.")
