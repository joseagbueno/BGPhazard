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

### Fixes that change estimates (no error or warning was given before)

* `BeMRes()`: the survival function is now the product of `1 - PI`; `exp(-cumsum(PI))` overestimated it.
* Gamma-process models: the latent `u` was limited to 100, which biased hazards downwards when `c.r` times the hazard was large.
* `BSBHaz()`: the latent `u` was truncated in the same way, which biased hazards downwards when `c` times the hazard was large.
* `CuMRes()`: the last interval ignored the cure threshold `z`.
* `CuMRes()` with `type.c = 1` used `c.r = 1` by default instead of 0.
* `CCuMRes()`: the hazards were updated with the cure thresholds of the previous iteration.
* `CCuMRes()` with a different number of covariates in `covs.x` and `covs.y` crashed or counted a covariate twice.
* `CCuPloth()` with `new_obs`: the result no longer depends on the column order, and covariate subsets work.
* Events at the longest time could be lost to rounding with `type.t = 3`; events at time 0 were always lost. Both are now counted.

## Other changes

* Removed deprecated tidyverse/ggplot2 calls (`guide = F`, `progress_estimated()`, `cross2()`, `lift()`, ...).
* Vignettes rewritten as Quarto documents with working code and shipped pre-rendered (static HTML), so neither Quarto nor LaTeX is needed to install the package. Corrected statements in the text that did not match the figures.
* Every exported function documents its return value; examples run under `R CMD check`.
* Added tests (`testthat`), `inst/CITATION` and a new README.

Apart from the fixes above, model code and numerical results are unchanged. See `maintainer-notes/README.md` in the repository for details.
