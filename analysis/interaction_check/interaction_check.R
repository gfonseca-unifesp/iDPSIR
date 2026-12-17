# =====================================================
# Interaction check - would non-additive effects change the verdicts?
# (Revisao 3, parecer MBD 16/12, decision D3: test before changing the app
# or the text)
# =====================================================
#
# The app propagates effects additively: a factor responds to
# beta_1 x_1 + beta_2 x_2 + ... (cumulative effects as a sum). Synergy and
# antagonism (Crain et al. 2008; Cote et al. 2016) are departures from that
# sum when two or more effects arrive together.
#
# Screening, not a model of the interaction: at every factor that receives
# two or more ACTIVE effects in a run (|beta_kj * x_k| > tol for at least
# two k), the joint effect is multiplied by (1 + m):
#   m > 0  synergy     (the joint effect is larger than the sum),
#   m < 0  antagonism  (smaller than the sum).
# Factors with a single active input are untouched, so m = 0 and every
# single-path effect reproduce the app exactly. Two forms:
#   "pressures" (main) - the PRESSURES' effects combine non-additively where
#       two or more of them meet (cumulative impacts); the response still
#       acts additively. Net = interacting pressure effect + additive
#       response effect (superposition on the gated matrix of each run).
#   "joint" - every joint effect is scaled, pressure and response alike,
#       with converging factors set per run. Scaling a sum keeps its sign,
#       so where pressure and response meet this cannot turn a net from
#       positive to negative: verdicts change only through other paths.
# The level is solved exactly: x = (I - F B)^-1 p, F = diag(1 + m at the
# converging factors). State triggers are kept as the additive reading sets
# them (gates of each run).
#
# Outputs (analysis/interaction_check/out/):
#   cases.csv     - per case x scenario x Impact x m: verdict and net;
#   cases_flips.csv, sim_flips.csv - share of verdicts that change;
#   summary.md    - the numbers for the decision.
#
# Run from the repository root:
#   Rscript analysis/interaction_check/interaction_check.R [N_sim]
# (N_sim simulated networks, default 1000; 0 skips them.)

INTERACTION_M <- c(-0.5, -0.25, 0.25, 0.5)
INTERACTION_TOL <- 1e-9

# Converging factors of one run: >= 2 active incoming effects.
converging_nodes <- function(B, x, tol = INTERACTION_TOL) {
  contrib <- sweep(B, 2, x, `*`)            # contrib[j, k] = B[j, k] * x_k
  rowSums(abs(contrib) > tol) >= 2
}

# Effect (level - push) under push p with joint effects scaled by (1 + m).
interaction_effect <- function(B, p, m) {
  n <- nrow(B)
  x_lin <- solve(diag(n) - B, as.numeric(p))
  conv <- converging_nodes(B, x_lin)
  FB <- B
  FB[conv, ] <- (1 + m) * B[conv, ]
  if (spectral_radius(FB) >= 1 - 1e-9) return(list(effect = rep(NA_real_, n), conv = conv, diverged = TRUE))
  x <- solve(diag(n) - FB, as.numeric(p))
  list(effect = setNames(x - as.numeric(p), rownames(B)), conv = setNames(conv, rownames(B)), diverged = FALSE)
}

