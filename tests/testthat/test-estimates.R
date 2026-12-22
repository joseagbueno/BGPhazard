# Bugs that gave wrong numbers without any error or warning.
quiet <- function(expr) {
  utils::capture.output(res <- suppressWarnings(suppressMessages(expr)))
  res
}

test_that("BeMRes survival is the product of (1 - PI) and matches Kaplan-Meier", {
  set.seed(1)
  t <- pmin(rgeom(300, 0.4) + 1, 8)
  M <- quiet(BeMRes(t, rep(1, 300), type.c = 1, iterations = 1000))
  S <- extract(M, "S")
  PI <- extract(M, c("simulations", "PI"))
  expect_equal(unname(as.matrix(S)), t(apply(1 - PI, 1, cumprod)))
  km <- summary(survival::survfit(survival::Surv(t) ~ 1), times = 1:8)$surv
  expect_lt(max(abs(colMeans(S) - km)), 0.01)
})

test_that("UpdU is not truncated when c * lambda is large", {
  exact_mean <- function(lx, alpha) {
    g <- 0:5000
    w <- g * lx - lgamma(g + 1) - lgamma(alpha + g)
    w <- exp(w - max(w))
    sum(g * w) / sum(w)
  }
  set.seed(3)
  for (l in c(0.1, 4, 20)) {
    u <- replicate(1000, UpdU(rep(1, 3), rep(1, 3), c(50, 50), rep(l, 3))[1])
    m <- exact_mean(log(50) + log(51) + 2 * log(l), 1)
    expect_lt(abs(mean(u) - m), 5 * sqrt(m / 1000))
  }
})

test_that("GaMRes recovers a large hazard with strong dependence", {
  set.seed(3)
  y <- rexp(300, 5)
  M <- quiet(GaMRes(y, type.t = 2, utao = c(0, .1, .2, .3, .5, max(y)), K = 5,
                    type.c = 2, c.r = rep(100, 4), iterations = 600))
  l <- colMeans(extract(M, c("simulations", "Lambda")))
  expect_true(all(l > 4 & l < 6.5))
})

test_that("prob_u covers the whole distribution for large hazards", {
  mean_u <- function(p) sum(p$u * diff(c(0, p$cdf)))
  # last interval: u ~ Po(c * lambda)
  expect_equal(mean_u(prob_u(1, 1, 0.001, 0.001, 1000, 0)), 1000, tolerance = 1e-6)
  expect_equal(mean_u(prob_u(0.002, 1, 0.001, 0.001, 1000, 0)), 2, tolerance = 1e-6)
  expect_equal(mean_u(prob_u(1, 1, 0.001, 0.001, 1000, 1)), 1000, tolerance = 1e-2)
})

test_that("BSBHaz recovers a large hazard", {
  skip_on_cran()
  set.seed(1)
  t1 <- rexp(40, 2)
  t2 <- rexp(40, 2)
  init <- quiet(BSBInit(t1 = survival::Surv(t1), t2 = survival::Surv(t2),
                        part_len = 0.5, c = 500, seed = 1))
  r <- quiet(BSBHaz(init, iter = 700, burn_in = 450, omega_d = 1, gamma_d = 1,
                    seed = 1))
  # the truncated sampler stayed far below the true value, 2
  expect_gt(mean(r$lambda1[1, ]), 1.3)
  expect_lt(mean(r$lambda1[1, ]), 3)
})

test_that("CCuMRes accepts different numbers of covariates in covs.x and covs.y", {
  set.seed(1)
  n <- 60
  d <- data.frame(t = pmin(rexp(n, .3), 8), s = rbinom(n, 1, .8),
                  a = rnorm(n), b = rnorm(n))
  fit <- function(x, y) quiet(CCuMRes(d, covs.x = x, covs.y = y, K = 5, iterations = 60))
  M <- fit(c("a", "b"), "a")
  expect_equal(ncol(extract(M, c("simulations", "Theta"))), 2)
  expect_equal(ncol(extract(M, c("simulations", "Delta"))), 1)
  # predictions also work, with the covariates actually used
  expect_no_error(quiet(CCuPloth(M, new_obs = d[1:2, c("a", "b")])))
  M <- fit("a", c("a", "b"))
  expect_equal(ncol(extract(M, c("simulations", "Delta"))), 2)
  expect_no_error(quiet(CCuPloth(M, new_obs = d[1:2, c("a", "b")])))
})

