# Golden-value helpers: fixed-seed runs of every sampler, reduced to a numeric
# fingerprint (mean of each numeric element). Refactors must not change them.
# Regenerate on purpose with tests/testthat/golden/make-golden.R.

# Mean of every numeric leaf, keyed by its path (e.g. "simulations.Lambda").
fingerprint <- function(M) {
  vals <- if (inherits(M, "tbl_df") && all(c("name", "value") %in% names(M))) {
    stats::setNames(M$value, M$name)
  } else {
    M
  }
  walk <- function(x, path) {
    if (is.numeric(x) || is.logical(x)) {
      stats::setNames(mean(as.numeric(x), na.rm = TRUE), path)
    } else if (is.list(x)) {
      nms <- names(x)
      if (is.null(nms)) nms <- seq_along(x)
      unlist(lapply(seq_along(x), function(i) walk(x[[i]], paste(path, nms[i], sep = "."))))
    } else {
      NULL
    }
  }
  unlist(lapply(names(vals), function(n) walk(vals[[n]], n)))
}

golden_cases <- function() {
  quiet <- function(expr) {
    utils::capture.output(res <- suppressWarnings(suppressMessages(expr)))
    res
  }
  data("gehan", "crm3", "BMTKleinbook", package = "BGPhazard", envir = environment())
  t6 <- gehan$time[gehan$treat == "6-MP"]
  d6 <- gehan$cens[gehan$treat == "6-MP"]
  cc <- c("tTransplant", "hodgkin", "karnofsky", "waiting")
  sim <- function() {
    set.seed(7)
    n <- 40
    data.frame(t = rexp(n), d = rbinom(n, 1, 0.8), x1 = runif(n), x2 = runif(n))
  }
  list(
    GaMRes = function() {
      set.seed(1)
      quiet(GaMRes(t6, d6, type.t = 3, K = 5, type.c = 2, c.r = rep(1, 4),
                   iterations = 200, burn.in = 20, thinning = 2))
    },
    GaMRes_type4 = function() {
      set.seed(2)
      quiet(GaMRes(t6, d6, type.t = 3, K = 5, iterations = 200, burn.in = 20,
                   thinning = 2))
    },
    BeMRes = function() {
      set.seed(3)
      quiet(BeMRes(t6, d6, type.c = 1, iterations = 200, burn.in = 20,
                   thinning = 2))
    },
    CuMRes = function() {
      set.seed(4)
      quiet(CuMRes(crm3$times, crm3$delta, type.t = 3, K = 5, iterations = 200,
                   burn.in = 20, thinning = 2))
    },
    CGaMRes = function() {
      set.seed(5)
      quiet(CGaMRes(sim(), K = 5, iterations = 200, burn.in = 20, thinning = 2))
    },
    CCuMRes = function() {
      set.seed(6)
      quiet(CCuMRes(BMTKleinbook, covs.x = cc, covs.y = cc, type.t = 3, K = 10,
                    iterations = 100, burn.in = 10, thinning = 1))
    },
    BSBHaz = function() {
      t1 <- survival::Surv(c(1, 2, 3, 4, 5, 6))
      t2 <- survival::Surv(c(2, 1, 4, 3, 6, 5))
      init <- quiet(BSBInit(t1 = t1, t2 = t2, seed = 0))
      S <- quiet(BSBHaz(init, iter = 20, omega_d = 2, gamma_d = 10, seed = 10))
      # BSBHaz returns plain lists of draws
      S
    }
  )
}
