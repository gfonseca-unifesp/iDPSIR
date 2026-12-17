# Revisao 3 (16/12): empty CSV templates (repository and app download).

test_that("templates/*.csv match the columns the app writes", {
  root <- test_path("..", "..")
  for (k in c("factors", "links")) {
    f <- tempfile(fileext = ".csv")
    write_template_csv(k, f)
    expect_identical(readLines(f), readLines(file.path(root, "templates", paste0(k, "_template.csv"))), info = k)
  }
})

test_that("template columns are all known to the importer", {
  expect_true(all(TEMPLATE_FACTOR_COLUMNS %in% get_known_dpsir_node_fields()))
  expect_true(all(TEMPLATE_LINK_COLUMNS %in% get_known_dpsir_edge_fields()))
})

test_that("a filled-in template imports and builds", {
  fn <- tempfile(fileext = ".csv"); fe <- tempfile(fileext = ".csv")
  write_template_csv("factors", fn); write_template_csv("links", fe)
  cat('"D1","Fishing effort","Driver",,,,,,,,,,,\n', file = fn, append = TRUE)
  cat('"P1","Catch","Pressure",,,,,,,,,,,\n', file = fn, append = TRUE)
  cat('"S1","Fish stock","State",,,,,,,,,,,\n', file = fn, append = TRUE)
  cat('"I1","Fisher income","Impact",,,,,,,,,"welfare",0.5,\n', file = fn, append = TRUE)
  cat('"D1","P1","positive","strong",,,,,,\n', file = fe, append = TRUE)
  cat('"P1","S1","negative",,,,,,,\n', file = fe, append = TRUE)
  cat('"S1","I1","positive","weak",,,,,"literature","test"\n', file = fe, append = TRUE)
  imp <- import_matrices(fn, fe)
  g <- build_igraph(imp$nodes, imp$edges)
  expect_equal(igraph::vcount(g), 4)
  expect_equal(igraph::ecount(g), 3)
  expect_equal(nrow(missing_links(g)), 0)
})
