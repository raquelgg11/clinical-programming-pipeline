# QC Log

Method: compared my ADSL/ADAE with the published `pharmaverseadam` datasets
using `diffdf` on common variables (see `programs/05_qc.R`).
Raw output: `qc/diffdf_adsl.txt`, `qc/diffdf_adae.txt`.

| # | Dataset | Variable | Finding | Cause | Resolution |
|---|---|---|---|---|---|
| 1 | ADSL | (fill in) | (what diffdf reported) | (why it differs) | (fixed / accepted + reason) |
| 2 | ADAE | (fill in) | | | |

## Notes
- Differences are expected because my derivations are simplified
  (e.g. no time imputation, simpler population flags).
- Write the honest finding for every difference, even small ones.
