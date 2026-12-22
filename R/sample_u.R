# Nothing here is exported

# log_density_u -----------------------------------------------------------

# Computes the proportional log-density of u
log_density_u <- function(u, l_k, l_k1, alpha, beta, c, index) {
  # index = 0 if u is the last, 1 in any other case

  u * (log(c) + index * log(c + beta) + log(l_k) + index * log(l_k1)) -
    lgamma(u + 1) - lgamma(alpha + u) * index

}


# prob_u ------------------------------------------------------------------

# Creates the distribution function for u: a list with the support `u` and the
# cumulative probabilities `cdf`
prob_u <- function(l, l1, alpha, beta, c, index) {

  mode <- if (index == 0) {
    c * l
  } else {
    latent_mode(log(c) + log(c + beta) + log(l) + log(l1), alpha)
  }
  u <- count_grid(mode)
  log_p <- log_density_u(u, l, l1, alpha, beta, c, index)
  p <- exp(log_p - max(log_p))

  return(list(u = u, cdf = cumsum(p) / sum(p)))

}


# sample_u ----------------------------------------------------------------

# Samples a single scalar observation. For use in purrr::pmap.
sample_u <- function(l, l1, alpha, beta, c, index_indicator) {

  distribution <- prob_u(l, l1, alpha, beta, c, index_indicator)
  unif <- stats::runif(n = 1)
  index <- min(sum(unif > distribution$cdf) + 1, length(distribution$u))

  return(distribution$u[index])

}
