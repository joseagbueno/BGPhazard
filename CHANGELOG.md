# Changelog: `dev_jg` (fork) vs upstream `master`

Fork: `joseagbueno/BGPhazard`, branch `dev_jg`. Upstream: `EAMI91/BGPhazard` `master` @ 38b5da4 ("Introduction BGPhazard vignette solved"), which is also the CRAN 2.1.1 code. Upstream has no newer commits. Nothing here has been sent upstream (`origin` is push-disabled; no PRs to EAMI91 by choice).

Environment used for all checks: R 4.6.2, dplyr 1.2.1, ggplot2 4.0.5, tibble 3.3.1.

## Summary (for a conversation with the upstream maintainer)

**What this fork is:** `BGPhazard` 2.1.1 (CRAN) brought up to date with current R and tidyverse, bugs fixed, documentation and tests added. Model mathematics and numerical results are unchanged (checked with fixed-seed "golden" tests). Everything is on `master` and `dev_jg` of the fork; `R CMD check` is clean and GitHub Actions is green (Ubuntu and Windows).

**Bugs found and fixed (details in section 2):** the Cox-gamma model `CGaMRes` could not finish at all on CRAN; `Tao()` with `type.t = 1` failed whenever the longest time was an event; `CGaMRes`/`CCuMRes` crashed with one covariate; `CCuMRes` scaled the wrong covariates when `covs.x`/`covs.y` were a subset; `new_obs` predictions and one diagnostic plot were broken; plus warnings and a CRAN NOTE.

**Changes that could affect existing user code** (the only ones):
1. `CGaMRes`: the `length` argument is removed (it did nothing) and the default `type.t` is now 3 (the old default 2 always failed).
2. `ggplot2 (>= 3.4.0)` is required.
3. `readr` is no longer an import (it was used in four places for `as.integer(table(...))`).
4. `type.c = 1` no longer warns about `c.r` unless the user supplied it.
5. `thinning` may now be an integer (before: only `class() == "numeric"` passed).

**Things to decide together (none is done unilaterally):**
- **Authorship/maintainer:** `Author` and `Maintainer` in `DESCRIPTION` are left exactly as upstream (Emilio is still the maintainer). Changing that is a conversation, not a commit.
- **Version/URLs:** this fork uses `Version: 2.2.0` and points `URL`/`BugReports` to `joseagbueno/BGPhazard`. If the changes go upstream, those two should be reverted or agreed.
- **Upstream route:** nothing has been sent upstream (no PRs). The history is a clean series of commits (section 1) that can be cherry-picked or sent as a PR; the CI workflow and tests can come along or stay out.
- **Quarto vignettes:** vignettes are now Quarto (live code, no static PNGs, no LaTeX). This needs Quarto at build time. Alternative: keep Rmd/knitr.
- **Data sets:** kept in the package on purpose (tiny, no extra dependencies); documentation moved to roxygen with sources; two `.rda` files lost hidden `readr` metadata. Not compared with public versions.
- **Performance:** done on a separate branch `perf_jg` (section 9): 2x to 3.6x faster `CuMRes`/`CGaMRes`/`CCuMRes`, identical draws; waiting for review before it goes into `dev_jg`/`master`.

**Files added:** `NEWS.md`, `inst/CITATION`, `.github/workflows/R-CMD-check.yaml`, `tests/` (golden, numeric, regression), `CHANGELOG.md` (this file; not shipped), rewritten `README.md`.

---

