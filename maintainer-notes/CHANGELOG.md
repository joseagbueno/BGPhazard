# Changelog: fork `master` (2.2.0) vs upstream 2.1.1

Read `README.md` (this folder) first (summary, implications, decisions). This file gives the detail: what changed, where and why. Base: upstream `EAMI91/BGPhazard` `master` @ 38b5da4 (= CRAN 2.1.1). Environment used for the checks: R 4.6.2, dplyr 1.2.1, ggplot2 4.0.5, tibble 3.3.1.

**Not changed:** model definitions, and numerical results outside section 1b (`GaMRes`/`BeMRes` with `type.c = 1` checked against the conjugate posterior; fixed-seed golden tests for all samplers), exported function names, data values.

## 1. Bug fixes (big points)

The bugs in this table failed loudly (error or warning); section 1b lists the silent ones. Each has a test in `tests/testthat/test-regressions.R` or `test-models.R`.

| Bug | Cause | Fix | Who hits it |
|---|---|---|---|
| **`CGaMRes` could not finish** | Default `type.t = 2` needs `utao`, which was undefined (the `length` argument did nothing). `median.obs` was built with `map_df`, a tibble that `as.numeric()` rejects. | `utao = NULL` is passed to `Tao()` (as in `CCuMRes`/`GaMRes`), default `type.t = 3`; `median.obs` is a numeric vector. | Every `CGaMRes` call. No workaround. |
| **`Tao()` with `type.t = 1`** | If the longest time is an event, the last two breaks are equal ("Too many repeated observations", then `'breaks' are not unique`). | When `max(times) == max(t.unc)` use probs `(1:(K-1))/K`, so the K intervals stay non-empty. Unchanged when the longest time is censored (tested). | `GaMRes`, `CuMRes`, `CGaMRes`, `CCuMRes` with `type.t = 1` and uncensored data (the default `delta`). Workaround: `type.t = 2` or `3`. |
| **Single covariate crash** (`CGaMRes`, `CCuMRes`) | `Theta[rows, ]` drops a one-column matrix to a vector ("'dim' cannot be of length 0"). | `drop = FALSE`. | Any one-covariate model. |
| **`CCuMRes` covariate subset** | With `covs.x`/`covs.y` a strict subset, `Theta`/`Delta` were divided by the constants of all covariates (wrong values, plus a warning). | Each part uses its own constants (`k.const.x`, `k.const.y`). Unchanged when all covariates are selected (golden test). | Users selecting a subset. |
| **`CGaPloth(new_obs)`, `CGaLambdaSumm`** | `data[, c(-1,-2)]` hit the base `data()` function; the new-observation path dropped all covariates and built curves from the wrong object. | `v$data`, one curve per new observation. `CCuPloth(new_obs)` also runs without warnings. | Predictions for new covariate values. |
| **`CGaPlotDiag("Lambda")`** | `%>% tibble::as_tibble %>%` without parentheses, rejected since magrittr 2.0. | `tibble::as_tibble(.name_repair = ...)`. | One diagnostic plot. |

Smaller: `type.c = 1` warned "`c.r` redefined" even when the user never passed `c.r` (now warns only if supplied); an `R CMD check` NOTE about `class(x) == "..."` (now `inherits()`/`is.numeric()`, so an integer `thinning` is accepted); "New names" messages in the `new_obs` summaries silenced (same columns and names).

Left alone on purpose: `GaPlotDiag`/`BePlotDiag` print "Removed 13 rows containing missing values" for `U`/`PI` when a chain is constant (the autocorrelation of a constant is NaN; harmless).

## 1b. Bug fixes that change estimates (silent before)

Tests in `tests/testthat/test-estimates.R`. Golden values regenerated on purpose: `BeMRes` (survival), `CuMRes` (last interval) and `CCuMRes` (order of updates) changed; the `GaMRes`, `CGaMRes` and `BSBHaz` golden runs are identical to before. Checked against Nieto-Barajas & Walker (2002) and Nieto-Barajas & Yin (2008); open questions are in `BACKLOG.md` A5.

