# Notes for the maintainer

This folder is **not part of the R package**: it is excluded from the CRAN build (`.Rbuildignore`). It is the place to read first when reviewing this fork.

| File | What it is |
|---|---|
| `CHANGELOG.md` | Everything that changed compared with upstream 2.1.1: summary and decisions needed (top), commit table, bug fixes, tests, impact assessment. |
| `BACKLOG.md` | What is done, decided, parked or open, each with the issue, the fix or decision, and comments. |

## Suggested review order

1. The **Summary** at the top of `CHANGELOG.md` (what changed, what could affect users, what to decide together).
2. The bug fixes (section 2 of the changelog); each has a test in `tests/testthat/test-regressions.R`.
3. The user-visible changes: `CGaMRes()` (`length` replaced by `utao`, default `type.t = 3`) and the `Tao()` partition for `type.t = 1`.
4. Open questions in `BACKLOG.md` (A-sections), for example the `CuMRes` `type.c = 1` check and the Cox-gamma vignette example.

## Running the checks

```r
devtools::test()          # tests (about 70 s; the smoke tests skip on CRAN)
devtools::check()         # R CMD check
```

Vignettes ship pre-rendered. Before a release: `R CMD INSTALL .`, then `Rscript vignettes-src/render.R`, then commit the new HTML in `vignettes/`.

The performance work (faster Gibbs samplers) is parked on branch `perf_jg` and is not part of `master`.
