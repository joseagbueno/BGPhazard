# Regenerate golden.rds. Run from the package root ONLY when a numerical
# change is intended, and record why in maintainer-notes/CHANGELOG.md:
#   Rscript tests/testthat/golden/make-golden.R
devtools::load_all(quiet = TRUE)
source("tests/testthat/helper-golden.R")
gold <- lapply(golden_cases(), function(f) fingerprint(f()))
saveRDS(gold, "tests/testthat/golden/golden.rds", version = 2)
str(gold)
