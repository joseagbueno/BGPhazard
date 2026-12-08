## Builds the `KIDNEY` data set from data-raw/kidney_data.csv.
## Run from the package root: source("data-raw/KIDNEY.R")
## Needs: readr, dplyr, tidyr, magrittr, usethis (development only, not
## dependencies of the package).
dt <- readr::read_csv("data-raw/kidney_data.csv")
KIDNEY <- dt |>
  dplyr::mutate(
    time = rep(c("t1", "t2"), times = nrow(dt) / 2),
    delta.name = rep(c("delta1", "delta2"), times = nrow(dt) / 2)
  ) |>
  dplyr::select(-c(age, disease, frailty)) |>
  tidyr::pivot_wider(
    names_from = c(time, delta.name),
    values_from = c(t, delta)
  ) |>
  magrittr::set_colnames(c("id", "sex", "t1", "t2", "delta1", "delta2")) |>
  dplyr::mutate(sex = dplyr::if_else(sex == 2, 0, sex))

usethis::use_data(KIDNEY, overwrite = TRUE)
