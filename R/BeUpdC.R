BeUpdC <-
  function(alpha, beta, Pi.r, u.r, epsilon) {
    ck <- 50
    K <- length(Pi.r)
    idx <- seq_len(K - 1)
    j <- seq.int(0, ck)
    u <- u.r[idx]
    id <- outer(j, u, "+")                      # (ck + 1) x (K - 1): candidates u..u+ck
    a1 <- alpha[idx + 1] + beta[idx + 1]
    b1 <- beta[idx + 1]
    probs <- (lgamma(outer(rep(1, ck + 1), a1) + id) -
                lgamma(outer(rep(1, ck + 1), b1) + id - rep(u, each = ck + 1)) -
                lgamma(id - rep(u, each = ck + 1) + 1)) +
      id * rep(log(epsilon) + log(1 - Pi.r[idx]) + log(1 - Pi.r[idx + 1]), each = ck + 1)
    probs <- exp(probs)
    vapply(idx, function(i) as.integer(sample(x = id[, i], size = 1, prob = probs[, i])), integer(1))
  }
