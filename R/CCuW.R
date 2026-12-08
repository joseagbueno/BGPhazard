# Matrix of weights W[i, k]: contribution of interval k to the cumulative
# hazard of observation i (before multiplying by lambda_k), n x K.
CCuWmat <- function(theta, times, K, covar, tao, ind) {
  eta <- as.vector(exp(covar[seq_len(ind), , drop = FALSE] %*% theta))
  t.mat <- matrix(times[seq_len(ind)], nrow = ind, ncol = K)
  lo <- matrix(tao[-(K + 1)], nrow = ind, ncol = K, byrow = TRUE)
  hi <- matrix(tao[-1], nrow = ind, ncol = K, byrow = TRUE)
  eta * ((t.mat > hi) * hi + (t.mat > lo & t.mat <= hi) * t.mat - (t.mat > lo) * lo)
}

# Same weights as a list with one length-K vector per observation.
CCuW <- function(theta, times, K, covar, tao, ind) {
  w <- CCuWmat(theta, times, K, covar, tao, ind)
  lapply(seq_len(nrow(w)), function(i) w[i, ])
}
