#' Recurrent infection of kidney catheters
#'
#' Data on the recurrent times to infection, at the point of insertion of the
#' catheter, for kidney patients using portable dialysis equipment. Catheters
#' may be removed for reasons other than infection, in which case the
#' observation is censored. Each patient has exactly 2 observations. Only sex
#' was kept as an explanatory variable.
#'
#' The raw file and the script that builds this data set are in `data-raw/` of
#' the source repository (not part of the installed package).
#'
#' @format A data frame with 38 rows and 6 variables:
#' \describe{
#'   \item{id}{patient ID}
#'   \item{t1,t2}{times to infection}
#'   \item{delta1,delta2}{censorship indicators (1 = exact, 0 = right-censored)}
#'   \item{sex}{0 = female, 1 = male}
#'   }
#' @source \url{https://www.mayo.edu/research/documents/kidneyhtml/doc-10027569}
#' @references McGilchrist, C. A. and Aisbett, C. W. (1991). Regression with
#'   frailty in survival analysis. \emph{Biometrics}, \strong{47}, 461-466.
#' @examples
#' data(KIDNEY)
#' head(KIDNEY)
"KIDNEY"

#' Times to death or relapse after bone marrow transplant
#'
#' Times to death or relapse (in days) for patients with bone marrow
#' transplants for Hodgkin and non-Hodgkin lymphoma. Collected on 43 bone
#' marrow transplant patients at The Ohio State University Bone Marrow
#' Transplant Unit. Details of the study can be found in Avalos et al. (1993).
#'
#' @format A data frame with 43 observations and 6 variables:
#' \describe{
#'   \item{times}{time to death or relapse in days}
#'   \item{delta}{status indicator: 1 = death or relapse, 0 = otherwise}
#'   \item{tTransplant}{allogeneic transplant from an HLA match sibling donor
#'     (1) or an autogeneic transplant (0)}
#'   \item{hodgkin}{Hodgkin disease (1) or non-Hodgkin lymphoma (0)}
#'   \item{karnofsky}{the pretransplant Karnofsky score}
#'   \item{waiting}{waiting time to transplant}
#' }
#' @source Klein, J. P. and Moeschberger, M. L. (2003). \emph{Survival
#'   analysis: techniques for censored and truncated data}. Springer.
#' @references Copelan, E. A., Biggs, J. C., Thompson, J. M., Crilley, P.,
#'   Szer, J., Klein, J. P., Kapoor, N., Avalos, B. R., Cunningham, I.,
#'   Atkinson, K., Downs, K., Harmon, G. S., Daly, M. B., Brodsky, I., Bulova,
#'   S. I. and Tutschka, P. J. (1991). Treatment for acute myelocytic leukemia
#'   with allogeneic bone marrow transplantation following preparation with
#'   Bu/Cy. \emph{Blood}, \strong{78}, 838-843.
#' @examples
#' data(BMTKleinbook)
#' \donttest{
#' covs <- c("tTransplant", "hodgkin", "karnofsky", "waiting")
#' fit <- CCuMRes(BMTKleinbook, covs.x = covs, covs.y = covs, type.t = 3,
#'                K = 10, iterations = 100, burn.in = 10, thinning = 1)
#' }
"BMTKleinbook"

#' Simulated data from a cure rate model
#'
#' Simulated data from the proportional hazards cure rate model of Yakovlev and
#' Tsodikov (1996), taking a baseline density with bounded support: a
#' triangular distribution Tri(a, c, b), which puts probability one on the
#' interval [a, b] with the mode at c. Here a = 0, c = 1 and b = 4. The
#' censoring time was generated independently from a uniform distribution to
#' give a 30\% censoring rate. The sample size is n = 100 and the cure
#' proportion is exp(-theta) = 0.2.
#'
#' @format A data frame with 100 observations and 2 variables:
#' \describe{
#'   \item{times}{simulated time}
#'   \item{delta}{simulated status indicator (1 = event, 0 = censored)}
#' }
#' @source Nieto-Barajas, L. E. and Yin, G. (2008). Bayesian semiparametric
#'   cure rate model with an unknown threshold. \emph{Scandinavian Journal of
#'   Statistics}, \strong{35}, 540-556.
#' @references Yakovlev, A. Y. and Tsodikov, A. D. (1996). \emph{Stochastic
#'   models of tumor latency and their biostatistical applications}. World
#'   Scientific.
#' @examples
#' data(crm3)
#' \donttest{
#' fit <- CuMRes(crm3$times, crm3$delta, type.t = 3, K = 10, iterations = 200,
#'               burn.in = 20, thinning = 1)
#' }
"crm3"

