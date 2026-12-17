# Revisao 3 (parecer MBD, 16/12): factors without the links their level
# needs are kept, reported and listed in Data needs.

ml_port_with_orphans <- function() {
  sp <- read_savepoint(test_path("..", "..", "docs", "example_port.idpsir.json"))
  n <- sp$nodes
  e <- sp$edges
  add <- function(n, id, lab, cat) { r <- n[1, ]; r[] <- NA; r$id <- id; r$label <- lab; r$dpsir_category <- cat; rbind(n, r) }
  n <- add(n, "S9", "Orphan state", "State")
  n <- add(n, "P9", "Orphan pressure", "Pressure")
  n <- add(n, "I9", "Unreached impact", "Impact")
  n <- add(n, "R9", "Idle response", "Response")
  e2 <- e[1, ]; e2$from <- "I9"; e2$to <- "R9"; e2$interaction_type <- "positive"
  list(g = build_igraph(n, rbind(e, e2), sp$schema), schema = sp$schema)
}

test_that("the paper's examples have no factor without its expected links", {
  for (f in c("example_port", "example_mangi", "example_gnanapragasam")) {
    sp <- read_savepoint(test_path("..", "..", "docs", paste0(f, ".idpsir.json")))
    g <- build_igraph(sp$nodes, sp$edges, sp$schema)
    expect_equal(nrow(missing_links(g)), 0, info = f)
    expect_null(missing_links_note(g))
  }
})

test_that("missing_links() reports each factor by what its level needs", {
  x <- ml_port_with_orphans()
  ml <- missing_links(x$g)
  expect_setequal(ml$id, c("S9", "P9", "I9", "R9"))
  expect_equal(ml$problem[ml$id == "S9"], "isolated")
  expect_equal(ml$problem[ml$id == "I9"], "no_incoming")
  expect_equal(ml$problem[ml$id == "R9"], "no_outgoing")
  expect_match(missing_links_note(x$g), "Orphan state \\(no links\\)")
})

test_that("Responses without an incoming Impact link are not flagged", {
  x <- ml_port_with_orphans()
  ml <- missing_links(x$g)
  expect_false(any(c("R1", "R2", "R3", "R4", "R5") %in% ml$id))
})

test_that("Data needs lists the missing links first, with and without a scenario", {
  x <- ml_port_with_orphans()
  dn <- data_needs(x$g)
  expect_equal(dn$type[1:4], rep("link_missing", 4))
  ids <- igraph::V(x$g)$name
  p_D <- setNames(as.numeric(ids == "P9" | ids == "D1"), ids)
  dn2 <- data_needs(x$g, list(p_D = p_D))
  expect_equal(dn2$type[1:4], rep("link_missing", 4))
  expect_true(all(format_data_needs(dn2)$Type[1:4] == "Factor without the expected link"))
})

test_that("the graph and the static figure mark the factors without links", {
  x <- ml_port_with_orphans()
  v <- network_view(x$g, x$schema)
  expect_equal(sort(igraph::V(x$g)$name[v$unlinked]), sort(c("S9", "P9", "I9", "R9")))
  nd <- data.frame(id = igraph::V(x$g)$name, color = "#000000", title = "", stringsAsFactors = FALSE)
  nd <- mark_unlinked_nodes(nd, x$g)
  expect_true(all(nd$`shapeProperties.borderDashes`[nd$id %in% c("S9", "P9", "I9", "R9")]))
  expect_false(any(nd$`shapeProperties.borderDashes`[nd$id == "D1"]))
  expect_equal(unique(nd$color[nd$id %in% c("S9", "P9")]), UNLINKED_NODE_COLOR)
  lg <- add_unlinked_legend(build_dpsir_legend(x$schema), nd)
  expect_true("Not linked (check)" %in% lg$label)
  f <- tempfile(fileext = ".png")
  export_figure(function() draw_network_static(x$g, x$schema), f, "png", 160,
                network_static_height_mm(x$g, x$schema, 160, 9), 96, 9)
  expect_true(file.exists(f))
})

test_that("the report lists the factors without links", {
  x <- ml_port_with_orphans()
  html <- as.character(build_full_report_html(x$schema, x$g))
  expect_match(html, "Factors without the expected links")
  expect_match(html, "Orphan state")
})
