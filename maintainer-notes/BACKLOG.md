# BGPhazard backlog

Status as of 2026-12-09. Layout per item: **Issue** (what and why), **Fix / decision**, **Comments**. Summary and decisions: `README.md`; details of what changed: `CHANGELOG.md` (same folder).

Legend: DONE, DECIDED (we chose not to act), OPEN (still to do), LATER (planned, own batch).

---

## A. Open, planned and parked

### A1. Gibbs sampler performance: PARKED on branch `perf_jg`
- **Issue:** the samplers are R loops with tibble/purrr work inside; `CuMRes` spent 62% of its time in `Brobdingnag` big-number arithmetic.
- **Work done:** profiled with `Rprof`, vectorised the hot spots (`CuUpdZ`, `CCuW`/`CCuUpdTheta`/`CCuUpdDelta`/`CCuUpdZ`, `CGaM`, `UpdU`, `BeUpdC`), dropped `Brobdingnag`. `CCuMRes` 3.6x, `CuMRes` 2.4x, `CGaMRes` 2x; `GaMRes`/`BeMRes` about 1.0 to 1.5x. Output identical (golden tests plus random-input comparisons); full `R CMD check` clean. Harness in `perf/` on that branch.
- **Decision:** parked, not merged. The gains are modest for typical use and the change rewrites core sampler internals, against the aim of changing as little of upstream's code as possible. Branch stays on the fork (`perf_jg`, 6f7c1d9).
- **Comments:** possible later: offer it to Emilio as optional, or cherry-pick only the `Brobdingnag` removal. `BeUpdU` was left alone on purpose; further gains would need Rcpp.

### A2. Authorship and upstream: DECIDED (keep as is for now)
- **Issue:** `Author` and `Maintainer` in `DESCRIPTION` are still upstream's (Emilio Akira Morones Ishikawa). `DESCRIPTION` now has `Authors@R` (same four authors, Emilio `aut, cre`), `Version` 2.2.0 and `URL`/`BugReports` pointing to EAMI91.
- **Decision:** leave Author/Maintainer untouched (Emilio stays Maintainer; if he resubmits to CRAN with these changes that is consistent; if he does not, a formal maintainer change would be needed, with the new maintainer named in `DESCRIPTION` and approved on the CRAN side); nothing has been sent to EAMI91 yet (we push to the fork only).
- **Comments:** for the talk with Emilio use `README.md`. Version and URL/BugReports already assume he makes the next CRAN submission.

### A4. Minor notes: OPEN / not worth fixing yet
- **Vignette Cox-gamma (Weibull) example is inconsistent (ask upstream):** the simulation sets `delta = I(t > c)` and uses `t` instead of `min(t, c)`, which contradicts Table 1 in the text; with the data as generated the baseline hazard is not recovered as a flat 0.1 and `theta2` comes out near -0.4 (not 1). Correcting delta/min with `c ~ Exp(1)` leaves only about 30 events (censoring far too heavy). The text now describes what the figures show; the example itself is unchanged. Would need a redesigned simulation (e.g. milder censoring, more iterations) and Emilio's input.
- **Vignette text vs figures (done):** statements that did not match the figures (Examples 3, 4, 6, Cox-gamma) and wrong function names (`CGaPred`, `PlotTheta`) were corrected; "control observations" corrected to the 6-MP treated group.
- **"Removed 13 rows" warning** in `GaPlotDiag`/`BePlotDiag` (`U`, `PI`): harmless. The ACF of a constant chain is NaN and ggplot drops those bars. Could be silenced with `na.rm = TRUE`.
- **`CuMRes` `type.c = 1` check** (`sum(abs(c.r)) != (K-1)`) looks inverted compared with the other samplers (they test `!= 0`). Not touched because it is model-semantics; ask upstream before changing.
- **`CCuMRes` "cure fraction" and other models** are only tested on simulated data with generous tolerances (0.1 to 0.15).
- **Vignette render time** (about 75 s on CI, 2.5 min locally): lower iterations or cache chunks only if it matters.
- **PDF manual:** builds and checks clean locally with TinyTeX; CI uses `--no-manual`.

---

## B. Done (with the reasoning)

### B1. Tests: DONE
- **Issue:** upstream had only 4 small test files; model results were untested, so any fix could silently change numbers.
- **Fix:** regression tests for every bug, conjugate-posterior checks (`GaMRes`, `BeMRes` with `type.c = 1`), coefficient recovery (Cox-gamma), cure-fraction recovery (`CuMRes`, `CCuMRes`), and fixed-seed golden fingerprints for all samplers (`GaMRes` x2, `BeMRes`, `CuMRes`, `CGaMRes`, `CCuMRes`, `BSBHaz`). 120 expectations, 0 warnings (incl. `BSBHaz` shape/observed-time checks and `test-smoke.R`).
- **Comments:** to regenerate golden values on purpose run `tests/testthat/golden/make-golden.R` and say why in the changelog.

### B2. Known bugs: DONE
- **Issues and fixes** (full detail in CHANGELOG section 1): `CGaMRes` could not finish; `Tao()` `type.t = 1` zero-length interval; single-covariate crash; `CGaPloth(new_obs)`; `CGaPlotDiag("Lambda")`; `CCuMRes` wrong scaling constants for a covariate subset; `c.r` warning when the user never passed `c.r`; "New names" messages in the `new_obs` summaries.
- **Comments:** none of these silently gave wrong estimates, except the `CCuMRes` subset scaling (wrong constants for selected columns, with a warning).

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
