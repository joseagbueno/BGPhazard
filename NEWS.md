# BGPhazard 2.2.0

## Bug fixes

* `CGaMRes()` now runs: the default `type.t` is 3, and `type.t = 2` no longer fails with "object 'utao' not found".
* `Tao()` with `type.t = 1` no longer produces a zero-length last interval.
* `CGaMRes()` and `CCuMRes()` no longer crash with a single covariate.
* `CGaPloth()` and `CGaLambdaSumm()` work again with `new_obs`; `CCuLambdaSumm()` too.
* `CGaPlotDiag(variable = "Lambda")` no longer errors.

## Other changes

* Removed deprecated tidyverse/ggplot2 calls (`guide = F`, `progress_estimated()`, `cross2()`, `lift()`, ...).
* Vignettes are now Quarto documents with live code; LaTeX is no longer needed.
* Every exported function documents its return value; examples run under `R CMD check`.
* Added tests (`testthat`), `inst/CITATION` and a new README.

Model code and numerical results are unchanged. See `CHANGELOG.md` in the repository for details.