test_that("CCuLambdaSumm does not depend on the column order of the new data", {
  set.seed(1)
  n <- 60
  d <- data.frame(t = pmin(rexp(n, .3), 8), s = rbinom(n, 1, .8),
                  a = rnorm(n), b = rnorm(n))
  M <- quiet(CCuMRes(d, K = 5, iterations = 60))
  summ <- function(cols) {
    set.seed(1)
    quiet(CCuLambdaSumm(M, new = d[1:2, cols]))
  }
  a <- summ(c("a", "b"))
  b <- summ(c("b", "a"))
  expect_equal(extract(a, "SUM.h"), extract(b, "SUM.h"))
  expect_equal(extract(a, "SUM.S"), extract(b, "SUM.S"))
})

test_that("CuUpdLambda gives no exposure to any interval after z", {
  set.seed(1)
  L <- replicate(4000, CuUpdLambda(rep(1, 5), rep(1, 5), rep(0, 4), rep(0, 4),
                                   rep(0, 5), rep(9, 5), z = 2))
  expect_equal(rowMeans(L), c(0.1, 0.1, 1, 1, 1), tolerance = 0.06)
})

test_that("the partition always reaches the longest time", {
  for (mx in c(1:60, 100)) for (K in 3:50) {
    tao <- Tao(mx, 1, type.t = 3, K = K, utao = NULL)
    if (length(tao) != K + 1 || tao[K + 1] != mx) fail(paste("max", mx, "K", K))
  }
  expect_equal(sum(NM(c(5, 30, 60), rep(1, 3), 3, 11, NULL)$n), 3)
})

test_that("events at time 0 are counted in the first interval", {
  expect_equal(NM(0:3, rep(1, 4), 3, 3, NULL)$n, c(2, 1, 1))
  expect_equal(BeNM(0:3, rep(1, 4))$n, c(2, 1, 1))
})

test_that("CuMRes with type.c = 1 uses c = 0 (independence)", {
  data(crm3, package = "BGPhazard", envir = environment())
  fit <- function(...) {
    utils::capture.output(M <- suppressMessages(
      CuMRes(crm3$times, crm3$delta, K = 5, type.c = 1, iterations = 60, ...)))
    M
  }
  expect_no_warning(M <- fit())
  expect_true(all(extract(M, c("simulations", "C")) == 0))
  expect_true(all(extract(M, c("simulations", "U")) == 0))
  expect_warning(M <- fit(c.r = rep(1, 4)), "redefined")
  expect_true(all(extract(M, c("simulations", "C")) == 0))
})

test_that("CCuMRes updates lambda with the exposure given the current z", {
  set.seed(1)
  n <- 40
  d <- data.frame(t = pmin(rexp(n, .3), 8), s = rbinom(n, 1, .7), a = rnorm(n))
  W <- z <- NULL
  ok <- logical(0)
  upd_z <- CCuUpdZ
  upd_lambda <- UpdLambda
  local_mocked_bindings(
    CCuUpdZ = function(times, tao, lambda, W, ...) {
      W <<- W
      z <<- upd_z(times, tao, lambda, W, ...)
      z
    },
    UpdLambda = function(alpha, beta, c.r, u.r, n, m) {
      expected <- Reduce(`+`, Map(function(w, zi) w * (seq_along(w) <= zi), W, z))
      ok <<- c(ok, isTRUE(all.equal(as.numeric(m), as.numeric(expected))))
      upd_lambda(alpha, beta, c.r, u.r, n, m)
    }
  )
  quiet(CCuMRes(d, K = 5, iterations = 50))
  expect_length(ok, 50)
  expect_true(all(ok))
})
