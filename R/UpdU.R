UpdU <-
  function(alpha, beta, c.r, lambda.r) {
    ind <- which(c.r != 0)
    u <- rep(0,length(c.r))
    if(length(ind)>0){
      u[ind] <- purrr::map_dbl(ind,function(k) {
        lx <- log(c.r[k]) + log(c.r[k] + beta[k + 1]) +
          log(lambda.r[k]) + log(lambda.r[k + 1])
        grid <- count_grid(latent_mode(lx, alpha[k + 1]))
        lw <- grid * lx - (lgamma(grid + 1) + lgamma(alpha[k + 1] + grid))
        sample(x=grid, size=1, prob=exp(lw - max(lw)))
      })
    }
    return(u)
  }
