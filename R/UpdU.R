UpdU <-
  function(alpha, beta, c.r, lambda.r) {
    uk <- 100
    ind <- which(c.r != 0)
    u <- rep(0,length(c.r))
    if(length(ind)>0){
      us <- seq.int(0, uk)
      # one column per index k: unnormalised log-probabilities of u = 0..uk
      a <- log(c.r[ind]) + log(c.r[ind] + beta[ind + 1]) + log(lambda.r[ind]) + log(lambda.r[ind + 1])
      aux_u <- exp(outer(us, a) - (lgamma(us + 1) + lgamma(outer(us, alpha[ind + 1], "+"))))
      u[ind] <- vapply(seq_along(ind), function(j) sample(x = us, size = 1, prob = aux_u[, j]), numeric(1))
    }
    return(u)
  }
