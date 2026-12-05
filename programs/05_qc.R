# Program: 05_qc.R
# Purpose: QC - compare my ADSL/ADAE against the published pharmaverseadam
#          datasets on their common variables, and save the differences.
# Input:   adam/adsl.rds, adam/adae.rds, pharmaverseadam::adsl, adae
# Output:  qc/diffdf_adsl.txt, qc/diffdf_adae.txt
# Author / Date: <your name> / <date>
#
# NOTE: differences are EXPECTED (my version is simplified). The goal is to
# investigate each one and document it in qc/qc_log.md.

library(dplyr)
library(diffdf)

# Remove labels/attributes so that only the values are compared
strip <- function(df) {
  df <- as.data.frame(df)
  df[] <- lapply(df, function(x) { attributes(x) <- NULL; x })
  df
}

compare_ds <- function(mine, ref, keys, outfile) {
  common <- intersect(names(mine), names(ref))
  cat("Common variables:", length(common), "\n")
  res <- tryCatch(
    diffdf(strip(mine[common]), strip(ref[common]), keys = keys,
           suppress_warnings = TRUE),
    error = function(e) { message("diffdf failed: ", conditionMessage(e)); NULL }
  )
  if (!is.null(res)) {
    print(res)
    capture.output(print(res), file = outfile)
  }
  invisible(res)
}

# ---- ADSL ---------------------------------------------------------------------
compare_ds(readRDS("adam/adsl.rds"), pharmaverseadam::adsl,
           keys = "USUBJID", outfile = "qc/diffdf_adsl.txt")

# ---- ADAE ---------------------------------------------------------------------
compare_ds(readRDS("adam/adae.rds"), pharmaverseadam::adae,
           keys = c("USUBJID", "AESEQ"), outfile = "qc/diffdf_adae.txt")

message("QC done. Now document each difference in qc/qc_log.md")