# Sufficiency reading (worsening, net) with the interaction multiplier.
interaction_sufficiency <- function(g, p_D, p_R, m, mode = c("pressures", "joint"), tol = INTERACTION_TOL) {
  mode <- match.arg(mode)
  ids <- igraph::V(g)$name
  p_D <- align_press_vector(p_D, ids); p_R <- align_press_vector(p_R, ids)
  imp <- ids[has_role(g, "impact")]
  B <- effect_matrix(g)
  p_net <- p_D + p_R
  BD <- if (has_state_thresholds(g)) gated_effect_matrix(g, p_D, B) else B
  BN <- if (has_state_thresholds(g)) gated_effect_matrix(g, p_net, B) else B
  rD <- interaction_effect(BD, p_D, m)
  rN <- if (mode == "joint") interaction_effect(BN, p_net, m) else {
    a <- interaction_effect(BN, p_D, m)
    lin_R <- solve(diag(nrow(BN)) - BN, as.numeric(p_R)) - as.numeric(p_R)
    list(effect = a$effect + lin_R, conv = a$conv, diverged = a$diverged)
  }
  w <- rD$effect[imp]; net <- rN$effect[imp]; mit <- net - w
  status <- ifelse(is.na(w) | is.na(net), "diverged",
            ifelse(w <= tol,
                   ifelse(mit > tol, "worsened_by_response", ifelse(mit < -tol, "improved", "not_affected")),
                   ifelse(net <= tol, "neutralized",
                          ifelse(mit < -tol, "partial", ifelse(mit > tol, "worsened_by_response", "not_covered")))))
  data.frame(impact = imp, worsening = unname(w), net = unname(net), status = status,
             n_conv_D = sum(rD$conv), n_conv_N = sum(rN$conv),
             conv_impact_N = unname(rN$conv[imp]), stringsAsFactors = FALSE)
}

verdict3 <- function(status) {
  ifelse(status == "neutralized", "neutralized",
         ifelse(status %in% c("not_affected", "improved"), "not_affected",
                ifelse(status == "diverged", "diverged", "not_neutralized")))
}

# All m for one graph and scenario (m = 0 = the app's reading).
interaction_rows <- function(g, p_D, p_R) {
  base <- interaction_sufficiency(g, p_D, p_R, 0)
  do.call(rbind, lapply(c("pressures", "joint"), function(mode) do.call(rbind, lapply(INTERACTION_M, function(m) {
    r <- interaction_sufficiency(g, p_D, p_R, m, mode)
    data.frame(impact = r$impact, mode = mode, m = m, status0 = base$status, status = r$status,
               v3_0 = verdict3(base$status), v3 = verdict3(r$status),
               net0 = base$net, net = r$net, worsening0 = base$worsening,
               n_conv_D = r$n_conv_D, n_conv_N = r$n_conv_N, stringsAsFactors = FALSE)
  }))))
}

flip_table <- function(d, by) {
  d <- d[d$v3_0 != "not_affected" & d$v3 != "diverged", , drop = FALSE]
  agg <- function(x) data.frame(n = nrow(x), changed_pct = 100 * mean(x$v3 != x$v3_0),
                                lost_pct = 100 * mean(x$v3_0 == "neutralized" & x$v3 != "neutralized"),
                                gained_pct = 100 * mean(x$v3_0 != "neutralized" & x$v3 == "neutralized"))
  do.call(rbind, lapply(split(d, d[by], drop = TRUE), function(x) cbind(x[1, by, drop = FALSE], agg(x))))
}

run_cases <- function() {
  cases <- c(port = "docs/example_port.idpsir.json", kenya = "docs/example_mangi.idpsir.json",
             srilanka = "docs/example_gnanapragasam.idpsir.json")
  do.call(rbind, lapply(names(cases), function(k) {
    sp <- read_savepoint(cases[[k]])
    g <- build_igraph(sp$nodes, sp$edges, sp$schema)
    scs <- sp$saved_scenarios
    if (length(scs) == 0) {   # Sri Lanka: the scenario in the savepoint's state
      st <- sp$scenario_state
      scs <- list(list(name = "savepoint scenario", pressure_active = st$pressure_active, pressure_strengths = st$pressure_strengths,
                       active = st$response_active, strengths = st$response_strengths))
    }
    do.call(rbind, lapply(scs, function(sc) {
      p_D <- build_press_vector(g, sc$pressure_active, sc$pressure_strengths / 100)
      p_R <- build_press_vector(g, sc$active, sc$strengths / 100)
      # sanity: m = 0 reproduces the app's sufficiency()
      s <- sufficiency(g, p_D, p_R); b <- interaction_sufficiency(g, p_D, p_R, 0)
      stopifnot(isTRUE(all.equal(s$net, b$net, tolerance = 1e-8)))
      cbind(data.frame(case = k, scenario = sc$name, stringsAsFactors = FALSE), interaction_rows(g, p_D, p_R))
    }))
  }))
}

