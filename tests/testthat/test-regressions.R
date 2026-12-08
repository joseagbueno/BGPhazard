quiet <- function(expr) {
  utils::capture.output(res <- suppressMessages(expr))
  res
}

# Data whose longest time is an event (uncensored).
sim_uncens_max <- function(n = 40) {
  set.seed(2)
  t <- rexp(n)
  d <- rbinom(n, 1, 0.8)
  d[which.max(t)] <- 1
  list(t = t, d = d)
}

test_that("Tao type.t = 1 gives distinct breaks when the longest time is an event", {
  s <- sim_uncens_max()
  expect_no_warning(tao <- Tao(s$t, s$d, type.t = 1, K = 5, utao = NULL))
  expect_length(tao, 6)
  expect_equal(anyDuplicated(tao), 0)
  expect_equal(max(tao), max(s$t))
})

test_that("Tao type.t = 1 is unchanged when the longest time is censored", {
  t <- c(1, 2, 3, 4, 5, 6, 7, 8)
  d <- c(1, 1, 1, 1, 1, 1, 1, 0)
  expect_equal(Tao(t, d, type.t = 1, K = 4, utao = NULL),
               c(0, quantile(t[d == 1], (1:3) / 3, names = FALSE), 8))
})

test_that("GaMRes and CGaMRes run with type.t = 1 when the longest time is an event", {
  s <- sim_uncens_max()
  expect_s3_class(quiet(GaMRes(s$t, s$d, type.t = 1, K = 5, iterations = 50)),
                  "tbl_df")
  dat <- data.frame(t = s$t, d = s$d, x1 = runif(length(s$t)))
  expect_s3_class(quiet(CGaMRes(dat, type.t = 1, K = 5, iterations = 50)),
                  "tbl_df")
})

test_that("CGaPlotDiag works for Lambda", {
  set.seed(1)
  n <- 40
  dat <- data.frame(t = rexp(n), d = rbinom(n, 1, 0.8), x1 = runif(n))
  M <- quiet(CGaMRes(dat, K = 5, iterations = 50))
  pdf(NULL)
  on.exit(dev.off())
  expect_no_error(quiet(print(CGaPlotDiag(M, variable = "Lambda", pos = 1))))
})

test_that("BeMRes type.c = 1 does not warn about unnamed columns", {
  data(gehan, package = "BGPhazard")
  set.seed(1)
  expect_no_warning(quiet(BeMRes(gehan$time[gehan$treat == "6-MP"],
                                 gehan$cens[gehan$treat == "6-MP"],
                                 type.c = 1, iterations = 50)))
})

test_that("BSBPlotSumm does not use the deprecated size aesthetic", {
  t1 <- survival::Surv(c(1, 2, 3))
  t2 <- survival::Surv(c(1, 2, 3))
  init <- quiet(BSBInit(t1 = t1, t2 = t2, seed = 0))
  S <- quiet(BSBHaz(init, iter = 10, omega_d = 2, gamma_d = 10, seed = 10))
  pdf(NULL)
  on.exit(dev.off())
  expect_no_warning(quiet(print(BSBPlotSumm(S, "s1"))))
})

test_that("CCuMRes runs with a single covariate", {
  data(BMTKleinbook, package = "BGPhazard")
  set.seed(1)
  expect_no_warning(
    M <- quiet(CCuMRes(BMTKleinbook, covs.x = "karnofsky", covs.y = "karnofsky",
                       type.t = 3, K = 5, iterations = 60, burn.in = 10,
                       thinning = 1))
  )
  expect_s3_class(M, "tbl_df")
  expect_equal(extract(M, "p"), 1)
})

test_that("GaMRes does not warn about c.r when the user did not supply it", {
  data(gehan, package = "BGPhazard")
  expect_no_warning(quiet(GaMRes(gehan$time, gehan$cens, type.t = 3, K = 5,
                                 type.c = 1, iterations = 60)))
  expect_warning(quiet(GaMRes(gehan$time, gehan$cens, type.t = 3, K = 5,
                              type.c = 1, c.r = rep(1, 4), iterations = 60)),
                 "redefined")
})
