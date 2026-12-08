# Rprof summary for one sampler: Rscript perf/profile.R CuMRes
suppressMessages(devtools::load_all(quiet = TRUE))
which <- commandArgs(TRUE)[1]
q <- function(e) { utils::capture.output(r <- suppressWarnings(suppressMessages(e))); r }
data(gehan); data(crm3); data(BMTKleinbook)
t6 <- gehan$time[gehan$treat == "6-MP"]; d6 <- gehan$cens[gehan$treat == "6-MP"]
cc <- c("tTransplant", "hodgkin", "karnofsky", "waiting")
set.seed(7); n <- 100
sim <- data.frame(t = rexp(n), d = rbinom(n, 1, .8), x1 = runif(n), x2 = runif(n))
f <- switch(which,
  GaMRes  = function() GaMRes(t6, d6, type.t = 3, K = 20, iterations = 1000),
  BeMRes  = function() BeMRes(t6, d6, iterations = 1000),
  CuMRes  = function() CuMRes(crm3$times, crm3$delta, type.t = 3, K = 20, iterations = 1000),
  CGaMRes = function() CGaMRes(sim, K = 10, iterations = 500),
  CCuMRes = function() CCuMRes(BMTKleinbook, covs.x = cc, covs.y = cc, type.t = 3, K = 10, iterations = 300))
set.seed(1); tf <- tempfile()
Rprof(tf, interval = 0.01); q(f()); Rprof(NULL)
s <- summaryRprof(tf)
cat("== by.total (top 25)\n"); print(head(s$by.total, 25))
cat("== by.self (top 15)\n"); print(head(s$by.self, 15))
