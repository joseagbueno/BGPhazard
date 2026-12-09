# BGPhazard backlog

Status as of 2026-12-09. Layout per item: **Issue** (what and why), **Fix / decision**, **Comments**. Details of everything done are in `CHANGELOG.md` (repo root).

Legend: DONE, DECIDED (we chose not to act), OPEN (still to do), LATER (planned, own batch).

---

## A. Open and planned

### A1. Gibbs sampler performance: LATER (own batch)
- **Issue:** the samplers are R loops with many tibble/purrr operations; a long run is slow (the vignette's 3000 iterations take about 75 s on CI).
- **Plan:** profile with `profvis` (`GaMRes`, `CCuMRes`, `CuMRes`), fix only cheap hot spots, stop if there is no easy win.
- **Comments:** safe to try because of the golden tests (`tests/testthat/test-golden.R`): any refactor that changes a number fails. Nothing is broken today, so this is optional.

### A2. Authorship and upstream: DECIDED (keep as is for now)
- **Issue:** `Author` and `Maintainer` in `DESCRIPTION` are still upstream's (Emilio Akira Morones Ishikawa). The fork has its own `Version` (2.2.0) and `URL`/`BugReports` (fork).
- **Decision:** leave Author/Maintainer untouched; the fork stays personal; no PRs to EAMI91 (`origin` is push-disabled, we push to `fork` only).
- **Comments:** for the talk with Emilio use the summary at the top of `CHANGELOG.md`. If changes go upstream, revisit Version and URL/BugReports, and decide whether Quarto vignettes and the CI workflow come along.

### A3. Small tests still missing: OPEN (low priority)
- **Issue:** numeric checks are thin for the bivariate model and the plots.
- **Missing:** `BSBHaz` against a known quantity (only constraints and golden values today); `CCuPlotDiag`/`CGaPlotDiag`/`CuPlotDiag` output; turning the old smoke sweep (41 exported calls) into a test file.
- **Comments:** the golden tests already pin all samplers, so these are nice-to-have.

### A4. Minor notes: OPEN / not worth fixing yet
- **"Removed 13 rows" warning** in `GaPlotDiag`/`BePlotDiag` (`U`, `PI`): harmless. The ACF of a constant chain is NaN and ggplot drops those bars. Could be silenced with `na.rm = TRUE`.
- **`CuMRes` `type.c = 1` check** (`sum(abs(c.r)) != (K-1)`) looks inverted compared with the other samplers (they test `!= 0`). Not touched because it is model-semantics; ask upstream before changing.
- **`CCuMRes` "cure fraction" and other models** are only tested on simulated data with generous tolerances (0.1 to 0.15).
- **Vignette render time** (about 75 s on CI, 2.5 min locally): lower iterations or cache chunks only if it matters.
- **PDF manual** cannot be built locally (no LaTeX). CI uses `--no-manual`. Not needed unless submitting to CRAN.

---

## B. Done (with the reasoning)

### B1. Tests: DONE
- **Issue:** upstream had only 4 small test files; model results were untested, so any fix could silently change numbers.
- **Fix:** regression tests for every bug, conjugate-posterior checks (`GaMRes`, `BeMRes` with `type.c = 1`), coefficient recovery (Cox-gamma), cure-fraction recovery (`CuMRes`, `CCuMRes`), and fixed-seed golden fingerprints for all samplers (`GaMRes` x2, `BeMRes`, `CuMRes`, `CGaMRes`, `CCuMRes`, `BSBHaz`). 92 expectations, 0 warnings.
- **Comments:** to regenerate golden values on purpose run `tests/testthat/golden/make-golden.R` and say why in the changelog.

### B2. Known bugs: DONE
- **Issues and fixes** (full detail in CHANGELOG section 2): `CGaMRes` could not finish; `Tao()` `type.t = 1` zero-length interval; single-covariate crash; `CGaPloth(new_obs)`; `CGaPlotDiag("Lambda")`; `CCuMRes` wrong scaling constants for a covariate subset; `c.r` warning when the user never passed `c.r`; "New names" messages in the `new_obs` summaries.
- **Comments:** none of these silently gave wrong estimates, except the `CCuMRes` subset scaling (wrong constants for selected columns, with a warning).

### B3. Modernization: DONE
- **Issue:** deprecated tidyverse/ggplot2 calls and `T`/`F` shorthand; `R CMD check --as-cran` NOTE for `class()` comparisons.
- **Fix:** replaced `guide = F`, `progress_estimated`, `cross2`/`lift`, `mutate_all`/`summarise_all`, `map_dfr`/`map_dfc`, `T`/`F`, `class(x) ==`. `map_dfc` became the internal `cbind_cols()`; outputs compared with `identical()` before and after.
- **Comments:** `RoxygenNote` replaced by `Config/roxygen2/version: 8.1.2`; Rd files regenerated in their own commit.

### B4. Vignettes: DONE
- **Issue:** static code with pre-rendered PNGs (never rebuilt), stale `.tex` files, several examples that could not run.
- **Fix:** converted to Quarto with live chunks; examples repaired; Cox-gamma notation fixed to `W_{i,k}(t, theta)` (the weight contains `exp(Z'theta)`, no lambda); reference list fixed (the 1965 *Biometrics* paper is Feigl & Zelen, plus Freireich 1963).
- **Comments:** needs Quarto at build time; CI installs it.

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
- **Fix:** GitHub Actions `R-CMD-check` (Ubuntu + Windows, green); Version 2.2.0; URL/BugReports to the fork; `readr` dropped (`survival` stays, used in `BePloth`/`CGaPloth`); empty `_snaps/` removed.
- **Comments:** CI needed an explicit `R CMD INSTALL .` step because Quarto renders vignettes in a separate process that cannot see the package under construction.

### B8. Repo hygiene and merge: DONE
- `MD5` untracked, CRAN-only fields removed, `.gitignore`/`.Rbuildignore` fixed, README rewritten. `dev_jg` merged into `master` (fast-forward) and pushed to `fork`; work continues on `dev_jg`.
