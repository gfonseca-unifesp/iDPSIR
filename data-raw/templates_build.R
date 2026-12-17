# =====================================================
# Empty templates - build script
# =====================================================
# Writes templates/factors_template.csv and templates/links_template.csv
# (header only) from TEMPLATE_FACTOR_COLUMNS / TEMPLATE_LINK_COLUMNS
# (R/io.R), the same columns the app's "Empty templates" links download.
# The column dictionary is templates/README.md (written by hand).
# Run from the repository root:  Rscript data-raw/templates_build.R

source("R/io.R")
dir.create("templates", showWarnings = FALSE)
write_template_csv("factors", "templates/factors_template.csv")
write_template_csv("links", "templates/links_template.csv")
message("Written: templates/factors_template.csv, templates/links_template.csv")