| Bug | Fix |
|---|---|
| `BeMRes`: `S = exp(-cumsum(PI))` although the model is discrete | `S = cumprod(1 - PI)`; with `type.c = 1` and no censoring it matches Kaplan-Meier (with censoring a small gap remains, `BACKLOG.md` A5 items 1 and 7) |
| `UpdU()`: `u` limited to 0..100, so hazards were biased downwards when `c * lambda` is large (true 5, `c.r = 100`: estimates 1.1 to 1.8) | Grid centred on the mode of `u` (`count_grid()`), weights normalised in log scale |
| `prob_u()` (`BSBHaz`): numerical overflow cut `u` short (true 2, `c = 1000`: stuck near 0.34) | Same grid. With large `c` the chain needs a longer burn-in (about 600 iterations in that example) |
| `CuUpdLambda()`: exposure of the last interval counted even when `z < K` | Multiplied by `K <= z`, like the other intervals |
| `CCuMRes()`: lambda was drawn with the exposure of the previous `z` | Exposure computed after `z` is updated (2008 paper, section 4). Small effect in a simulated example: cure fraction 0.51 before, 0.51 after; theta 0.77 before, 0.73 after |
| `CuMRes()` `type.c = 1`: the default ran with `c = 1` instead of 0, because the check on `c.r` was inverted | Same check as the other models; it warns only if `c.r` is supplied |
| `CCuMRes()`: `Delta` had as many columns as `covs.x` | As many as `covs.y` |
| `CCuLambdaSumm(new)`: used the columns of `new` as given | Uses the `covs.x` columns by name |
| `Tao()` `type.t = 3`: the last break could fall just below the longest time; `cut()` dropped events at time 0 | Breaks computed as `T * (0:K) / K`; `include.lowest = TRUE` |

## 2. API changes (the only ones that can affect user code)

- `CGaMRes`: `length` removed (no effect), default `type.t` 2 becomes 3. Passing `length =` now errors.
- `DESCRIPTION`: `ggplot2 (>= 3.4.0)` required (for `linewidth`); `readr` removed from Imports; `Authors@R`; version 2.2.0; `URL`/`BugReports` to the upstream repository; `Suggests: R.rsp, testthat`, `VignetteBuilder: R.rsp`.
- `type.c = 1` no longer warns unless `c.r` is supplied; `thinning` may be an integer.

## 3. Modernization (grouped; no behaviour change)

Replaced because they are deprecated and will become errors. Golden tests pass unchanged, and `CCuMRes`, `CCuLambdaSumm` and `CuMRes` outputs were compared before and after with `identical()` under fixed seeds.

| Old | New | Since |
|---|---|---|
| `guide = F` | `guide = "none"` | ggplot2 3.3.4 |
| `geom_segment(size =)` | `linewidth =` | ggplot2 3.4.0 |
| `dplyr::progress_estimated()` | `progress::progress_bar` (already in Imports) | dplyr 1.0.0 |
| `as_tibble(<unnamed matrix>)` | explicit `.name_repair` | tibble 2.0.0 |
| `select(pos)`, `.data$col` in `select()` | `all_of(pos)`, `"col"` | tidyselect 1.1.0 / 1.2.0 |
| `purrr::cross2()`, `lift()`, `map_dfr()`, `map_dfc()` | internal `cross_pairs()` and `cbind_cols()` (`R/miscellaneous.R`, same order and column names), `apply()` in `BeMRes` | purrr 1.0.0 |
| `mutate_all()`, `summarise_all()` | `across(everything(), ...)` | dplyr 1.1.0 |
| `T` / `F` | `TRUE` / `FALSE` (17 files) | can be reassigned |

## 4. Documentation and vignettes

- **Roxygen:** `@return` on every exported function; broken blocks fixed; the package help page is now `BGPhazard-package` (it was `BGPHazard`, so `?BGPhazard` did not find it); the five hand-written data Rd files moved to `R/data.R` with sources and runnable examples; commented-out examples are live `\donttest{}` code (all 27 pages with examples run). `man/` and `NAMESPACE` regenerated with roxygen2 8.1.2. Doc examples that called `length =` now use `utao`.
- **`inst/CITATION`** (Nieto-Barajas & Walker 2002; Nieto-Barajas & Yin 2008, DOI checked) and **`NEWS.md`** added.
- **Vignettes:** the old Rmd had static code with 29 pre-made PNGs and stale `.tex` files, so the code never ran on a rebuild and several examples could not run (wrong arguments, `PlotTheta()`/`CGaPred()` never existed). Converted to Quarto with live chunks (seed 2020), arguments fixed, equations fixed for Pandoc, reference list corrected (the 1965 *Biometrics* paper is Feigl & Zelen), Cox-gamma notation `W_{i,k}(t, theta)`. The text was checked against the figures (Examples 3, 4, 6 and the Cox-gamma example corrected). Re-rendered on 2026-12-22 after the fixes in 1b: four beta survival figures and their text changed, and the stated prior `a_0 = b_0 = 0.01` was corrected to the 0.1 the code uses.
- **Shipped pre-rendered:** CRAN machines would need Quarto and re-run about 2.5 minutes of code per check. Sources are in `vignettes-src/` (build-ignored), the HTML plus `.html.asis` stubs (engine `R.rsp::asis`) in `vignettes/`. **Before each release:** `R CMD INSTALL .`, `Rscript vignettes-src/render.R` (needs Quarto), commit the HTML.

