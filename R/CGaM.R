CGaM <-
  function(times, tao, K, covar, theta) {
    n <- length(times)
    eta <- as.vector(exp(covar[seq_len(n), , drop = FALSE] %*% theta))
    t.mat <- matrix(times, nrow = n, ncol = K)
    lo <- matrix(tao[seq_len(K)], nrow = n, ncol = K, byrow = TRUE)
    hi <- matrix(tao[seq_len(K) + 1], nrow = n, ncol = K, byrow = TRUE)
    # interval k is fully elapsed (hi < t) or partly elapsed (lo < t <= hi)
    colSums(eta * ((hi < t.mat) * (hi - lo) + (lo < t.mat & t.mat <= hi) * (t.mat - lo)))
  }
