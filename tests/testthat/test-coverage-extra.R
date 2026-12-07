quiet <- function(expr) {
  utils::capture.output(res <- suppressWarnings(suppressMessages(expr)))
  res
}

data(gehan, package = "BGPhazard")
times <- gehan$time[gehan$treat == "6-MP"]
delta <- gehan$cens[gehan$treat == "6-MP"]

test_that("GaMRes with type.c = 1 matches the conjugate gamma posterior mean", {
  # Independent gamma hazards on unit intervals: posterior is
  # Gamma(alpha + d_k, beta + exposure_k), with alpha = beta = 0.01 by default.
  set.seed(1)
  M <- quiet(GaMRes(times, delta, type.t = 2, utao = 0:35, type.c = 1,
                    iterations = 2000, burn.in = 500, thinning = 1))
  post <- extract(LambdaSumm(M), "SUM.h")$mean
  tao <- 0:35
  d <- vapply(1:35, function(k) sum(delta == 1 & times > tao[k] & times <= tao[k + 1]), 0)
  e <- vapply(1:35, function(k) sum(pmax(0, pmin(times, tao[k + 1]) - tao[k])), 0)
  expected <- (0.01 + d) / (0.01 + e)
  with_events <- d > 0
  expect_lt(max(abs(post[with_events] - expected[with_events]) / expected[with_events]), 0.15)
})

test_that("CuMRes runs with type.t = 2 and a user partition", {
  data(crm3, package = "BGPhazard")
  set.seed(1)
  M <- quiet(CuMRes(crm3$times, crm3$delta, type.t = 2,
                    utao = seq(0, max(crm3$times) + 1, length.out = 11),
                    type.c = 2, c.r = rep(50, 9), iterations = 100))
  expect_s3_class(M, "tbl_df")
  expect_equal(extract(M, "K"), 10)
})

test_that("CCuMRes runs on the BMT data", {
  data(BMTKleinbook, package = "BGPhazard")
  cc <- c("tTransplant", "hodgkin", "karnofsky", "waiting")
  set.seed(1)
  M <- quiet(CCuMRes(BMTKleinbook, covs.x = cc, covs.y = cc, type.t = 3, K = 10,
                     iterations = 100, burn.in = 10, thinning = 1))
  expect_s3_class(M, "tbl_df")
})

test_that("cpo returns a finite LPML and a plot", {
  set.seed(1)
  M <- quiet(GaMRes(times, delta, type.t = 3, K = 5, type.c = 1, iterations = 100))
  res <- quiet(cpo(M))
  expect_named(res, c("LPML", "plot"))
  expect_true(is.finite(res$LPML))
  expect_s3_class(res$plot, "ggplot")
})

test_that("BSBHaz and its summaries run on a small example", {
  t1 <- survival::Surv(c(1, 2, 3))
  t2 <- survival::Surv(c(1, 2, 3))
  init <- quiet(BSBInit(t1 = t1, t2 = t2, seed = 0))
  S <- quiet(BSBHaz(init, iter = 10, omega_d = 2, gamma_d = 10, seed = 10))
  expect_no_error(quiet(BSBSumm(S, variable = "gamma")))
  expect_no_error(quiet(BSBSumm(S, variable = "omega1")))
  expect_no_error(quiet(BSBSumm(S, variable = "lambda1")))
  pdf(NULL)
  on.exit(dev.off())
  expect_no_error(quiet(print(BSBPlotDiag(S, variable = "omega1", type = "traceplot"))))
})

test_that("CGaMRes recovers the regression coefficients of a simulated exponential model", {
  set.seed(42)
  n <- 300
  x1 <- runif(n)
  x2 <- runif(n)
  beta <- c(1, 1)
  t_event <- rexp(n, rate = 0.5 * exp(beta[1] * x1 + beta[2] * x2))
  t_cens <- rexp(n, rate = 0.3)
  dat <- data.frame(time = pmin(t_event, t_cens),
                    delta = as.numeric(t_event <= t_cens), x1 = x1, x2 = x2)
  M <- quiet(CGaMRes(dat, K = 5, iterations = 1500, burn.in = 300, thinning = 1))
  theta <- extract(M, c("simulations", "Theta"))
  expect_equal(ncol(theta), 2)
  lower <- apply(theta, 2, quantile, 0.025)
  upper <- apply(theta, 2, quantile, 0.975)
  expect_true(all(lower < beta & beta < upper))
  # The effects are positive: higher covariates mean higher hazard.
  expect_true(all(colMeans(theta) > 0))
})

test_that("CGaPloth handles new observations and orders their survival sensibly", {
  set.seed(1)
  n <- 80
  x1 <- runif(n)
  x2 <- runif(n)
  t_event <- rexp(n, rate = 0.5 * exp(x1 + x2))
  t_cens <- rexp(n, rate = 0.3)
  dat <- data.frame(time = pmin(t_event, t_cens),
                    delta = as.numeric(t_event <= t_cens), x1 = x1, x2 = x2)
  M <- quiet(CGaMRes(dat, K = 5, iterations = 300, burn.in = 50, thinning = 1))
  new_obs <- data.frame(x1 = c(0.1, 0.9), x2 = c(0.1, 0.9))
  pdf(NULL)
  on.exit(dev.off())
  res <- quiet(CGaPloth(M, new_obs = new_obs, coxSurv = FALSE))
  # baseline, median observation and the two new observations
  expect_length(res[[2]], 4)
  # a single new observation also works
  res1 <- quiet(CGaPloth(M, new_obs = new_obs[1, ], coxSurv = FALSE))
  expect_length(res1[[2]], 3)
  # higher covariates mean higher hazard, so lower survival at the end
  S <- extract(quiet(CGaLambdaSumm(M, new = new_obs)), "SUM.S")
  end_surv <- vapply(S, function(x) x[[2]][nrow(x)], 0)
  expect_gt(end_surv[3], end_surv[4])
})

test_that("CCuPloth handles new observations without deprecation warnings", {
  data(BMTKleinbook, package = "BGPhazard")
  cc <- c("tTransplant", "hodgkin", "karnofsky", "waiting")
  set.seed(1)
  M <- quiet(CCuMRes(BMTKleinbook, covs.x = cc, covs.y = cc, type.t = 3, K = 10,
                     iterations = 100, burn.in = 10, thinning = 1))
  pdf(NULL)
  on.exit(dev.off())
  expect_no_warning(res <- quiet(CCuPloth(M, new_obs = BMTKleinbook[c(3, 10), cc])))
  expect_length(res, 2)
})

test_that("cross_pairs matches the order of the old purrr::cross2()", {
  out <- cross_pairs(1:2, c("a", "b"))
  expect_length(out, 4)
  expect_equal(out[[2]], list(2L, "a"))
  expect_equal(out[[3]], list(1L, "b"))
})
