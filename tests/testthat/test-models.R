data(gehan, package = "BGPhazard")
times <- gehan$time[gehan$treat == "6-MP"]
delta <- gehan$cens[gehan$treat == "6-MP"]

quiet <- function(expr) {
  utils::capture.output(res <- suppressMessages(expr))
  res
}

test_that("GaMRes runs with a user-defined partition (type.t = 2)", {
  set.seed(1)
  M <- quiet(GaMRes(times, delta, type.t = 2, utao = 0:35, K = 35,
                    type.c = 1, iterations = 50))
  expect_s3_class(M, "tbl_df")
  expect_equal(extract(M, "K"), 35)
})

test_that("GaMRes requires utao when type.t = 2", {
  expect_error(quiet(GaMRes(times, delta, type.t = 2, K = 5, iterations = 10)),
               "utao")
})

test_that("BeMRes runs", {
  set.seed(1)
  M <- quiet(BeMRes(times, delta, type.c = 1, iterations = 50))
  expect_s3_class(M, "tbl_df")
})

test_that("CGaMRes runs with its defaults (no utao needed)", {
  set.seed(1)
  n <- 40
  dat <- data.frame(t = rexp(n), d = rbinom(n, 1, 0.8),
                    x1 = runif(n), x2 = runif(n))
  M <- quiet(CGaMRes(dat, K = 5, iterations = 50))
  expect_s3_class(M, "tbl_df")
})

test_that("LambdaSumm does not warn about unnamed matrix columns", {
  set.seed(1)
  M <- quiet(GaMRes(times, delta, type.t = 3, K = 5, type.c = 1,
                    iterations = 50))
  expect_no_warning(quiet(LambdaSumm(M)))
})

test_that("GaPloth and BePloth build without deprecation warnings", {
  set.seed(1)
  G <- quiet(GaMRes(times, delta, type.t = 3, K = 5, type.c = 1,
                    iterations = 50))
  B <- quiet(BeMRes(times, delta, type.c = 1, iterations = 50))
  pdf(NULL)
  on.exit(dev.off())
  expect_no_warning(quiet(print(GaPloth(G, intervals = FALSE))))
  expect_no_warning(quiet(print(BePloth(B, intervals = FALSE))))
})