## Contents
1. [Status and commits](#1-status-and-commits)
2. [Bug fixes](#2-bug-fixes)
3. [API changes](#3-api-changes)
4. [Deprecation clean-up](#4-deprecation-clean-up)
5. [Documentation and vignettes](#5-documentation-and-vignettes)
6. [Tests](#6-tests)
7. [Repo hygiene](#7-repo-hygiene)
8. [Impact assessment](#8-impact-assessment-cran-211-vs-these-fixes)
9. [Performance](#9-performance-branch-perf_jg)

---

## 1. Status and commits

| Commit | Content |
|---|---|
| 4b10026 | Deprecations (`guide = F`, `progress_estimated`, `as_tibble`), `CGaMRes` fixes, vignette examples repaired, first tests |
| 7fccdb3 | `Tao()` `type.t = 1`, `CGaPlotDiag("Lambda")`, single-covariate crash, doc examples, remaining deprecations, regression tests |
| 6b06a69 | `CGaPloth(new_obs)` fixed, `cross2`/`lift` replaced, numeric tests |
| dff54fb | Vignettes converted to Quarto, stale PNG/tex files removed, `DESCRIPTION` Suggests/VignetteBuilder, this changelog |
| 6fbc29f | Roxygen: `@return` on 12 functions, `CCuPloth` block fixed, titles, package help page, runnable `\donttest` examples |
| 071ea27 | `man/`, `NAMESPACE` regenerated with roxygen2 8.1.2 |
| 19e8064 | Tidy-up: `MD5` untracked, CRAN-only `DESCRIPTION` fields removed, `.gitignore`, README rewritten |
| 8fdc365 | `NEWS.md`, `inst/CITATION`, version 2.2.0, fork URLs, `readr` dropped; merged into `master` |
| 47d99ac | Golden and numeric tests, `T`/`F` -> `TRUE`/`FALSE`, `mutate_all`/`summarise_all` -> `across()`, GitHub Actions workflow |
| e39d4cb | `CCuMRes` covariate-subset scaling bug, quiet `c.r` warning, `class()` NOTE, CI install step |
| 573f559 | Data set docs moved to roxygen with sources and runnable examples, vignette reference fix; merged into `master` |
| 19ac80d | Vignette: `W_{i,k}(t, theta)` notation |
| (next) | `map_dfr`/`map_dfc` replaced, quiet "New names" messages, more tests, data cleanup, `inst/CITATION` DOI |

**Not changed:** model maths and numerical results (`GaMRes` with `type.c = 1` checked against the conjugate posterior; `CCuLambdaSumm` identical before/after with fixed seeds), exported function names, the data values.

---

## 2. Bug fixes

All of these failed loudly (error or warning). None silently produced wrong estimates. Each has a test in `tests/testthat/test-regressions.R` or `test-models.R` unless noted.

### 2.1 `CGaMRes` could not finish (4b10026)
- **Default `type.t = 2` always failed** ("object 'utao' not found"). The `length` argument was dead and `utao` undefined. Now `utao = NULL` (as in `CCuMRes`/`GaMRes`) is passed to `Tao()`, and the default is `type.t = 3`. `man/CGaMRes.Rd` edited by hand to match (roxygen 8 would rewrite every Rd).
- **`median.obs`** was built with `map_df`, giving a tibble that `as.numeric()` rejects ("'list' object cannot be coerced to type 'double'"). Now a numeric vector. Before this, `CGaMRes` could not finish on any data set.

### 2.2 `Tao()` with `type.t = 1`: zero-length last interval (7fccdb3)
- **What:** If the longest observed time is an event, the uniformly-dense partition has two equal breaks at the end: a "Too many repeated observations" warning, then `'breaks' are not unique` in `GaMRes`/`CuMRes`/`CGaMRes`/`CCuMRes`.
- **Why:** Breaks were `0, quantile(t.unc, (1:(K-1))/(K-1)), max(times)`. The last quantile (prob = 1) is `max(t.unc)`, equal to `max(times)` when the longest time is uncensored. The Gehan example hides it because its longest time is censored.
- **Fix** (`R/Tao.R`): when `max(times) == max(t.unc)`, use probs `(1:(K-1))/K`, so the K intervals stay non-empty. Also removed a redundant `type.t == 1 &&` in the warning check.
- **Note:** Unchanged when the longest time is censored (tested). In the previously broken case the partition differs slightly from the formula in the docs, but before it could not run at all.

### 2.3 `CGaMRes` / `CCuMRes` crash with a single covariate (7fccdb3)
- **What:** "'dim' cannot be of length 0" in `sweep()`.
- **Why:** `Theta[rows, ]` drops a one-column matrix to a vector after burn-in/thinning.
- **Fix:** `drop = FALSE` on `Theta` in `R/CGaMRes.R`, and on `Theta` and `Delta` in `R/CCuMRes.R`.
- **Note:** the `CCuMRes` single-covariate case is now tested (see 2.6, which also fixed a related scaling bug).

### 2.4 `CGaPloth(new_obs = ...)` / `CGaLambdaSumm` (4b10026, 6b06a69)
- `data[, c(-1,-2)]` referred to the base `data()` function; now `v$data` (4b10026).
- The new-obs path then dropped every covariate (`v$data[, c(-1,-2)]` on covariates-only data) and mapped over the columns of the baseline Lambda instead of building one curve per new observation, so it failed for more than one new observation (6b06a69).
- `CCuPloth(new_obs = ...)` and `CGaPloth(new_obs = ...)` now run with no warnings.

### 2.5 `CGaPlotDiag(variable = "Lambda")` errors (7fccdb3)
- "3 arguments passed to '::' which requires 2": `%>% tibble::as_tibble %>%` without parentheses is rejected since magrittr 2.0. Now `tibble::as_tibble(.name_repair = ...)` (`R/CGaPlotDiag.R:64`).

### 2.6 Warnings, `CCuMRes` subset scaling, CRAN NOTE (after 47d99ac)
- **`CCuMRes` with `covs.x`/`covs.y` a strict subset of the covariates** divided `Theta`/`Delta` by the scaling constants of *all* covariates ("STATS is longer than the extent of dim(x)[MARGIN]" warning, and the wrong constants for the selected columns). Each part now uses its own constants (`k.const.x`, `k.const.y`). With all covariates selected nothing changes (golden test). Test: "CCuMRes runs with a single covariate".
- **`GaMRes`/`CGaMRes` with `type.c = 1`** warned "`c.r` redefined" even when the user never passed `c.r` (its default is not zero). Now they warn only if `c.r` was supplied.
- **`R CMD check --as-cran` NOTE** "if() conditions comparing class() to string" fixed with `inherits()` / `is.numeric()` (so an integer `thinning` is now accepted too).
- CI: the Quarto vignettes need the package installed (`R CMD INSTALL .` step in the workflow).
- **"New names" messages** from `CCuLambdaSumm`/`CGaLambdaSumm` with new observations (`bind_cols` of tibbles that all have columns `V1`, `V2`) silenced with `.name_repair = "unique_quiet"`; column order and names unchanged (checked identical). `CuMRes`, `CuLambdaSumm`, `CuPloth` with large `K` (60) give no warnings or messages any more (they had before the earlier `as_tibble` fixes).
- **Left alone, harmless:** `GaPlotDiag`/`BePlotDiag` print "Removed 13 rows containing missing values (geom_segment)" for `U`/`PI` when the chain is constant: the autocorrelation of a constant series is undefined (NaN), and ggplot drops those bars.

---

## 3. API changes

The only changes that can affect existing user code:
- **`CGaMRes`: the `length` argument is removed** (it had no effect), and the default `type.t` changes from 2 to 3. Passing `length =` now errors.
- **`DESCRIPTION`:** `ggplot2 (>= 3.4.0)` required (for `linewidth`); `readr` removed from Imports.
- **`GaMRes`/`CGaMRes` with `type.c = 1`** no longer warn unless `c.r` is supplied; `thinning` may be an integer.

Also, in `DESCRIPTION`: `quarto` added to Suggests, `VignetteBuilder: knitr, quarto`; version 2.2.0; `URL`/`BugReports` point to the fork.

---

## 4. Deprecation clean-up

Behaviour unchanged unless noted. These become errors when the upstream packages drop the old forms.

| Old | New | Where | Why |
|---|---|---|---|
| `scale_alpha_continuous(guide = F)` | `guide = "none"` | `R/*Ploth.R` (Be, CCu, CGa, Cu, Ga), 10 spots | ggplot2 >= 3.3.4 |
| `dplyr::progress_estimated()` + `pb$tick()$print()` | `progress::progress_bar$new()` + `pb$tick()` | `R/*MRes.R`, `CCuLambdaSumm.R`, `CGaLambdaSumm.R`, 22 spots | dplyr 1.0.0; `progress` was already in Imports |
| `as_tibble(<unnamed matrix>)` | add `.name_repair` | `LambdaSumm` (4), `BeMRes` (2), `CGaMRes` (2), `CCuMRes` (2), `PiSumm` (4), `CuLambdaSumm`, `CGaPloth`, `cpo`, `*PlotDiag` (Ga, Be, CGa), new-obs paths of `CGaLambdaSumm`/`CCuLambdaSumm` | tibble >= 2.0.0 warning. The ACF plot uses columns `V1`/`V2`, now produced explicitly |
| `dplyr::select(pos)` | `select(dplyr::all_of(pos))` | `*PlotDiag` | tidyselect 1.1.0 |
| `geom_segment(size =)` | `linewidth =` | `BSBPlotSumm` (`R/plot_summaries.R`) | ggplot2 3.4.0 |
| `.data$col` in `select()`/`rename()` | `"col"` | `R/plot_summaries.R` | tidyselect 1.2.0 |
| `purrr::cross2()` / `purrr::lift()` | internal `cross_pairs()` (`R/miscellaneous.R`, same ordering) | `CGaLambdaSumm`, `CCuLambdaSumm` | purrr 1.0.0. `CCuLambdaSumm` summaries numerically identical (fixed seeds) |
| `mutate_all()` / `summarise_all()` | `mutate()` / `summarise()` with `across(everything(), ...)` | `CCuLambdaSumm`, `CCuMRes`, `CGaLambdaSumm`, `CGaMRes`, `CGaPloth` | dplyr 1.1.0 superseded |
| `T` / `F` | `TRUE` / `FALSE` in function defaults and calls | 17 files in `R/`, Rd usage regenerated | `T`/`F` can be reassigned |

| `purrr::map_dfr()` / `purrr::map_dfc()` | `apply()`-based expression in `BeMRes`; internal `cbind_cols()` (`R/miscellaneous.R`, same `...1, ...2` column names) | `BeMRes`, `CuMRes`, `CCuMRes`, `CCuLambdaSumm` | purrr 1.0.0 superseded |
| `class(x) == "try-error"`, `class(thinning) != "numeric"` | `inherits()`, `is.numeric()` | the four `*MRes` samplers | `R CMD check --as-cran` NOTE |

Golden tests (section 6) pass unchanged after these edits, and `CCuMRes`/`CCuLambdaSumm`/`CuMRes` outputs were compared before and after the `map_dfc` replacement with fixed seeds (`identical()`), so results are identical.

---

## 5. Documentation and vignettes

### Doc examples (7fccdb3)
The commented examples for `CuMRes`, `CCuMRes`, `CuPloth`, `CCuPloth`, `CuPlotDiag`, `CCuPlotDiag` and the `crm3`/`BMTKleinbook` data docs called `type.t = 2, length = ...`, which errors if uncommented. Now `length = .1` -> `utao = seq(0, 10, 0.1)` (crm3, K = 100) and `length = 30` -> `utao = seq(0, 2160, 30)` (BMT, K = 72), in both `R/` roxygen and `man/` Rd. Both checked to run (60 iterations); they stay commented out because they are slow.

### Vignette examples repaired (4b10026)
The old `BGPHhazard.Rmd` had static code fences with pre-made PNGs, so a rebuild never ran them. Fixed so users can copy them:
- `GaMRes(type.t = 2, ...)` examples: added `utao = 0:35`.
- `confint = FALSE` -> `intervals = FALSE` (GaPloth, BePloth).
- `variable = "lambda"` -> `"Lambda"`, `"Pi"` -> `"PI"` (`match.arg` is case sensitive).
- Cox-gamma: removed `thpar = 10`; `PlotTheta()`/`CGaPred()` never existed -> `CGaPlotDiag(CG, variable = "Theta")`.

### Conversion to Quarto
- `BGPHhazard.Rmd` -> `vignettes/BGPhazard.qmd`; `bivariate-model-example.Rmd` -> `bivariate-model-example.qmd`. HTML, engine `quarto::html`, live `{r}` chunks (seed 2020), so the 29 PNGs were deleted. Stale `BGPhazard.tex` / `BGPhazard-concordance.tex` (Sweave output of an older `.Rnw`, still containing `confint`, `PlotTheta`, `CGaPred`) deleted. `vignettes/.gitignore` also ignores `.quarto/` and `*_files/`.
- Checked against the last committed Rmd word by word (98.7% identical); the differences are the ones listed here.
- **Layout:** captions and cross-references converted (`@fig-G1`, `@tbl-weibull`); LaTeX table -> Markdown table; references -> Markdown list. The Cox-gamma example is three chunks; `CGaPloth(CG)` draws four panels (baseline and median-observation hazard and survival), so the old third figure is merged into `@fig-CG1` and the prose adjusted.
- **Equation fixes** (Pandoc parsed these wrongly or not at all): `\[ ... \]` -> `$$ ... $$` (3), `$t$` and `$otherwise$` inside display math -> `t_i` and `\text{otherwise}`, a space before a closing inline `$` (Cox-gamma theta conditional), `$a=$0.1` -> `$a=0.1$`, raw `\begin{equation*}` and `itemize` -> Markdown, `f(t\{\lambda_k\})` -> `f(t|\{\lambda_k\})`.
- **Other corrections:** `BePlotDiag(ExB2, "PI", pos = 6)` -> `pos = 10` (caption says pi_10); leftover Spanish "y" -> "and", `p'ags` -> `pp.`; stale `CGaPred`/`PlotTheta` prose replaced; bivariate text `get_summaries` -> `BSBSumm` (the function the code calls).
- **Build:** `R CMD build` builds both vignettes; no Pandoc math warnings. Set `RSTUDIO_PANDOC` to RStudio's `quarto/bin/tools` if Pandoc is not on the PATH. Full render about 2.5 min.


### Function documentation (roxygen) (6fbc29f and the regeneration after it)
- **`@return` added** to `GaMRes`, `BeMRes`, `CuMRes`, `CCuMRes`, `CGaMRes`, the five `*PlotDiag` functions and `BSBPlotDiag`/`BSBPlotSumm`; every exported function now has a value section.
- **`CCuPloth`**: the duplicated `@return` block with mismatched braces is replaced by one correct block (roxygen warned about it); stray comma removed from `@seealso`.
- **Titles**: trailing periods removed (`CCuPlotDiag`, `CGaPloth`, `crm3`), "Funcion" typo fixed.
- **Package help page**: now `"_PACKAGE"` (the old `@docType package` is deprecated). The page is `BGPhazard-package`; it was `BGPHazard`, a different case than the package name, so `?BGPhazard` did not find it. `BGPHazard.Rd` is deleted.
- **Examples**: the commented-out examples are live code inside `\donttest{}` with small iteration counts (100), so they run under `R CMD check --run-donttest`. `CGaMRes` example 2 was wrong (wrong data object; `tibble`/`select` not imported) and is rewritten with base R. Examples that used `summary = T` now say `TRUE` (`R CMD check` rejects `T`/`F` in examples). All 26 pages with examples run.
- **Regeneration**: `man/` and `NAMESPACE` regenerated with roxygen2 8.1.2 (`RoxygenNote: 7.2.3` is replaced by `Config/roxygen2/version: 8.1.2`). Besides the content above this reformats every page (line endings) and writes `NAMESPACE` imports in the new multi-line style. (The five data set Rd files were still hand-written at this point; see "Data set documentation" below.)

---

### Data set documentation
- The five hand-written data Rd files (`BMTKleinbook`, `crm3`, `gehan`, `leukemiaFZ`, `psych`) moved into `R/data.R` as roxygen blocks, next to `KIDNEY`; `man/` is now fully roxygen-generated. The old file `BMTKLeinbook.Rd` had a typo in its file name.
- Commented-out examples replaced by short runnable ones (`\donttest{}` for the model fits); sources and references added or corrected (`KIDNEY`: McGilchrist & Aisbett 1991; `crm3`: Yakovlev & Tsodikov 1996 spelling, Nieto-Barajas & Yin 2008 full reference; `\{` escapes removed).
- Vignette reference list: the entry "Freireich ... Estimation of Exponential Survival Probabilities ..., Biometrics 21, 1965" is Feigl & Zelen (1965); corrected, and Freireich et al. (1963, *Blood*) added (it is the paper cited in the text).
- Vignette, Cox-gamma section: the cumulative hazard now reads `W_{i,k}(t,theta)` (it said `lambda`; the weight contains `exp(Z_i' theta)`, as in the code), and the definition of `W` is written in terms of `t` instead of `t_i`, so that `m_k(theta) = sum_i W_{i,k}(t_i, theta)` is a proper evaluation at `t_i`. No code change.
- Data sets: values unchanged (kept in the package on purpose: tiny, no extra dependencies; not compared with public versions). `BMTKleinbook.rda` and `crm3.rda` lost the hidden `spec_tbl_df`/`spec` attributes left by `readr::read_csv` (now plain tibbles). `data-raw/KIDNEY.R` uses explicit `pkg::` calls instead of `library(tidyverse)` and rebuilds an identical `KIDNEY`.
- `inst/CITATION` (Nieto-Barajas & Walker 2002; Nieto-Barajas & Yin 2008, with DOI checked against the publisher record) and `NEWS.md` added.

---

## 6. Tests

Upstream has `test-BSBInit.R`, `test-miscellaneous.R`, `test-sample_omega.R`, `test-sample_y.R`. Added:

| File | Content |
|---|---|
| `test-models.R` | `GaMRes` with `utao`, `GaMRes` error without `utao`, `BeMRes`, `CGaMRes` defaults, no tibble warning in `LambdaSumm`, `*Ploth` builds without deprecation warnings |
| `test-regressions.R` | One test per bug fix in section 2 (including `Tao()` unchanged when the longest time is censored, `CCuMRes` with a single covariate, no `c.r` warning unless `c.r` is supplied) |
| `test-coverage-extra.R` | `GaMRes` `type.c = 1` against the conjugate gamma posterior mean; Cox-gamma coefficient recovery on a simulated model; `CuMRes` with `utao`; `CCuMRes`; `cpo`; `BSB*`; `new_obs` for `CGaPloth`/`CCuPloth`; `cross_pairs` |
| `test-golden.R` + `helper-golden.R` + `golden/golden.rds` | Fixed-seed "golden" fingerprints (mean of every numeric element) for `GaMRes` (2 settings), `BeMRes`, `CuMRes`, `CGaMRes`, `CCuMRes`, `BSBHaz`. Any refactor that changes a number fails. Regenerate deliberately with `tests/testthat/golden/make-golden.R` |
| `test-numeric.R` | `BeMRes` `type.c = 1` against the conjugate beta posterior mean; `CuMRes` and `CCuMRes` recover a simulated 40% cure fraction; `BSBHaz` draws satisfy the model constraints (positive parameters, survival curves start at 1 and decrease); `GaPlotDiag`/`BePlotDiag` return a plot |

Current suite: 92 expectations, 0 failures, 0 warnings. `R CMD check` (`--no-manual`, with the Quarto vignettes): Status OK locally and on GitHub Actions (Ubuntu and Windows). The PDF manual needs LaTeX, which is not installed locally.

---

## 7. Repo hygiene

- `.gitignore`: added `agents/` (private notes such as the backlog stay untracked) and `BGPhazard.Rproj`.
- This file lives in the repo root as `CHANGELOG.md` and is listed in `.Rbuildignore`, so it is not shipped in the package (R would try to parse a `NEWS.md` and expects a different format).
- `core.autocrlf=false` set locally in this repo only; it fixes phantom "modified" files.
- Tidy-up: `MD5` (CRAN-generated checksums) untracked and ignored; `NAMESPACE` removed from `.gitignore` (it is tracked); CRAN-only fields (`Repository`, `Date/Publication`, `NeedsCompilation`) removed from `DESCRIPTION`; `README.md` rewritten (install, example, pointers to the vignettes).
- CI: `.github/workflows/R-CMD-check.yaml` runs `R CMD check --as-cran --no-manual` on Ubuntu and Windows for pushes to `master`/`dev_jg` (installs the package first because Quarto renders vignettes in a separate process). `.github` is in `.Rbuildignore`.
- `readr` dropped from Imports; `survival` stays (used by `BePloth`/`CGaPloth`).
- `BGPhazard.Rproj` shows as modified from time to time; that is RStudio, not a code change.

---

## 9. Performance (branch `perf_jg`)

Goal: make the Gibbs samplers faster without changing any result. Method: time and profile (`perf/bench.R`, `perf/profile.R`, results in `perf/results.csv`), vectorise only the hot spots, and prove equivalence two ways: the golden tests (section 6) pass unchanged, and each rewritten function was compared with the old one on 300 to 400 random inputs with the same seed (`identical()` draws; `all.equal` at 1e-10 for continuous values).

| Function | Was | Now | Used by |
|---|---|---|---|
| `CuUpdZ` | `Brobdingnag` big-number arithmetic (S4 objects, 62% of `CuMRes` time) | log-sum-exp, `cumsum` | `CuMRes` |
| `CCuW`, `CCuUpdTheta`, `CCuUpdDelta`, `CCuUpdZ` | `purrr::map2`/`reduce` over observations, tibble per iteration | n x K matrices (`CCuWmat`), `colSums`, `%*%` | `CCuMRes` |
| `CGaM` | double `for` loop over observations and intervals | one matrix expression | `CGaMRes` |
| `UpdU`, `BeUpdC` | `purrr::map` per interval | one matrix of log-probabilities, `vapply` for the draws | `GaMRes`, `BeMRes` |

`Brobdingnag` is no longer needed and is removed from `Imports`. `CCuW()` (list of vectors) is kept as a thin wrapper; `CCuUpdZ()` now takes the weight matrix.

Measured speedup, interleaved runs of the old and new code, best of 3, same machine (timings vary a lot on a shared laptop, so read these as rough):

| Sampler | before | after | speedup |
|---|---|---|---|
| `CCuMRes` | 5.8 s | 1.6 s | 3.6x |
| `CuMRes` | 6.4 s | 2.7 s | 2.4x |
| `CGaMRes` | 3.7 s | 1.8 s | 2.0x |
| `BSBHaz` | 4.8 s | 3.4 s | 1.4x (noise; not changed) |
| `BeMRes` | 4.2 s | 3.9 s | 1.1x |
| `GaMRes` | 2.9 s | 3.1 s | 1.0x (profile shows about 1.5x) |

What is left: in `GaMRes`/`BeMRes` most of the time is now `sample()` itself (one draw per interval per iteration) plus `BeUpdU`, which draws from a different number of candidates per interval and was left alone because padding it changes how `sample()` consumes random numbers. Going further would need compiled code (Rcpp), which adds a compiler requirement; not done.

---

## 8. Impact assessment (CRAN 2.1.1 vs these fixes)

Numerical correctness of the estimates themselves is only partly tested (see backlog).

| Bug | Severity | Who hits it | Workaround on CRAN |
|---|---|---|---|
| `CGaMRes` `median.obs` | Critical | Every `CGaMRes` call: the Cox-gamma model cannot finish on CRAN | None |
| `CGaMRes` default `type.t = 2` / `utao` | High | Every `CGaMRes` call using defaults | Pass `type.t = 3` (still hits `median.obs`) |
| `CGaMRes` single covariate | High | Any one-covariate Cox-gamma model | Add a dummy covariate |
| `Tao()` `type.t = 1` | High | `GaMRes`, `CuMRes`, `CGaMRes`, `CCuMRes` with `type.t = 1` when the longest time is an event; always the case with fully uncensored data, which is the default `delta` | Use `type.t = 2` or `3` |
| `CGaPloth(new_obs)` | Medium | Predictions for new covariate values | None |
| `CGaPlotDiag("Lambda")` | Medium | One diagnostic plot (broken since magrittr 2.0, 2020) | Other diagnostics work |
| `CGaLambdaSumm` `data()` | Medium | Cox-gamma summaries | None |
| `CCuMRes` covariate subset | Medium | `covs.x`/`covs.y` a strict subset of the covariates: wrong scaling constants | Select all covariates |
| Vignette and doc examples | Low | Users copying examples | Fix arguments by hand |
| Deprecation warnings | Low now, rising | Everyone (noise); errors once dplyr, ggplot2 or tidyselect remove the old forms | None needed yet |

**Verdict:** Not a dead end. The core univariate models (`GaMRes`, `BeMRes`, `CuMRes`) and `BSBHaz` work on CRAN with the default `type.t = 3`. The Cox-gamma model (`CGaMRes` and friends) is unusable on CRAN and needs these fixes. Overall: an unmaintained package with bit-rot, fixable with moderate effort.
