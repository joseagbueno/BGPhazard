quiet <- function(expr) {
  utils::capture.output(res <- suppressWarnings(suppressMessages(expr)))
  res
}

test_that("BeMRes with type.c = 1 matches the conjugate beta posterior mean", {
  # Independent beta hazards: Pi_k | data ~ Be(alpha + n_k, beta + m_k),
  # with alpha = beta = 1e-4 by default.
  data(gehan, package = "BGPhazard")
  t6 <- gehan$time[gehan$treat == "6-MP"]
  d6 <- gehan$cens[gehan$treat == "6-MP"]
  set.seed(1)
  M <- quiet(BeMRes(t6, d6, type.c = 1, iterations = 3000, burn.in = 500,
                    thinning = 1))
  post <- extract(PiSumm(M), "SUM.h")$mean
  nm <- BeNM(t6, d6)
  expected <- (1e-4 + nm$n) / (2e-4 + nm$n + nm$m)
  has_event <- nm$n > 0
  expect_lt(max(abs(post[has_event] - expected[has_event]) / expected[has_event]), 0.1)
})

test_that("CuMRes recovers a simulated cure fraction", {
  # 40% cured (never fail); the rest exponential(1), administratively censored at 10.
  set.seed(3)
  n <- 400
  tt <- ifelse(runif(n) < 0.4, 20, rexp(n, 1))
  dd <- as.numeric(tt < 10)
  tt <- pmin(tt, 10)
  set.seed(4)
  M <- quiet(CuMRes(tt, dd, type.t = 3, K = 10, iterations = 1500,
                    burn.in = 300, thinning = 1))
  S <- extract(M, "S")
  plateau <- mean(S[[length(S)]])
  expect_equal(plateau, 0.4, tolerance = 0.1)
})

test_that("CCuMRes recovers a simulated cure fraction", {
  set.seed(3)
  n <- 400
  tt <- ifelse(runif(n) < 0.4, 20, rexp(n, 1))
  dat <- data.frame(times = pmin(tt, 10), delta = as.numeric(tt < 10),
                    x = rnorm(n))
  set.seed(4)
  M <- quiet(CCuMRes(dat, covs.x = "x", covs.y = "x", type.t = 3, K = 10,
                     iterations = 600, burn.in = 100, thinning = 1))
  S <- extract(M, "S")[[1]]
  expect_equal(mean(S[[ncol(S)]]), 0.4, tolerance = 0.15)
})

test_that("BSBHaz draws satisfy the model's basic constraints", {
  t1 <- survival::Surv(c(1, 2, 3, 4, 5, 6))
  t2 <- survival::Surv(c(2, 1, 4, 3, 6, 5))
  init <- quiet(BSBInit(t1 = t1, t2 = t2, seed = 0))
  S <- quiet(BSBHaz(init, iter = 20, omega_d = 2, gamma_d = 10, seed = 10))
  expect_true(all(S$omega1 > 0 & S$omega2 > 0 & S$lambda1 > 0 & S$lambda2 > 0))
  expect_true(all(S$gamma > 0))
  for (s in list(S$s1, S$s2)) {
    expect_true(all(s[1, ] == 1))
    expect_true(all(s >= 0 & s <= 1))
    expect_true(all(apply(s, 2, function(x) all(diff(x) <= 1e-12))))
  }
})

test_that("*PlotDiag functions return a gtable", {
  data(gehan, package = "BGPhazard")
  t6 <- gehan$time[gehan$treat == "6-MP"]
  d6 <- gehan$cens[gehan$treat == "6-MP"]
  pdf(NULL)
  on.exit(dev.off())
  set.seed(1)
  Mg <- quiet(GaMRes(t6, d6, type.t = 3, K = 5, iterations = 100))
  Mb <- quiet(BeMRes(t6, d6, iterations = 100))
  expect_s3_class(quiet(GaPlotDiag(Mg, variable = "Lambda", pos = 1)), "gtable")
  expect_s3_class(quiet(BePlotDiag(Mb, variable = "PI", pos = 1)), "gtable")
})

test_that("BSBHaz output has the documented shape and keeps observed times", {
  t1 <- survival::Surv(c(1, 2, 3, 4, 5, 6), event = c(1, 1, 0, 1, 0, 1))
  t2 <- survival::Surv(c(2, 1, 4, 3, 6, 5), event = c(1, 0, 1, 1, 1, 0))
  init <- quiet(BSBInit(t1 = t1, t2 = t2, seed = 0))
  S <- quiet(BSBHaz(init, iter = 30, burn_in = 10, omega_d = 2, gamma_d = 10, seed = 10))
  n <- 6
  K <- attr(init, "intervals")
  expect_equal(dim(S$omega1), c(n, 20))
  expect_equal(dim(S$lambda1), c(K, 20))
  expect_equal(dim(S$s1), c(K + 1, 20))
  expect_equal(dim(S$gamma), c(1, 20))
  # exactly observed times are never resampled; censored ones can only move up
  expect_true(all(S$t1[c(1, 2, 4, 6), ] == c(1, 2, 4, 6)))
  expect_true(all(S$t1[c(3, 5), ] >= c(3, 5)))
  expect_true(all(S$t2[c(1, 3, 4, 5), ] == c(2, 4, 3, 6)))
  expect_true(all(S$t2[c(2, 6), ] >= c(1, 5)))
  # same seed, same draws
  S2 <- quiet(BSBHaz(init, iter = 30, burn_in = 10, omega_d = 2, gamma_d = 10, seed = 10))
  expect_identical(S$lambda1, S2$lambda1)
})
