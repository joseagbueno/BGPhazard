# Smoke tests: every plotting/diagnostic entry point runs on small inputs.
# Skipped on CRAN to keep check time down; CI runs them.
skip_on_cran()

quiet <- function(expr) {
  utils::capture.output(res <- suppressWarnings(suppressMessages(expr)))
  res
}

data(crm3, package = "BGPhazard")
data(BMTKleinbook, package = "BGPhazard")
cc <- c("tTransplant", "hodgkin", "karnofsky", "waiting")

test_that("Cure-rate models: Ploth and PlotDiag run", {
  pdf(NULL)
  on.exit(dev.off())
  set.seed(1)
  Mc <- quiet(CuMRes(crm3$times, crm3$delta, type.t = 3, K = 8,
                     iterations = 100, burn.in = 10, thinning = 1))
  expect_no_error(quiet(print(CuPloth(Mc))))
  expect_no_error(quiet(print(CuPloth(Mc, type.h = "segment", intervals = FALSE))))
  expect_s3_class(quiet(CuPlotDiag(Mc, variable = "Lambda", pos = 1)), "gtable")

  set.seed(2)
  Mcc <- quiet(CCuMRes(BMTKleinbook, covs.x = cc, covs.y = cc, type.t = 3, K = 6,
                       iterations = 100, burn.in = 10, thinning = 1))
  expect_s3_class(quiet(CCuPlotDiag(Mcc, variable = "Lambda", pos = 1)), "gtable")
  expect_no_error(quiet(print(CCuPloth(Mcc))))
})

test_that("BSBHaz summaries and plots run for every variable", {
  pdf(NULL)
  on.exit(dev.off())
  t1 <- survival::Surv(c(1, 2, 3, 4, 5, 6))
  t2 <- survival::Surv(c(2, 1, 4, 3, 6, 5))
  init <- quiet(BSBInit(t1 = t1, t2 = t2, seed = 0))
  S <- quiet(BSBHaz(init, iter = 30, omega_d = 2, gamma_d = 10, seed = 10))
  for (v in c("omega1", "omega2", "lambda1", "lambda2", "gamma", "s1", "s2")) {
    expect_no_error(quiet(BSBSumm(S, variable = v)))
  }
  for (v in c("lambda1", "lambda2", "s1", "s2")) {
    expect_no_error(quiet(print(BSBPlotSumm(S, v))))
  }
  for (v in c("omega1", "gamma", "lambda1")) {
    expect_no_error(quiet(print(BSBPlotDiag(S, variable = v, type = "ergodic_means"))))
  }
})
