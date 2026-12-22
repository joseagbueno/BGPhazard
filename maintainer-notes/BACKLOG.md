# BGPhazard backlog

Status as of 2026-12-23. Layout per item: **Issue** (what and why), **Fix / decision**, **Comments**. Summary and decisions: `README.md`; details of what changed: `CHANGELOG.md` (same folder).

Legend: DONE, DECIDED (we chose not to act), OPEN (still to do), LATER (planned, own batch).

---

## A. Open, planned and parked

### A1. Gibbs sampler performance: PARKED on branch `perf_jg`
- **Issue:** the samplers are R loops with tibble/purrr work inside; `CuMRes` spent 62% of its time in `Brobdingnag` big-number arithmetic.
- **Work done:** profiled with `Rprof`, vectorised the hot spots (`CuUpdZ`, `CCuW`/`CCuUpdTheta`/`CCuUpdDelta`/`CCuUpdZ`, `CGaM`, `UpdU`, `BeUpdC`), dropped `Brobdingnag`. `CCuMRes` 3.6x, `CuMRes` 2.4x, `CGaMRes` 2x; `GaMRes`/`BeMRes` about 1.0 to 1.5x. Output identical (golden tests plus random-input comparisons); full `R CMD check` clean. Harness in `perf/` on that branch.
- **Decision:** parked, not merged. The gains are modest for typical use and the change rewrites core sampler internals, against the aim of changing as little of upstream's code as possible. Branch stays on the fork (`perf_jg`, 6f7c1d9). Since 2026-12-22 it is also out of date (see the end of A5): it would have to be redone on top of the fixes.
- **Comments:** possible later: offer it to Emilio as optional, or cherry-pick only the `Brobdingnag` removal. `BeUpdU` was left alone on purpose; further gains would need Rcpp.

### A2. Authorship and upstream: DECIDED (keep as is for now)
- **Issue:** `Author` and `Maintainer` in `DESCRIPTION` are still upstream's (Emilio Akira Morones Ishikawa). `DESCRIPTION` now has `Authors@R` (same four authors, Emilio `aut, cre`), `Version` 2.2.0 and `URL`/`BugReports` pointing to EAMI91.
- **Decision:** leave Author/Maintainer untouched (Emilio stays Maintainer; if he resubmits to CRAN with these changes that is consistent; if he does not, a formal maintainer change would be needed, with the new maintainer named in `DESCRIPTION` and approved on the CRAN side); nothing has been sent to EAMI91 yet (we push to the fork only).
- **Comments:** for the talk with Emilio use `README.md`. Version and URL/BugReports already assume he makes the next CRAN submission.

### A4. Minor notes: OPEN / not worth fixing yet
- **Vignette Cox-gamma (Weibull) example is inconsistent (ask upstream):** the simulation sets `delta = I(t > c)` and uses `t` instead of `min(t, c)`, which contradicts Table 1 in the text; with the data as generated the baseline hazard is not recovered as a flat 0.1 and `theta2` comes out near -0.4 (not 1). Correcting delta/min with `c ~ Exp(1)` leaves only about 30 events (censoring far too heavy). The text now describes what the figures show; the example itself is unchanged. Would need a redesigned simulation (e.g. milder censoring, more iterations) and Emilio's input.
- **Vignette text vs figures (done):** statements that did not match the figures (Examples 3, 4, 6, Cox-gamma) and wrong function names (`CGaPred`, `PlotTheta`) were corrected; "control observations" corrected to the 6-MP treated group.
- **"Removed 13 rows" warning** in `GaPlotDiag`/`BePlotDiag` (`U`, `PI`): harmless. The ACF of a constant chain is NaN and ggplot drops those bars. Could be silenced with `na.rm = TRUE`.
- **`CuMRes` `type.c = 1` check** (inverted compared with the other samplers): fixed on 2026-12-23, see `CHANGELOG.md` 1b.
- **`CCuMRes` "cure fraction" and other models** are only tested on simulated data with generous tolerances (0.1 to 0.15).
- **Vignette render time** (about 75 s on CI, 2.5 min locally): lower iterations or cache chunks only if it matters.
- **PDF manual:** builds and checks clean locally with TinyTeX; CI uses `--no-manual`.

### A5. Statistical review of 2026-12-22: OPEN items
What was fixed is in `CHANGELOG.md` 1b. Items below are **not fixed**. "2002" is Nieto-Barajas & Walker, "2008" is Nieto-Barajas & Yin.

**Changes estimates**

