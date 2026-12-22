Tao <-
function(times, delta, type.t, K, utao) {
  t.unc <- sort(times[delta  ==  1])
  if (type.t == 1) {
    n <- length(t.unc)
    if (n > K) {
      # Quantile 1 of t.unc is max(t.unc); if the longest time is uncensored
      # that equals max(times) and the last interval has zero length.
      probs <- if (max(times) > max(t.unc)) (1:(K-1)) / (K-1) else (1:(K-1)) / K
      tao <- c(0, quantile(x = t.unc, probs = probs, names = FALSE), max(times))
      if (length(unique(tao)) != length(tao)) {
        warning("Too many repeated observations. Zero-length intervals may
                appear.")
      }
    } else {
      stop (paste("The partition length (", K,") must be smaller than the number 
                  of uncensored times (", n, ").", sep = ""))
    }
  }
  if (type.t == 2) {
    tao <- utao
  }
  if (type.t  ==  3) {
    K.t2 <- ceiling(max(times))
    # Not seq(by = K.t2 / K): rounding could leave the last break below max(times)
    tao <- K.t2 * seq.int(0, K) / K
  }
  return(tao)
}