#' Times of remission of leukemia patients (Gehan)
#'
#' Freireich et al. (1963) report the results of a clinical trial of the drug
#' 6-mercaptopurine (6-MP) versus a placebo (control) in 42 children with acute
#' leukemia. The trial was conducted at 11 American hospitals by matching pairs
#' of patients at a given hospital by remission status (complete or partial)
#' and randomizing within the pair to either 6-MP or placebo maintenance
#' therapy. Patients were followed until their leukemia returned (relapse) or
#' until the end of the study (in weeks). The data were taken from Klein and
#' Moeschberger (2003); the same data are available as `MASS::gehan`.
#'
#' @format A data frame with 42 observations and 4 variables:
#' \describe{
#'   \item{pair}{pair index}
#'   \item{time}{remission time in weeks}
#'   \item{cens}{status indicator: 1 = relapse, 0 = censored}
#'   \item{treat}{treatment: `"control"` or `"6-MP"`}
#' }
#' @source Klein, J. P. and Moeschberger, M. L. (2003). \emph{Survival
#'   analysis: techniques for censored and truncated data}. Springer.
#' @references Freireich, E. J., et al. (1963). The effect of
#'   6-mercaptopurine on the duration of steroid-induced remissions in acute
#'   leukemia: a model for evaluation of other potentially useful therapy.
#'   \emph{Blood}, \strong{21}(6), 699-716.
#' @examples
#' data(gehan)
#' \donttest{
#' times <- gehan$time[gehan$treat == "6-MP"]
#' delta <- gehan$cens[gehan$treat == "6-MP"]
#' fit <- GaMRes(times, delta, K = 8, iterations = 300)
#' GaPloth(fit)
#' }
"gehan"

#' Survival times of patients with leukemia (Feigl and Zelen)
#'
#' Survival times of 33 patients with leukemia (Feigl and Zelen, 1965). Times
#' are measured in weeks from diagnosis. The reported covariates are the white
#' blood cell count (WBC) and a binary variable AG that indicates a positive or
#' negative test related to the white blood cell characteristics. Three of the
#' observations were censored. The data were taken from Lawless (2003).
#'
#' @format A data frame with 33 observations and 4 variables:
#' \describe{
#'   \item{time}{weeks from diagnosis}
#'   \item{delta}{status indicator: 0 = censored}
#'   \item{AG}{result of the test related to the white blood cell
#'     characteristics (1 = AG-positive, 2 = AG-negative)}
#'   \item{wbc}{white blood cell count in thousands}
#' }
#' @source Lawless, J. F. (2003). \emph{Statistical Models and Methods for
#'   Lifetime Data}. Wiley.
#' @references Feigl, P. and Zelen, M. (1965). Estimation of exponential
#'   survival probabilities with concomitant information. \emph{Biometrics},
#'   \strong{21}, 826-838.
#' @examples
#' data(leukemiaFZ)
#' \donttest{
#' dat <- leukemiaFZ
#' dat$wbc <- log(dat$wbc)
#' fit <- CGaMRes(dat, K = 10, iterations = 100, thinning = 1)
#' }
"leukemiaFZ"

#' Death times of psychiatric patients (Woolson)
#'
#' Woolson (1981) reported survival data on 26 psychiatric inpatients admitted
#' to the University of Iowa hospitals during the years 1935-1948. This sample
#' is part of a larger study of psychiatric inpatients discussed by Tsuang and
#' Woolson (1977); the same data are available as `KMsurv::psych`.
#'
#' @format A data frame with 26 observations and 4 variables:
#' \describe{
#'   \item{sex}{patient sex: 1 = male, 2 = female}
#'   \item{age}{age at first admission to the hospital}
#'   \item{time}{years of follow-up}
#'   \item{death}{patient status at the follow-up time: 0 = alive, 1 = dead}
#' }
#' @source Klein, J. P. and Moeschberger, M. L. (2003). \emph{Survival
#'   analysis: techniques for censored and truncated data}. Springer.
#' @references Tsuang, M. T. and Woolson, R. F. (1977). Mortality in patients
#'   with schizophrenia, mania and depression. \emph{British Journal of
#'   Psychiatry}, \strong{130}, 162-166.
#'
#'   Woolson, R. F. (1981). Rank tests and a one-sample log rank test for
#'   comparing observed survival data to a standard population.
#'   \emph{Biometrics}, \strong{37}, 687-696.
#' @examples
#' data(psych)
#' \donttest{
#' fit <- BeMRes(psych$time, psych$death, iterations = 300, burn.in = 30,
#'               thinning = 1)
#' }
"psych"
