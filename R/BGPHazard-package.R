#' BGPhazard: Bayesian nonparametric inference in survival analysis
#'
#' Bayesian nonparametric estimation of hazard rates for survival data, based
#' on Markov gamma and beta processes (gamma, beta, Cox-gamma and cure-rate
#' models) and a semiparametric bivariate model.
#'
#' @section Simulating functions:
#' The simulating functions (\code{GaMRes}, \code{BeMRes}, \code{CGaMRes},
#' \code{CuMRes}, \code{CCuMRes}, \code{BSBHaz}) run the Gibbs samplers for the
#' Bayesian survival models described by Nieto-Barajas and Walker (2002),
#' Nieto-Barajas (2003) and Nieto-Barajas and Yin (2008).
#'
#' @section Diagnostic functions:
#' The diagnostic functions (\code{GaPlotDiag}, \code{BePlotDiag}, ...) draw
#' convergence diagnostics for the simulated parameters.
#'
#' @section Result functions:
#' The result functions (\code{GaPloth}, \code{BePloth}, ...) plot the
#' estimated hazard and survival functions of each model.
#'
#' @importFrom magrittr %>% %<>%
#' @importFrom rlang !! !!!
#' @importFrom stats acf as.formula dgamma dnorm median quantile rbeta rgamma rnorm runif time
#' @importFrom utils data
"_PACKAGE"

utils::globalVariables(c("name", "V1", "V2","lower","upper","S^(t)","h.est","surv",".x","value","x","y","times","."))