| # | Issue | Evidence | Paper | Next step |
|---|---|---|---|---|
| 1 | **`UpdPi()` keeps `PI >= 0.001`.** With the default `alpha = beta = 1e-4` this floor drives the result where there are no failures | `psych`, `type.c = 3`: S(20) is 0.22 with the floor at 1e-3, 0.40 to 0.49 at 1e-4, 0.70 at 1e-5, 0.77 at 1e-9 (Kaplan-Meier 0.81) | 2002 mentions no floor. Its Fig. 4 (same data and prior) has hazards near 0 at t = 4 to 8; the package gives about 0.06. A floor of 1e-4 looks closest to the figure | Ask which floor was used. Very low floors may mix badly (hazards stay at 0), so check that too |
| 2 | **`epsilon` update, default `type.c = 4`, all models but `BSBHaz`:** draws `Ga(a + K, b + sum(c))` | Not the full conditional. With `c_k` of mean `epsilon` it is proportional to `eps^(a-1-(K-1)) exp(-b*eps - sum(c)/eps)` (gamma models); with Poisson `c_k` it is `Ga(a + sum(c), b + K - 1)` (beta). Effect: beta (`psych`) large, mean `c` 2 to 39, hazard at t = 22 0.15 to 0.07, S(20) 0.35 to 0.46; gamma (`gehan`) small, S(20) about 0.64 either way | 2002 and 2008 have no prior on `epsilon`: 2002 fixes the mean, 2008 fixes `c_k`. It may come from the 2003 paper | Check 2003, ask the authors. If the beta update changes, also raise the limit in item 4 |
| 3 | **`BSBHaz` theta:** lower bound used as upper bound for negative covariates; with the default `theta_d` the sign never changes; no Hastings correction for asymmetric proposals (also `sample_gamma` with the default `gamma_d`, and `sample_omega` by reading) | Crash with negative covariates; a run with true theta 1 stayed at 0; `gamma` mean 0.684 against an exact 0.712 | Needs the 2007 paper | Do not rely on covariate effects until fixed |
| 4 | **Other fixed limits:** `BeUpdC()` looks at `c` only up to `u + 50`; `prob_y()` stops at 500 | By reading, same kind of problem as the `u` limit | 2002: `c_k` has no upper limit | Use `count_grid()` or similar |
| 5 | **`BSBHaz` bounds theta with the hazard from before the lambda update** | By reading, effect not measured | Needs 2007 | Recompute `cum_h` |
| 6 | **`cpo()` looks one step off for beta models** (S at the previous time, except at t = 1) | By reading | Not covered | Check against the definition |
| 7 | **Censored exactly at `tau_k` is not counted as at risk there** (`BeNM()`) | `psych`: with item 1, S(35) is 0.40 instead of 0.45 | The code matches 2002 (`r_ki = 1` if `t_i > tau_k`), so this is a question about the method, not a coding error | Ask the authors |

**Crashes and usability**
- `BSBHaz` crashes with a single time interval; `print()` never shows the predictor names (`x$theta_mat` should be `x$theta`).
- `CCuPlotDiag("Z")` fails with the default `type.c = 4`, because `Z` is not stored.
- `CCuUpdZ()` can stop with "too few positive probabilities" (underflow); normalise in log scale.
- `type.t = 3` rounds the longest time up to an integer, so times well below 1 can all fall in the first interval.
- `BSBHaz` needs a long burn-in with large `c`: about 600 iterations in an example with `c = 1000` (the default). The bivariate vignette runs only 100, and says so.

**Documentation**
- `BeMRes` help and vignette (beta Example 3) call the prior of `c_k` exponential; the code and 2002 use a Poisson.
- The vignette's Weibull formula for `h_i` repeats the factor `b t^(b-1)`, already in `h_0`.
- Beta Example 3: the curve far below Kaplan-Meier is explained by item 1; revise the text when that is settled.
- Vignettes were re-rendered on 2026-12-22 (four beta survival figures changed; stated `a_0 = b_0 = 0.01` corrected to 0.1).

**Checked against the papers and correct**
- 2002: updates of `lambda`, `u`, `pi`, and `c` given `epsilon`, for both processes; survival as the product of `1 - pi` (confirms the fix). `GaMRes` with fixed `c` = 0, 5, 10, 20 reproduces Fig. 1 closely, except the first and last intervals for small `c`.
- 2008: exposure limited to `k <= z` in every interval (eq. 12, confirms the fix); updates of `z` (eq. 14), `mu`, `z_i`, theta and delta; lambda conditional on the current `z` (`CCuMRes` fixed to do this) and `c_k = 0` for independence (`CuMRes` `type.c = 1` fixed to do this).
- **Not checked:** `CGaMRes` (2003 paper) and `BSBHaz` (2007 paper); both PDFs are missing.

**Branch `perf_jg`** predates the fixes: it still has the `u` limit of 100 and the other bugs in `CHANGELOG.md` 1b. Do not merge as is.

---

## B. Done (with the reasoning)

### B1. Tests: DONE
- **Issue:** upstream had only 4 small test files; model results were untested, so any fix could silently change numbers.
- **Fix:** regression tests for every bug (`test-regressions.R`, and `test-estimates.R` for the silent ones), conjugate-posterior checks (`GaMRes`, `BeMRes` with `type.c = 1`), coefficient recovery (Cox-gamma), cure-fraction recovery (`CuMRes`, `CCuMRes`), and fixed-seed golden fingerprints for all samplers (`GaMRes` x2, `BeMRes`, `CuMRes`, `CGaMRes`, `CCuMRes`, `BSBHaz`). 149 expectations, 0 warnings (incl. `BSBHaz` shape/observed-time checks and `test-smoke.R`).
- **Comments:** to regenerate golden values on purpose run `tests/testthat/golden/make-golden.R` and say why in the changelog.

