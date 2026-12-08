# Timing harness for the samplers. Run from the package root:
#   Rscript perf/bench.R [label]
# Best of 3 runs per sampler. Appends a row per sampler to perf/results.csv.
suppressMessages(devtools::load_all(quiet = TRUE))
label <- commandArgs(TRUE)[1]; if (is.na(label)) label <- "run"
q <- function(e) { utils::capture.output(r <- suppressWarnings(suppressMessages(e))); r }
data(gehan); data(crm3); data(BMTKleinbook)
t6 <- gehan$time[gehan$treat == "6-MP"]; d6 <- gehan$cens[gehan$treat == "6-MP"]
cc <- c("tTransplant", "hodgkin", "karnofsky", "waiting")
set.seed(7); n <- 100
sim <- data.frame(t = rexp(n), d = rbinom(n, 1, .8), x1 = runif(n), x2 = runif(n))
t1 <- survival::Surv(rexp(30)); t2 <- survival::Surv(rexp(30))
jobs <- list(
  GaMRes  = function() GaMRes(t6, d6, type.t = 3, K = 20, iterations = 1000),
  BeMRes  = function() BeMRes(t6, d6, iterations = 1000),
  CuMRes  = function() CuMRes(crm3$times, crm3$delta, type.t = 3, K = 20, iterations = 1000),
  CGaMRes = function() CGaMRes(sim, K = 10, iterations = 500),
  CCuMRes = function() CCuMRes(BMTKleinbook, covs.x = cc, covs.y = cc, type.t = 3, K = 10, iterations = 300),
  BSBHaz  = function() BSBHaz(q(BSBInit(t1 = t1, t2 = t2, seed = 0)), iter = 100, omega_d = 2, gamma_d = 10, seed = 10)
)
res <- do.call(rbind, lapply(names(jobs), function(nm) {
  el <- min(vapply(1:3, function(i) { set.seed(1); system.time(q(jobs[[nm]]()))[["elapsed"]] }, 0))  # best of 3
  data.frame(label = label, sampler = nm, seconds = round(el, 2))
}))
print(res)
write.table(res, "perf/results.csv", sep = ",", row.names = FALSE,
            col.names = !file.exists("perf/results.csv"), append = file.exists("perf/results.csv"))
