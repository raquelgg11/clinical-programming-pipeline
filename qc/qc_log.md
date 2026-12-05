# QC Log

**Method:** independent comparison of my ADSL/ADAE against the published
`pharmaverseadam` datasets using `diffdf` on common variables
(see `programs/05_qc.R`). Raw output: `qc/diffdf_adsl.txt`, `qc/diffdf_adae.txt`.

## Round 1 - ADSL (36 common variables, 306 subjects)

34 variables matched exactly, including TRTSDT, TRTEDT, TRTDURD, SAFFL and ITTFL.
Differences found in 2 variables:

| # | Variable | Finding | Cause | Resolution |
|---|---|---|---|---|
| 1 | AGEGR1 | 306/306 records differ (mine `<65`/`>=65`, reference `18-64`/`>64`) | Different category labels and cut-offs; subjects fall in the same groups | Aligned categories with reference (`<18`, `18-64`, `>64`) |
| 2 | EOSSTT | 144/306 records differ (mine = raw term, e.g. `ADVERSE EVENT`; reference = `DISCONTINUED`) | I copied the raw disposition term; reference groups it into COMPLETED / DISCONTINUED / ONGOING | Added the 3-category grouping |

## Round 2 - ADSL after fixes 1 and 2

| # | Variable | Finding | Cause | Resolution |
|---|---|---|---|---|
| 3 | EOSSTT | 52/306 differ (mine = `ONGOING`, reference = NA) | The 52 subjects are screen failures (SAFFL = "N"): never treated, no end-of-study record. My rule gave ONGOING to everyone without a disposition event. Confirmed with `count(TRT01A, SAFFL)` | ONGOING restricted to treated subjects (SAFFL = "Y"), NA otherwise |

## Round 3 - ADSL after fix 3

- Result: no differences found on the 36 common variables.

## ADAE

- Result: no differences found on the common variables (keys: USUBJID, AESEQ).
- Note: ADAE derivations (ASTDT, AENDT, ASTDY, AENDY, TRTEMFL) matched the reference
  on the first run, so no corrections were needed.

## Notes
- Differences were expected because my derivations are simplified.
- Finding 3 shows that values can look plausible and still be logically wrong;
  comparing against an independent reference made it visible.
