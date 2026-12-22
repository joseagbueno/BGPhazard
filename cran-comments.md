## Submission

BGPhazard 2.2.0 (previous CRAN version: 2.1.1). This is a maintenance release:
bug fixes, modernization of deprecated dependencies, documentation, tests and
pre-rendered vignettes. The models are the same; some
estimates change because of the bug fixes listed below.

## Test environments

TODO before submitting: repeat all of these, the last run (2026-12-09) predates
the latest bug fixes.

* Windows 11, R release (local), `R CMD check --as-cran` with the PDF manual
* GitHub Actions: Ubuntu (R release) and Windows (R release)
* R-hub (GitHub Actions, R-devel): Linux, Windows and macOS, Status: OK (0 errors, 0 warnings, 0 notes)
* TODO before submitting: win-builder (R-devel). It emails the maintainer in DESCRIPTION, so run it from the maintainer's account

## R CMD check results

0 errors | 0 warnings | 1 note (local); 0 notes on R-hub

* README.md / NEWS.md could not be checked because pandoc is not installed on
  the local machine (CI and R-hub have pandoc, with no note).

## Changes since 2.1.1 (details in NEWS.md)

* Fixed `CGaMRes()`, which could not finish with its defaults; `Tao()` with
  `type.t = 1`; single-covariate crashes in `CGaMRes()`/`CCuMRes()`; wrong
  scaling constants in `CCuMRes()` when `covs.x`/`covs.y` are a subset;
  `new_obs` predictions and `CGaPlotDiag("Lambda")`.
* Fixed bugs that gave wrong estimates without a warning: survival function in
  `BeMRes()`; truncated latent variables in the gamma models and `BSBHaz()`;
  cure threshold handling in `CuMRes()`/`CCuMRes()`; events lost at the ends of
  the time partition.
* Replaced deprecated dplyr/purrr/ggplot2 calls; removed the `readr`
  dependency.
* Documentation moved to roxygen (including data sets, with sources); added
  `inst/CITATION` and `NEWS.md`.
* New test suite (regression, numerical and fixed-seed golden tests).
* Vignettes are shipped pre-rendered (static HTML), so they need neither Quarto
  nor re-running code on the CRAN machines. Sources are in `vignettes-src/`.
* `CGaMRes()` argument `length` (unused) replaced by `utao`; default
  `type.t = 3`.

## Downstream dependencies

None: the CRAN package database lists no reverse dependencies (checked with `tools::package_dependencies("BGPhazard", reverse = TRUE)`).
