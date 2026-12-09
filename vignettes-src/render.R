# Re-render the vignettes before every release.
# 1. Install the current package:   R CMD INSTALL .
# 2. Run this script from the package root: Rscript vignettes-src/render.R
# The HTML files are shipped as static vignettes (vignettes/*.html + *.html.asis),
# so CRAN does not need Quarto and does not re-run the code.
for (v in c("BGPhazard", "bivariate-model-example")) {
  quarto::quarto_render(file.path("vignettes-src", paste0(v, ".qmd")))
  file.copy(file.path("vignettes-src", paste0(v, ".html")),
            file.path("vignettes", paste0(v, ".html")), overwrite = TRUE)
  unlink(file.path("vignettes-src", paste0(v, ".html")))
}
