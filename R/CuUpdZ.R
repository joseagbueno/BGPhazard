CuUpdZ <-
  function(mu, m, lambda.r, k.star) {
    k <- length(lambda.r)
    if (k.star >= k) return(k)
    z <- seq.int(k.star, k)
    # log of the (unnormalised) full conditional of Z, for every candidate z
    logfz <- (z - 1) * log(mu) - lgamma(z) - cumsum(m * lambda.r)[z]
    # normalise on the log scale (log-sum-exp), so no big-number arithmetic is needed
    prob <- exp(logfz - max(logfz))
    sample(x = z, size = 1, prob = prob / sum(prob))
  }
