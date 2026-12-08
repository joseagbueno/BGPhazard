# W is the n x K weight matrix from CCuWmat().
CCuUpdZ <- function(times, tao, lambda, W, delta.r, y, k_i) {
  n <- nrow(W)
  ks <- seq_along(lambda)
  s <- as.vector(y %*% delta.r)
  # log of the unnormalised full conditional of z_i over k = 1..K, row i
  logp <- -t(apply(sweep(W, 2, lambda, "*"), 1, cumsum)) +
    (-exp(s) + outer(s, ks - 1) - matrix(lgamma(ks), nrow = n, ncol = length(ks), byrow = TRUE))
  p <- exp(logp) * outer(k_i, ks, "<=")
  vapply(seq_len(n), function(i) sample(x = ks, size = 1, prob = p[i, ]), integer(1))
}