## 5. Tests

| File | Content |
|---|---|
| `test-regressions.R` | One test per bug in section 1 |
| `test-estimates.R` | One test per bug in section 1b |
| `test-models.R`, `test-coverage-extra.R` | Defaults, `utao`, `new_obs`, `cross_pairs`, `cpo`, `BSB*`, no deprecation warnings |
| `test-golden.R` (+ `golden/`) | Fixed-seed fingerprints for `GaMRes` (2 settings), `BeMRes`, `CuMRes`, `CGaMRes`, `CCuMRes`, `BSBHaz`. Any refactor that changes a number fails. Regenerate on purpose with `tests/testthat/golden/make-golden.R` |
| `test-numeric.R` | Conjugate posterior means (`GaMRes`, `BeMRes`, `type.c = 1`); Cox-gamma coefficient recovery; 40% cure fraction recovered by `CuMRes`/`CCuMRes`; `BSBHaz` shape, constraints and observed times |
| `test-smoke.R` | Plot functions and every `BSBSumm`/`BSBPlotSumm`/`BSBPlotDiag` variable (skipped on CRAN) |

149 expectations, 0 failures, 0 warnings (about 2 min). Upstream had four small files (`BSBInit`, `miscellaneous`, `sample_omega`, `sample_y`).

## 6. Repo and release files

- `.github/workflows/R-CMD-check.yaml` (Ubuntu and Windows) and `rhub.yaml` (manual R-hub check); `cran-comments.md` (draft); `maintainer-notes/` (this folder). All are in `.Rbuildignore`, as are `data-raw/`, `vignettes-src/`, `MD5`.
- `MD5` untracked; CRAN-only `DESCRIPTION` fields (`Repository`, `Date/Publication`, `NeedsCompilation`) removed; `.gitignore` fixed; README rewritten. Line endings are LF, as upstream.
- Data sets unchanged in value; `BMTKleinbook.rda` and `crm3.rda` lost hidden `readr` attributes.

## 7. Checks done

The first three rows were run on 2026-12-09, **before** the fixes in section 1b. Repeat them before a release.

| Check | Result |
|---|---|
| `R CMD check --as-cran` with PDF manual (local, Windows, R 4.6.2) | 0 errors, 0 warnings, 1 note (pandoc not installed locally) |
| GitHub Actions (Ubuntu, Windows) | green |
| R-hub, R-devel (Linux, Windows, macOS) | Status OK on all three |
| After the fixes in 1b (local, 2026-12-23): full test suite, and `R CMD check` without vignettes and PDF manual | all tests pass; Status OK |
| Reverse dependencies | none |
| win-builder | not run (it emails the maintainer; to be run from Emilio's account) |

## 8. Impact on 2.1.1 users

| Bug | Severity | Workaround on CRAN |
|---|---|---|
| `CGaMRes` cannot finish | Critical | None |
| `CGaMRes` default `type.t`, single covariate | High | `type.t = 3` does not help (still fails); dummy covariate |
| `Tao()` `type.t = 1` | High | `type.t = 2` or `3` |
| `CGaPloth(new_obs)`, `CGaLambdaSumm` | Medium | None |
| `CCuMRes` covariate subset | Medium | Select all covariates |
| `CGaPlotDiag("Lambda")` | Medium | Other diagnostics work |
| `BeMRes` survival overestimated | High (silent) | Compute `cumprod(1 - PI)` from the chains |
| Hazards underestimated when `c` times the hazard is large (gamma models, `BSBHaz`) | High (silent) | Longer time unit, or smaller `c` |
| `CCuMRes` with different numbers of `covs.x` and `covs.y` | High (silent or crash) | Use the same covariates in both |
| `CCuPloth(new_obs)` with columns in another order | Medium (silent) | Keep the column order of the data |
| `CuMRes` last interval and `type.c = 1`; `CCuMRes` order of updates; dropped events | Medium (silent) | For `type.c = 1`: `type.c = 2` with `c.r = rep(0, K - 1)` |
| Vignette and doc examples | Low | Fix arguments by hand |
| Deprecation warnings | Low now, rising | None needed yet |

The univariate models (`GaMRes`, `BeMRes`, `CuMRes`) and `BSBHaz` run on 2.1.1 with `type.t = 3`, but with the silent bugs above; the Cox-gamma family does not run.