run_sim <- function(N) {
  do.call(rbind, lapply(seq_len(N), function(i) {
    net <- generate_dpsir_network(1000 + i)
    e <- draw_strength_edges(net, 100000 * i + 1)
    if (is.null(e)) return(NULL)
    g <- sim_graph(net$nodes, e, keep = "thresholds")
    if (spectral_radius(effect_matrix(g)) >= 1 - 1e-9) return(NULL)
    ids <- igraph::V(g)$name
    pv <- function(v) { p <- setNames(rep(0, length(ids)), ids); p[names(v)] <- v / 100; p }
    r <- tryCatch(interaction_rows(g, pv(net$pressure), pv(net$response)), error = function(e) NULL)
    if (is.null(r)) return(NULL)
    cbind(data.frame(network = net$seed, has_cycle = !igraph::is_dag(g)), r)
  }))
}

if (sys.nframe() == 0) {
  args <- commandArgs(trailingOnly = TRUE)
  N <- if (length(args) >= 1) as.integer(args[1]) else 1000L
  setwd("tests/testthat"); suppressMessages(suppressWarnings(source("helper-setup.R"))); setwd("../..")
  source("analysis/sim_networks/generate.R")
  out <- "analysis/interaction_check/out"
  dir.create(out, showWarnings = FALSE, recursive = TRUE)

  cs <- run_cases()
  utils::write.csv(cs, file.path(out, "cases.csv"), row.names = FALSE)
  cf <- flip_table(cs, c("mode", "case", "m"))
  utils::write.csv(cf, file.path(out, "cases_flips.csv"), row.names = FALSE)
  changed <- cs[cs$v3 != cs$v3_0, c("mode", "case", "scenario", "impact", "m", "status0", "status", "worsening0", "net0", "net")]

  sf <- NULL
  if (N > 0) {
    sm <- run_sim(N)
    utils::write.csv(sm, gzfile(file.path(out, "sim.csv.gz")), row.names = FALSE)
    sf <- flip_table(sm, c("mode", "m"))
    sm$near <- !is.na(sm$worsening0) & sm$worsening0 > 0 & abs(sm$net0) < 0.2 * sm$worsening0
    key <- function(d) paste(d$mode, d$m)
    sf_near <- flip_table(sm[sm$near, ], c("mode", "m")); sf_far <- flip_table(sm[!sm$near, ], c("mode", "m"))
    sf$changed_near_pct <- sf_near$changed_pct[match(key(sf), key(sf_near))]
    sf$changed_far_pct <- sf_far$changed_pct[match(key(sf), key(sf_far))]
    sf$diverged_pct <- mapply(function(mo, mm) 100 * mean(sm$v3[sm$mode == mo & sm$m == mm] == "diverged"), sf$mode, sf$m)
    sf$networks_with_convergence_pct <- mapply(function(mo, mm) {
      x <- sm[sm$mode == mo & sm$m == mm, ]; 100 * mean(tapply(x$n_conv_D > 0, x$network, any))
    }, sf$mode, sf$m)
    utils::write.csv(sf, file.path(out, "sim_flips.csv"), row.names = FALSE)
  }

  fmt <- function(df) paste(c(paste(names(df), collapse = " | "), paste(rep("---", ncol(df)), collapse = " | "),
                              apply(format(df, digits = 3), 1, paste, collapse = " | ")), collapse = "\n")
  writeLines(c(
    "# Interaction check (D3)", "",
    sprintf("Multipliers m on joint effects: %s. Verdicts in three levels (neutralized / not neutralized / not affected); Impacts not affected in the additive reading are left out.",
            paste(INTERACTION_M, collapse = ", ")), "",
    "## Paper cases (saved scenarios, static reading)", "", fmt(cf), "",
    "Verdicts that change:", "", if (nrow(changed)) fmt(changed) else "none", "",
    if (!is.null(sf)) c(sprintf("## Simulated networks (%d, one strength draw each, thresholds on)", N), "", fmt(sf), "",
                        "changed_near_pct: Impacts whose additive net is within 20% of the worsening (tight verdicts).") else ""
  ), file.path(out, "summary.md"))
  cat(readLines(file.path(out, "summary.md")), sep = "\n")
}
