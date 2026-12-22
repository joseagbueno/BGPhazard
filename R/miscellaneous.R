# Nothing here is exported

# partition ---------------------------------------------------------------

# Creates the time interval partition
partition <- function(t, int_len) {
  
  last <- ifelse(max(t) %% int_len == 0, max(t), max(t) + int_len)
  seq(from = 0, to = last, by = int_len)
  
}


# partition_location ------------------------------------------------------

# Returns the interval of the partition in which t is located
partition_location <- function(t, partition) {
  
  lt <- length(t)
  t_loc <- rep(0, times = lt)
  
  for (i in 1:lt) {
    j <- 1
    while(t[i] > partition[j + 1] & j < length(partition)) {
      j <- j + 1
    }
    t_loc[i] <- j
  }
  
  return(t_loc)
  
}


# partition_count ---------------------------------------------------------

# Count how many times are at each interval
partition_count <- function(t, partition) {
  
  t_loc <- partition_location(t, partition)
  counts <- rep(0, times = (length(partition) - 1))
  
  for (i in 1:length(counts)) {
    counts[i] <- sum(t_loc == i)
  }
  
  return(counts)
  
}


# cum_h -------------------------------------------------------------------

# Compute the cumulative hazard H(t)
cum_h <- function(t, partition, lambda) {
  
  cumhaz <- vector(mode = "double", length = length(t))
  int_len <- partition[2] - partition[1]
  index <- partition_location(t, partition)
  
  for (i in 1:length(t)) {
    loc <- index[i]
    if (loc > length(lambda)) {
      loc <- length(lambda)
    }
    cum <- 0
    if (loc > 1) {
      cum <- sum(lambda[1:(loc - 1)]) * int_len
    }
    cumhaz[i] <- cum + (t[i] - partition[loc]) * lambda[loc]
  }
  
  return(cumhaz)
  
}

# Replacement for the deprecated purrr::cross2(): every pair list(x, y), with
# `.x` varying fastest. Tibbles/data frames are crossed column by column.
cross_pairs <- function(.x, .y) {
  .x <- as.list(.x)
  .y <- as.list(.y)
  out <- vector("list", length(.x) * length(.y))
  k <- 1L
  for (j in seq_along(.y)) {
    for (i in seq_along(.x)) {
      out[[k]] <- list(.x[[i]], .y[[j]])
      k <- k + 1L
    }
  }
  out
}


# cbind_cols ---------------------------------------------------------------

# Binds a list of equal-length vectors into a tibble with columns named
# ...1, ...2, ... Replaces the superseded purrr::map_dfc() (same names).
cbind_cols <- function(l) {
  tibble::as_tibble(do.call(cbind, l), .name_repair = ~paste0("...", seq_along(.x)))
}


# latent_mode / count_grid --------------------------------------------------

# Mode of the latent count u with P(u) proportional to
# exp(u * lx) / (gamma(u + 1) * gamma(alpha + u))
latent_mode <- function(lx, alpha) {
  a <- alpha - 1
  max(0, (sqrt(a^2 + 4 * exp(lx)) - a) / 2)
}

# Integers that hold practically all the mass of a count whose mode is `mode`
# and whose standard deviation is at most about sqrt(mode). A fixed upper limit
# would truncate u, and bias the hazards downwards, when c * lambda is large.
count_grid <- function(mode) {
  half <- 10 * sqrt(mode)
  seq(max(0, floor(mode - half - 50)), ceiling(mode + half + 100))
}
