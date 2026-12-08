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
