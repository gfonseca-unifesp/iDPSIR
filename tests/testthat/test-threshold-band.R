# Revisao 3 (16/12, D6): uncertainty band of a State's threshold.

band_net <- function(low = 90, high = 97) {
  nodes <- data.frame(id = c("D1", "P1", "S1", "I1", "R1"), label = c("Driver", "Pressure", "Stock", "Income", "Quota"),
                      dpsir_category = c("Driver", "Pressure", "State", "Impact", "Response"),
                      reference_value = c(NA, NA, 100, NA, NA), sd = c(NA, NA, 10, NA, NA),
                      threshold_level = c(NA, NA, 95, NA, NA), threshold_low = c(NA, NA, low, NA, NA),
                      threshold_high = c(NA, NA, high, NA, NA), stringsAsFactors = FALSE)
  edges <- data.frame(from = c("D1", "P1", "S1", "R1"), to = c("P1", "S1", "I1", "P1"),
                      interaction_type = c("positive", "negative", "negative", "negative"),
                      weight = c(0.8, 0.8, 0.8, 0.6), stringsAsFactors = FALSE)
  g <- build_igraph(nodes, edges)
  ids <- igraph::V(g)$name
  list(g = g, nodes = nodes, edges = edges,
       p_D = setNames(c(1, 0, 0, 0, 0), ids), p_R = setNames(c(0, 0, 0, 0, 0.3), ids))
}

test_that("the band is read in SD and flags deviations inside it", {
  x <- band_net()
  th <- state_thresholds(x$g)
  expect_equal(c(th$z_low, th$z, th$z_high), c(-1, -0.5, -0.3))
  gp <- state_gates(x$g, x$p_D)
  gn <- state_gates(x$g, x$p_D + x$p_R)
  expect_true(gp$open && gp$uncertain)      # -0.64: open, inside the band
  expect_true(!gn$open && gn$uncertain)     # -0.496: closed, still inside
  tt <- format_triggers_table(x$g, gp, gn)
  expect_equal(tt$`Threshold band`, "90 to 97")
  expect_equal(tt$After, "closed (within band)")
})

test_that("without a band nothing changes (gates, verdicts, confidence)", {
  x <- band_net(NA, NA)
  expect_false(state_gates(x$g, x$p_D)$uncertain)
  expect_null(resample_thresholds(x$g, 10, 42))
  expect_false("Threshold band" %in% names(format_triggers_table(x$g, state_gates(x$g, x$p_D), state_gates(x$g, x$p_D + x$p_R))))
  c0 <- sufficiency_confidence(x$g, x$p_D, x$p_R, n_simulations = 100)
  expect_false(attr(c0, "threshold_bands"))
})

test_that("the confidence draws the threshold within the band", {
  x <- band_net()
  y <- band_net(NA, NA)
  expect_equal(sufficiency(x$g, x$p_D, x$p_R)$net, sufficiency(y$g, y$p_D, y$p_R)$net)
  cb <- sufficiency_confidence(x$g, x$p_D, x$p_R, n_simulations = 200)
  c0 <- sufficiency_confidence(y$g, y$p_D, y$p_R, n_simulations = 200)
  expect_true(attr(cb, "threshold_bands"))
  expect_lt(cb$neutralized_pct, c0$neutralized_pct)
  d <- resample_thresholds(x$g, 500, 42)
  expect_true(all(d >= 90 & d <= 97))
})

test_that("Interpretation and Data needs point to the State inside its band", {
  x <- band_net()
  sc <- list(sufficiency_df = sufficiency(x$g, x$p_D, x$p_R), gates_pressure = state_gates(x$g, x$p_D),
             gates_net = state_gates(x$g, x$p_D + x$p_R), p_D = x$p_D, press = x$p_R)
  expect_true(any(grepl("Within the threshold's uncertainty band: Stock", interpret_scenario(x$g, sc)$messages)))
  dn <- data_needs(x$g, sc)
  expect_true("threshold_uncertain" %in% dn$type)
  expect_equal(dn$item[dn$type == "threshold_uncertain"], "Stock")
})

test_that("import checks the band against the level", {
  pf <- preflight_import_nodes(data.frame(id = c("S1", "S2"), label = c("a", "b"), dpsir_category = "State",
                                          reference_value = 100, threshold_level = c(95, NA),
                                          threshold_low = c(96, 90), stringsAsFactors = FALSE))
  expect_true(any(grepl("row 2: threshold_low must be at or below", pf$blocking)))
  expect_true(any(grepl("row 3: threshold_low needs a threshold_level", pf$blocking)))
  n <- normalize_dpsir_nodes(data.frame(id = "S1", label = "a", dpsir_category = "State", reference_value = 100,
                                        threshold_level = 95, threshold_high = 90, stringsAsFactors = FALSE))
  expect_true(is.na(n$threshold_high))
})

test_that("graph and figure draw closed links and links inside the band", {
  x <- band_net()
  gn <- state_gates(x$g, x$p_D + x$p_R)
  expect_equal(gate_edge_status(c("S1", "P1"), gn), c("band", ""))
  ed <- data.frame(from = c("S1", "P1"), to = c("I1", "S1"), color = "#000", dashes = FALSE, width = 2)
  ed <- apply_gate_styles(ed, gn)
  expect_equal(ed$color[1], GATE_BAND_COLOR)
  expect_true(ed$dashes[1])
  expect_true(any(grepl("threshold's band", add_gate_legend(build_edge_legend(), ed)$label)))
  v <- network_view(x$g, get_default_dpsir_schema(), gates = gn)
  expect_equal(sum(v$edge_gate == "band"), 1)
  f <- tempfile(fileext = ".png")
  export_figure(function() draw_network_static(x$g, get_default_dpsir_schema(), gates = gn), f, "png", 160,
                network_static_height_mm(x$g, get_default_dpsir_schema(), 160, 9, gates = gn), 96, 9)
  expect_true(file.exists(f))
})

test_that("the temporal level table says when the State enters the band", {
  x <- band_net()
  tr <- simulate_temporal_pair(x$g, x$p_D, x$p_R, windows = 10, stop_rule = "fixed", mode_D = "permanent", mode_R = "permanent")
  lt <- temporal_level_table(x$g, tr)
  expect_true("Inside the threshold band" %in% names(lt))
  expect_match(lt$`Inside the threshold band`[lt$Factor == "Stock"], "^window [0-9]+$")
})

test_that("the band survives a savepoint", {
  x <- band_net()
  f <- tempfile(fileext = ".idpsir.json")
  write_savepoint(build_savepoint(get_default_dpsir_schema(), x$nodes, x$edges), f)
  sp <- read_savepoint(f)
  expect_equal(sp$nodes$threshold_low[sp$nodes$id == "S1"], 90)
  expect_equal(sp$nodes$threshold_high[sp$nodes$id == "S1"], 97)
})
