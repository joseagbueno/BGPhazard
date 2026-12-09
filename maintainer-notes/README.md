# BGPhazard 2.2.0 vs CRAN 2.1.1: notes for the maintainer

Start here. This folder is not part of the R package (it is excluded from the CRAN build). Details are in `CHANGELOG.md` (what changed and why) and `BACKLOG.md` (open and parked items).

**In one line:** 2.2.0 is a maintenance release. The statistical methods and the numerical results are unchanged. The package works again (the Cox-gamma model could not run on CRAN), no longer relies on deprecated code, and has tests, documentation and working vignettes.

Source: fork `joseagbueno/BGPhazard` (branch `master`, same as `dev_jg`), built on upstream `master` @ 38b5da4, which is CRAN 2.1.1. Upstream has no newer commits, so the fork is a straight line of commits on top of it.

---

## 1. What changed

**Bugs fixed.** All of them failed loudly (error or warning); none silently gave wrong estimates, except one that used wrong scaling constants (it also warned).
- `CGaMRes` (Cox-gamma) could not finish with any data set or with its defaults.
- `Tao()` with `type.t = 1` failed whenever the longest time was an event, which is always the case with uncensored data (the default).
- `CGaMRes` and `CCuMRes` crashed with a single covariate.
- `CCuMRes` used the scaling constants of all covariates when `covs.x`/`covs.y` were a subset.
- `CGaPloth(new_obs)` and `CGaPlotDiag("Lambda")` were broken.

**Modernization.** Deprecated dplyr, purrr, tibble and ggplot2 calls replaced; `T`/`F` replaced by `TRUE`/`FALSE`; `readr` dropped as a dependency. Behaviour is identical (checked with fixed seeds). These would turn into errors when the upstream packages remove the old forms.

**Documentation.** Every function and data set documented with roxygen (with sources); `NEWS.md`, `inst/CITATION`, a rewritten README. The vignettes are Quarto documents whose code actually runs (before, they were static code with pictures that were never rebuilt); the text was checked against the figures. They ship pre-rendered as HTML, so CRAN needs neither Quarto nor LaTeX.

**Tests and checks.** The 4 upstream test files became a suite of 120 expectations: one test per bug, comparisons with known posteriors, and fixed-seed "golden" tests that fail if any number changes. `R CMD check --as-cran` (with PDF manual) is clean; GitHub Actions is green (Ubuntu, Windows); R-hub on R-devel (Linux, Windows, macOS) is Status OK.

**Not changed:** model mathematics, results for a given seed, exported function names, data sets.

## 2. What could affect users

| Change | Who notices | Action |
|---|---|---|
| `CGaMRes`: argument `length` (it did nothing) replaced by `utao`; default `type.t` 2 becomes 3 | `CGaMRes` users, who could not run it before anyway | Drop `length` from calls |
| `ggplot2 (>= 3.4.0)` required | Users with old ggplot2 | Update ggplot2 |
| `type.c = 1` no longer warns about `c.r` unless supplied; `thinning` may be an integer | Anyone using them | None |

Everything else is internal. The univariate models (`GaMRes`, `BeMRes`, `CuMRes`) and `BSBHaz` give the same results as 2.1.1.

## 3. Why upgrade

- **Cox-gamma users:** necessary. On 2.1.1 `CGaMRes` and its summaries and plots do not work.
- **Everyone else:** optional and safe (same numbers), but 2.1.1 uses tidyverse forms that are deprecated now and will turn into errors, which can get the package archived on CRAN.
- **Usage (CRAN logs, checked 2026-12-09, includes bots and mirrors):** about 4,000 downloads a year since 2024 (10,580 in 2020, 1,991 in 2022), 595 in the last 30 days, no release since September 2023, no reverse dependencies, so no other package breaks.

## 4. For you to agree or decide

1. **Route.** Pull request from the fork, or pull the fork's `master` directly (`git remote add jose https://github.com/joseagbueno/BGPhazard.git; git fetch jose; git merge jose/master`). Either way it is a fast-forward and the commits keep their authorship. You can also take only some commits (`git log` shows them one by one).
2. **Authorship.** `DESCRIPTION` now uses `Authors@R`: the same four authors in the same order (all `aut`), you as `aut, cre` with your email. Nothing else about authorship changed. Please confirm. If you prefer not to submit to CRAN, a formal maintainer change is needed.
3. **Version and URLs.** Version 2.2.0 (change it if you prefer another number); `URL`/`BugReports` point to `github.com/EAMI91/BGPhazard`.
4. **The `CGaMRes` signature change** (`length` replaced by `utao`, default `type.t = 3`): OK for you?
5. **Vignettes.** They ship pre-rendered; whoever prepares a release needs Quarto and runs `vignettes-src/render.R` when code or text changes. The alternative is Rmd/knitr (no Quarto, but each check re-runs about 2.5 minutes of code and cross-references need rework).
6. **What comes along.** The CI workflows (`R-CMD-check.yaml`, `rhub.yaml`), the tests and `cran-comments.md` are all excluded from the CRAN build. Keep or drop as you like. This folder can be deleted after the merge.
7. **Two questions about the models** (we did not touch them, see `BACKLOG.md` A4):
   - `CuMRes` with `type.c = 1` checks `sum(abs(c.r)) != (K-1)`, while the other samplers check `!= 0`. Intended?
   - The Cox-gamma (Weibull) vignette example: the simulated data do not match Table 1 in the text and the baseline hazard (0.1) and theta are poorly recovered. The text now describes what the figures show, but the example itself needs a redesign by someone who knows the intended setup.
8. **Optional, not included:** faster samplers (2 to 3.6x on some models, identical output) on branch `perf_jg` of the fork. It rewrites core sampler internals, so it is offered only if you want it.

## 5. Next steps to a CRAN release (if you agree)

1. You review and merge (route in 4.1). We resolve any comments.
2. Confirm the decisions in section 4 (items 2, 3, 4 and 5 in particular).
3. Run `R CMD check --as-cran` from your account, and win-builder (R-devel), which emails the maintainer in `DESCRIPTION`. Already done on our side: local Windows (with PDF manual), GitHub Actions, R-hub (see `cran-comments.md`).
4. Fill in the win-builder line of `cran-comments.md`, then submit (for example `devtools::release()`).
5. Future releases: re-render the vignettes first (`R CMD INSTALL .`, then `Rscript vignettes-src/render.R`) and commit the HTML.

## Running the checks

```r
devtools::test()    # tests, about 70 s (smoke tests skip on CRAN)
devtools::check()   # R CMD check
```
