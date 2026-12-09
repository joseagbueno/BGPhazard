# BGPhazard 2.2.0

## Bug fixes

* `CGaMRes()` now runs: the default `type.t` is 3, and `type.t = 2` no longer fails with "object 'utao' not found".
* `Tao()` with `type.t = 1` no longer produces a zero-length last interval.
* `CGaMRes()` and `CCuMRes()` no longer crash with a single covariate.
* `CGaPloth()` and `CGaLambdaSumm()` work again with `new_obs`; `CCuLambdaSumm()` too.
* `CGaPlotDiag(variable = "Lambda")` no longer errors.
* `CCuMRes()` scaled the wrong covariates back when `covs.x`/`covs.y` were a subset of the columns.
* `GaMRes()`/`CGaMRes()` no longer warn about `c.r` when the user never passed it.
* `CGaMRes()`: the unused `length` argument was replaced by `utao` (as in the other models).

## Other changes

* Removed deprecated tidyverse/ggplot2 calls (`guide = F`, `progress_estimated()`, `cross2()`, `lift()`, ...).
* Vignettes rewritten as Quarto documents with working code and shipped pre-rendered (static HTML), so neither Quarto nor LaTeX is needed to install the package. Corrected statements in the text that did not match the figures.
* Every exported function documents its return value; examples run under `R CMD check`.
* Added tests (`testthat`), `inst/CITATION` and a new README.

Apart from the fixes above (`Tao()` with `type.t = 1` changes the partition when the longest time is an event; `CCuMRes()` results change for covariate subsets), model code and numerical results are unchanged. See `maintainer-notes/CHANGELOG.md` in the repository for details.
