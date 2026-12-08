test_that("fixed-seed runs reproduce the stored golden values", {
  gold <- readRDS(test_path("golden", "golden.rds"))
  cases <- golden_cases()
  expect_setequal(names(cases), names(gold))
  for (nm in names(cases)) {
    got <- fingerprint(cases[[nm]]())
    expect_equal(got, gold[[nm]], tolerance = 1e-8, info = nm)
  }
})