### B2. Known bugs: DONE
- **Issues and fixes** (full detail in CHANGELOG section 1): `CGaMRes` could not finish; `Tao()` `type.t = 1` zero-length interval; single-covariate crash; `CGaPloth(new_obs)`; `CGaPlotDiag("Lambda")`; `CCuMRes` wrong scaling constants for a covariate subset; `c.r` warning when the user never passed `c.r`; "New names" messages in the `new_obs` summaries.
- **Comments:** none of these silently gave wrong estimates, except the `CCuMRes` subset scaling (wrong constants for selected columns, with a warning). The silent bugs were found later: see B10.

### B3. Modernization: DONE
- **Issue:** deprecated tidyverse/ggplot2 calls and `T`/`F` shorthand; `R CMD check --as-cran` NOTE for `class()` comparisons.
- **Fix:** replaced `guide = F`, `progress_estimated`, `cross2`/`lift`, `mutate_all`/`summarise_all`, `map_dfr`/`map_dfc`, `T`/`F`, `class(x) ==`. `map_dfc` became the internal `cbind_cols()`; outputs compared with `identical()` before and after.
- **Comments:** `RoxygenNote` replaced by `Config/roxygen2/version: 8.1.2`; Rd files regenerated in their own commit.

### B4. Vignettes: DONE
- **Issue:** static code with pre-rendered PNGs (never rebuilt), stale `.tex` files, several examples that could not run.
- **Fix:** converted to Quarto with live chunks; examples repaired; Cox-gamma notation fixed to `W_{i,k}(t, theta)` (the weight contains `exp(Z'theta)`, no lambda); reference list fixed (the 1965 *Biometrics* paper is Feigl & Zelen, plus Freireich 1963).
- **Comments:** shipped pre-rendered (`vignettes-src/render.R`); re-render before each release, which needs Quarto.

### B5. Documentation: DONE
- **Issue:** missing `@return`, broken roxygen blocks, five hand-written data Rd files, commented-out examples.
- **Fix:** all pages roxygen-generated (data sets in `R/data.R` with sources and runnable examples); package help page renamed to `BGPhazard-package`; `\donttest` examples run in `R CMD check`.
- **Comments:** `inst/CITATION` (Yin 2008 entry verified, with DOI) and `NEWS.md` added.

### B6. Data folders and data sets: DECIDED (keep both folders, keep all data sets)
- **Issue:** why `data/` and `data-raw/`?
- **Decision:** `data/` is required (R loads `.rda` from there); `data-raw/` is the standard place for the raw CSV plus the build script and is excluded from the built package, so it stays (best practice; `inst/extdata` is only for raw files users must load at runtime). The data sets stay in the package (tiny, no extra dependencies) and were not compared with public versions.
- **Done in passing:** `KIDNEY.R` uses explicit `pkg::` calls (rebuilds an identical `KIDNEY`); hidden `readr` metadata removed from `BMTKleinbook` and `crm3`.

### B7. Package polish and CI: DONE
- **Issue:** no CI, version/URL not decided, unused dependency.
- **Fix:** GitHub Actions `R-CMD-check` (Ubuntu + Windows, green); Version 2.2.0; URL/BugReports to EAMI91 (assuming he submits); `readr` dropped (`survival` stays, used in `BePloth`/`CGaPloth`); empty `_snaps/` removed.
- **Comments:** CI needed an explicit `R CMD INSTALL .` step because Quarto renders vignettes in a separate process that cannot see the package under construction.

### B8. Repo hygiene and merge: DONE
- `MD5` untracked, CRAN-only fields removed, `.gitignore`/`.Rbuildignore` fixed, README rewritten. `dev_jg` merged into `master` (fast-forward) and pushed to `fork`; work continues on `dev_jg`.

### B9. Small tests: DONE
- **Issue:** numeric checks were thin for the bivariate model and the plots.
- **Fix:** `BSBHaz` output shape, observed times kept (censored ones only move up) and same-seed reproducibility; `test-smoke.R` runs `CuPloth`, `CuPlotDiag`, `CCuPloth`, `CCuPlotDiag` and every `BSBSumm`/`BSBPlotSumm`/`BSBPlotDiag` variable (skipped on CRAN).
- **Comments:** no exact "known quantity" exists for `BSBHaz` (no closed-form posterior), so it is checked by structure and the golden values.

### B10. Bugs that silently gave wrong estimates: DONE (2026-12-22 and 23)
- **Issue:** the golden tests only show that numbers do not change, so they could not reveal numbers that were wrong from the start.
- **Fix:** nine fixes in the samplers and summaries, each with a test in `test-estimates.R` that fails on the old code (list in `CHANGELOG.md` 1b). Checked against the 2002 and 2008 papers.
- **Comments:** what is left needs the authors or the 2003 and 2007 papers, see A5.
