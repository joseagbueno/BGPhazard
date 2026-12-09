# BGPhazard

Bayesian nonparametric estimation of hazard rates for survival data, using
Markov beta and gamma processes (Nieto-Barajas & Walker, 2002; Nieto-Barajas,
2003; Nieto-Barajas & Yin, 2008).

Models: gamma, beta, Cox-gamma (with covariates), cure-rate (with and without
covariates) and a semiparametric bivariate model.

## Installation

```r
# development version of this fork
# install.packages("remotes")
remotes::install_github("joseagbueno/BGPhazard")

# upstream / CRAN release
install.packages("BGPhazard")
```

## Example

```r
library(BGPhazard)
data(gehan)
times <- gehan$time[gehan$treat == "6-MP"]
delta <- gehan$cens[gehan$treat == "6-MP"]

fit <- GaMRes(times, delta, type.t = 2, utao = 0:35, K = 35,
              type.c = 1, iterations = 1000)
GaPloth(fit, intervals = FALSE)  # hazard and survival estimates
GaPlotDiag(fit, variable = "Lambda", pos = 1)  # convergence diagnostics
```

Each model has a simulating function (`GaMRes`, `BeMRes`, `CGaMRes`, `CuMRes`,
`CCuMRes`, `BSBHaz`), a results function (`*Ploth`) and a diagnostics function
(`*PlotDiag`).

## Documentation

Two vignettes (pre-rendered; sources in `vignettes-src/`): `vignette("BGPhazard")` (the univariate models) and
`vignette("bivariate-model-example")`. See `maintainer-notes/CHANGELOG.md` for what differs
from the upstream release.
