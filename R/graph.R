# =====================================================
# GRAFO - CONSTRUCAO, LAYOUT EM CAMADAS E VISUAL
# =====================================================

# =====================================================
# BUILD IGRAPH
# =====================================================

create_empty_graph_edges <- function() {
  data.frame(
    from = character(),
    to = character(),
    weight = numeric(),
    confidence = numeric(),
    reference = character(),
    arrows = character(),
    width = numeric(),
    stringsAsFactors = FALSE
  )
}

prepare_nodes_for_graph <- function(nodes, schema) {
  nodes <- normalize_dpsir_nodes(nodes, schema)
  nodes <- apply_schema_visual_mapping(nodes, schema)
  nodes
}

prepare_edges_for_graph <- function(edges) {
  if (is.null(edges) || nrow(edges) == 0) {
    edges <- create_empty_graph_edges()
  }

  edges <- normalize_dpsir_edges(edges)

  if (!"weight" %in% names(edges)) {
    edges$weight <- if (nrow(edges) == 0) numeric() else 1
  }

  if (!"confidence" %in% names(edges)) {
    edges$confidence <- if (nrow(edges) == 0) numeric() else 1
  }

  if (!"arrows" %in% names(edges)) {
    edges$arrows <- if (nrow(edges) == 0) character() else "to"
  }

  if (!"width" %in% names(edges)) {
    edges$width <- if (nrow(edges) == 0) {
      numeric()
    } else {
      pmax(as.numeric(edges$weight), 1)
    }
  }

  edges
}

build_igraph <- function(
    nodes,
    edges = NULL,
    schema = get_default_dpsir_schema(),
    verbose = FALSE
) {
  validate_graph_inputs(nodes, edges, schema)

  nodes <- prepare_nodes_for_graph(nodes, schema)
  edges <- prepare_edges_for_graph(edges)

  if (verbose) {
    message("Building DPSIR graph with ", nrow(nodes), " nodes and ", nrow(edges), " edges.")
  }

  g <- graph_from_data_frame(
    d = edges,
    vertices = nodes,
    directed = TRUE
  )

  # Revisao 2, item 2.6: the role of each node (driver/pressure/state/
  # impact/feedback), so the engine never depends on category names.
  V(g)$dpsir_role <- roles_of(V(g)$dpsir_category, schema)

  graph_attr(g, "network_type") <- "DPSIR"
  graph_attr(g, "directed") <- TRUE
  graph_attr(g, "created_at") <- Sys.time()

  g
}

graph_to_nodes <- function(g) {
  stopifnot(inherits(g, "igraph"))
  nodes <- igraph::as_data_frame(g, what = "vertices")
  names(nodes)[names(nodes) == "name"] <- "id"
  nodes
}

graph_to_edges <- function(g) {
  stopifnot(inherits(g, "igraph"))
  igraph::as_data_frame(g, what = "edges")
}

# =====================================================
# MAPEAMENTO VISUAL (SCHEMA-DRIVEN)
# =====================================================

apply_schema_visual_mapping <- function(nodes, schema, use_shapes = TRUE) {
  validate_required_fields(nodes, "dpsir_category", "Nodes table")
  validate_dpsir_categories(nodes, schema)

  colors <- schema_colors(schema)
  shapes <- schema_shapes(schema)

  nodes$group <- nodes$dpsir_category
  nodes$color <- unname(colors[nodes$dpsir_category])
  nodes$shape <- if (isTRUE(use_shapes)) {
    unname(shapes[nodes$dpsir_category])
  } else {
    "dot"
  }

  nodes
}

# =====================================================
# LAYOUT EM CAMADAS (POSICAO X FIXA POR NIVEL)
# =====================================================

compute_layered_layout <- function(nodes, schema, x_spacing = 200, y_spacing = 80) {
  validate_schema(schema)

  categories <- schema_categories(schema)
  order_index <- setNames(seq_along(categories), categories)

  if (nrow(nodes) == 0) return(data.frame(id = character(), x = numeric(), y = numeric(), stringsAsFactors = FALSE))
  category_rank <- unname(order_index[nodes$dpsir_category])
  # A category not in the schema (e.g. for an instant while a new project
  # loads) goes to an extra column instead of breaking ave() with NA groups.
  category_rank[is.na(category_rank)] <- length(categories) + 1L
  x <- category_rank * x_spacing

  y <- ave(seq_len(nrow(nodes)), category_rank, FUN = function(idx) {
    n <- length(idx)
    (seq_len(n) - (n + 1) / 2) * y_spacing
  })

  data.frame(id = nodes$id, x = x, y = y, stringsAsFactors = FALSE)
}

# =====================================================
# LAYOUT CIRCULAR (todos os nos igualmente espacados num
# anel, ignorando categoria - le ciclos/loops de feedback
# muito melhor que colunas fixas por categoria: a aresta
# que fecha o loop vira só mais uma corda do círculo, em
# vez de um arco cruzando o diagrama inteiro)
# =====================================================

compute_circular_layout <- function(nodes, x_spacing = 200) {
  n <- nrow(nodes)

  if (n == 0) {
    return(data.frame(id = character(), x = numeric(), y = numeric(), stringsAsFactors = FALSE))
  }

  # Raio cresce com o numero de nos para eles nao se amontoarem no anel.
  radius <- max(x_spacing, x_spacing * n / (2 * pi))
  angle <- 2 * pi * (seq_len(n) - 1) / n - pi / 2

  data.frame(
    id = nodes$id,
    x = radius * cos(angle),
    y = radius * sin(angle),
    stringsAsFactors = FALSE
  )
}

compute_graph_layout <- function(nodes, schema, layout_mode = "layered", x_spacing = 200, y_spacing = 80) {
  if (identical(layout_mode, "circular")) {
    compute_circular_layout(nodes, x_spacing = x_spacing)
  } else {
    compute_layered_layout(nodes, schema, x_spacing = x_spacing, y_spacing = y_spacing)
  }
}

# Sobrepoe posicoes arrastadas manualmente (ver "SAVE CURRENT VIEW"/drag
# handling em mod_graph.R) por cima do layout computado - so afeta os nos
# que o usuario de fato arrastou; o resto continua na posicao calculada.
apply_manual_positions <- function(layout, manual_positions) {
  if (is.null(manual_positions) || nrow(manual_positions) == 0) {
    return(layout)
  }

  idx <- match(manual_positions$id, layout$id)
  valid <- !is.na(idx)
  layout$x[idx[valid]] <- manual_positions$x[valid]
  layout$y[idx[valid]] <- manual_positions$y[valid]

  layout
}

# Single source of truth for "what layout does this network actually use
# right now" - computed layout plus manually-dragged positions, skipped in
# circular mode (see apply_manual_positions()'s own comment: a position
# dragged in layered mode would otherwise strand that node off the ring).
# build_network_visual()/build_community_visual() need this exact same
# logic; extracted here so a future change to it can't update one caller
# and silently miss another. (mod_responses.R's temporal disclosure used to
# be a third caller, back when its figure was a per-window network
# storyboard - that figure is now a per-Impact line chart with no node
# positions at all, see R/scenario_plots.R's plot_temporal_storyboard(),
# so it no longer needs this function.)
compute_effective_layout <- function(
    nodes, schema, layout_mode = "layered", x_spacing = 200, y_spacing = 80,
    manual_positions = NULL
) {
  layout <- compute_graph_layout(nodes, schema, layout_mode = layout_mode, x_spacing = x_spacing, y_spacing = y_spacing)

  if (!identical(layout_mode, "circular")) {
    layout <- apply_manual_positions(layout, manual_positions)
  }

  layout
}

# =====================================================
# TOOLTIPS
# =====================================================

# Revisao 2, item 0.8: every free-text field is HTML-escaped before it goes
# into the tooltip, which vis.js renders as HTML. A shared savepoint with a
# label like `<img src=x onerror=...>` used to run script in the viewer's
# browser - including on the public shinylive demo.
tooltip_text <- function(x, empty = "-") {
  x <- as.character(x)
  out <- htmltools::htmlEscape(ifelse(is.na(x), "", x))
  ifelse(is.na(x) | trimws(x) == "", empty, out)
}

build_node_tooltip <- function(nodes) {
  descriptor <- tooltip_text(nodes$descriptor, empty = "")
  descriptor_line <- ifelse(descriptor == "", "", paste0("<i>", descriptor, "</i><br>"))
  # Revisao 2, item C0: the State threshold is a level in the factor's units.
  level <- if ("threshold_level" %in% names(nodes)) suppressWarnings(as.numeric(nodes$threshold_level)) else rep(NA_real_, nrow(nodes))
  dirn <- if ("threshold_direction" %in% names(nodes)) as.character(nodes$threshold_direction) else rep("auto", nrow(nodes))
  threshold_text <- ifelse(is.na(level), "-", paste0(signif(level, 4), ifelse(dirn %in% "both", " (either direction)", "")))
  # Revisao 3 (D6): the threshold's uncertainty band.
  b_lo <- if ("threshold_low" %in% names(nodes)) suppressWarnings(as.numeric(nodes$threshold_low)) else rep(NA_real_, nrow(nodes))
  b_hi <- if ("threshold_high" %in% names(nodes)) suppressWarnings(as.numeric(nodes$threshold_high)) else rep(NA_real_, nrow(nodes))
  has_band <- !is.na(level) & (!is.na(b_lo) | !is.na(b_hi))
  threshold_text[has_band] <- paste0(threshold_text[has_band], ", band ",
                                     signif(ifelse(is.na(b_lo), level, b_lo), 4)[has_band], " to ",
                                     signif(ifelse(is.na(b_hi), level, b_hi), 4)[has_band])
  # Revisao 2, Fase D: growth trend of the base level and its ceiling.
  gr <- if ("growth_rate" %in% names(nodes)) suppressWarnings(as.numeric(nodes$growth_rate)) else rep(0, nrow(nodes))
  gcap <- if ("growth_cap" %in% names(nodes)) suppressWarnings(as.numeric(nodes$growth_cap)) else rep(NA_real_, nrow(nodes))
  growth_text <- ifelse(is.na(gr) | gr == 0, "-", paste0(sprintf("%+.1f%%", 100 * gr), " per window",
                                                         ifelse(is.na(gcap), "", paste0(", ceiling ", signif(gcap, 4)))))

  glue::glue(
    "<b>{tooltip_text(nodes$label)}</b><br>",
    "{descriptor_line}",
    "Category: {tooltip_text(nodes$dpsir_category)}<br>",
    "Subsystem: {tooltip_text(nodes$subsystem)}<br>",
    "Growth: {growth_text}<br>",
    "Threshold: {threshold_text}"
  )
}

build_edge_tooltip <- function(edges) {
  # Revisao 2, Fase 1: shows beta, its band and where the value came from
  # (class/default/converted), instead of the old weight/confidence pair.
  src <- if ("weight_source" %in% names(edges)) as.character(edges$weight_source) else rep(NA_character_, nrow(edges))
  cls <- if ("strength_class" %in% names(edges)) as.character(edges$strength_class) else rep(NA_character_, nrow(edges))
  strength_note <- ifelse(
    src %in% c("class", "default"), paste0(" (", tooltip_text(cls), " class", ifelse(src == "default", ", default", ""), ")"),
    ifelse(src %in% "converted", " (converted from an older file)", "")
  )
  lo <- if ("weight_low" %in% names(edges)) as.numeric(edges$weight_low) else rep(NA_real_, nrow(edges))
  hi <- if ("weight_high" %in% names(edges)) as.numeric(edges$weight_high) else rep(NA_real_, nrow(edges))
  range_text <- ifelse(is.na(lo) | is.na(hi), "-", sprintf("%.2f to %.2f", lo, hi))
  glue::glue(
    "{tooltip_text(edges$from)} &rarr; {tooltip_text(edges$to)}<br>",
    "Strength (beta): {tooltip_text(round(as.numeric(edges$weight), 3))}{strength_note}<br>",
    "Uncertainty range: {range_text}<br>",
    "Interaction: {tooltip_text(edges$interaction_type)}<br>",
    "Evidence: {tooltip_text(edges$evidence_type)}<br>",
    "Reference: {tooltip_text(edges$reference)}"
  )
}

# =====================================================
# BUILD NETWORK VISUAL
# =====================================================

get_interaction_type_colors <- function() {
  c(
    positive = "#2ca02c",
    negative = "#d62728"
  )
}

# html2canvas, used by "Save current view for report" to capture the graph
# (mod_report.R), from visNetwork's own files - no extra package, also in the
# browser-only build. It used to come with visExport()'s "Export as png"
# button, removed in Revisao 3 (the "Download network figure…" dialog
# replaced it).
html2canvas_dependency <- function() {
  htmltools::htmlDependency("html2canvas", as.character(utils::packageVersion("visNetwork")),
                            src = system.file("htmlwidgets/lib/export/html2canvas", package = "visNetwork"),
                            script = "html2canvas.js")
}

build_edge_legend <- function(confidence_threshold = 0.5) {
  colors <- get_interaction_type_colors()

  legend <- data.frame(
    label = names(colors),
    color = unname(colors),
    arrows = "to",
    dashes = FALSE,
    stringsAsFactors = FALSE
  )

  rbind(
    legend,
    data.frame(
      # Audit (30/09): confidence is derived from the edge's uncertainty
      # band (1 - band width / strength), so say so in the legend.
      label = paste0("Wide uncertainty band
(confidence < ", confidence_threshold, ")"),
      color = "#848484",
      arrows = "to",
      dashes = TRUE,
      stringsAsFactors = FALSE
    )
  )
}

rescale_safe <- function(x, to) {
  x <- as.numeric(x)

  if (length(unique(x)) <= 1) {
    return(rep(mean(to), length(x)))
  }

  scales::rescale(x, to = to)
}

# =====================================================
# SHARED HELPERS (used by build_network_visual and
# build_community_visual)
# =====================================================

size_nodes_by_degree <- function(nodes, graph, node_size_mode = "all", node_size_weighted = FALSE) {
  if (vcount(graph) > 0) {
    deg <- compute_degree(graph, mode = node_size_mode, weighted = node_size_weighted)

    nodes$edge_count <- if (length(deg) > 0) {
      deg[match(nodes$id, names(deg))]
    } else {
      0
    }
  } else {
    nodes$edge_count <- 0
  }

  nodes$edge_count[is.na(nodes$edge_count)] <- 0
  nodes$size <- rescale_safe(nodes$edge_count, to = c(15, 45))
  nodes
}

border_by_threshold <- function(nodes) {
  # Revisao 2 (30/09): the border used to show a node's "uncertainty",
  # removed; now it only marks thresholded States.
  nodes$borderWidth <- rep(1.5, nrow(nodes))
  # Revisao 2, item C4: a State with a threshold gets a heavy border.
  if ("threshold_level" %in% names(nodes)) {
    has_th <- !is.na(suppressWarnings(as.numeric(nodes$threshold_level)))
    nodes$borderWidth[has_th] <- 6
  }
  nodes
}

style_edges_for_visual <- function(edges, edge_width_by = "weight", confidence_threshold = 0.5) {
  if (nrow(edges) == 0) {
    return(edges)
  }

  edges$arrows <- "to"

  edges$width <- switch(
    edge_width_by,
    weight = rescale_safe(edges$weight, to = c(1, 8)),
    confidence = rescale_safe(edges$confidence, to = c(1, 8)),
    rep(2, nrow(edges))
  )

  edges$dashes <- !is.na(edges$confidence) & edges$confidence < confidence_threshold

  interaction_colors <- get_interaction_type_colors()
  edges$color <- unname(interaction_colors[edges$interaction_type])
  edges$color[is.na(edges$color)] <- "#848484"

  edges$title <- build_edge_tooltip(edges)

  edges
}

# =====================================================
# FACTORS WITHOUT THE EXPECTED LINKS (Revisao 3, parecer MBD)
# =====================================================
# Shown, not hidden: light grey with a dashed border, the reason in the
# tooltip and a legend entry, so the user can tell a mistake from a link
# still to find (missing_links(), R/structural.R).

UNLINKED_NODE_COLOR <- "#d9d9d9"

# =====================================================
# STATE TRIGGERS OF THE SCENARIO SHOWN (Revisao 3, D6)
# =====================================================
# `gates` = state_gates() of the scenario shown (with the response). The
# links going out of a State whose trigger is closed pass nothing on: thin
# grey. If the State is closed but its deviation falls inside the
# threshold's uncertainty band, the trigger could still open: light grey,
# dashed - "almost there".

GATE_CLOSED_COLOR <- "#9e9e9e"
GATE_BAND_COLOR <- "#cfcfcf"

gate_edge_status <- function(from, gates) {
  st <- rep("", length(from))
  if (is.null(gates) || nrow(gates) == 0) return(st)
  closed <- gates$id[!gates$open]
  band <- gates$id[!gates$open & gates$uncertain %in% TRUE]
  st[from %in% closed] <- "closed"
  st[from %in% band] <- "band"
  st
}

apply_gate_styles <- function(edges, gates) {
  if (is.null(edges) || nrow(edges) == 0) return(edges)
  st <- gate_edge_status(as.character(edges$from), gates)
  edges$gate_status <- st
  if (!any(nzchar(st))) return(edges)
  k <- st == "closed"
  edges$color[k] <- GATE_CLOSED_COLOR
  edges$dashes[k] <- FALSE
  edges$width[k] <- pmin(edges$width[k], 1)
  k <- st == "band"
  edges$color[k] <- GATE_BAND_COLOR
  edges$dashes[k] <- TRUE
  edges$width[k] <- pmin(edges$width[k], 1.5)
  edges
}

add_gate_legend <- function(legend_edges, edges) {
  st <- edges$gate_status
  if (is.null(st)) return(legend_edges)
  add <- NULL
  if (any(st == "closed")) add <- rbind(add, data.frame(label = "Trigger closed\n(nothing passes)", color = GATE_CLOSED_COLOR,
                                                       arrows = "to", dashes = FALSE, stringsAsFactors = FALSE))
  if (any(st == "band")) add <- rbind(add, data.frame(label = "Closed, within the\nthreshold's band", color = GATE_BAND_COLOR,
                                                     arrows = "to", dashes = TRUE, stringsAsFactors = FALSE))
  if (is.null(add)) legend_edges else rbind(legend_edges, add)
}

mark_unlinked_nodes <- function(nodes, graph) {
  nodes$`shapeProperties.borderDashes` <- FALSE
  ml <- tryCatch(missing_links(graph), error = function(e) NULL)
  if (is.null(ml) || nrow(ml) == 0 || nrow(nodes) == 0) return(nodes)
  k <- nodes$id %in% ml$id
  if (!any(k)) return(nodes)
  nodes$color[k] <- UNLINKED_NODE_COLOR
  nodes$`shapeProperties.borderDashes`[k] <- TRUE
  nodes$title[k] <- paste0(nodes$title[k], "<br><b>Not linked:</b> ",
                           htmltools::htmlEscape(ml$message[match(nodes$id[k], ml$id)]))
  nodes
}

add_unlinked_legend <- function(legend_nodes, nodes) {
  if (!any(nodes$`shapeProperties.borderDashes` %in% TRUE)) return(legend_nodes)
  rbind(legend_nodes[, c("label", "color", "shape")],
        data.frame(label = "Not linked (check)", color = UNLINKED_NODE_COLOR, shape = "dot", stringsAsFactors = FALSE))
}

# =====================================================
# PATHWAY HIGHLIGHT (grey out everything outside the set)
# =====================================================

apply_highlight <- function(nodes, edges, highlighted_nodes) {
  if (is.null(highlighted_nodes) || length(highlighted_nodes) == 0) {
    return(list(nodes = nodes, edges = edges))
  }

  is_highlighted_node <- nodes$id %in% highlighted_nodes
  nodes$color[!is_highlighted_node] <- "#dddddd"
  nodes$borderWidth <- ifelse(is_highlighted_node, pmax(nodes$borderWidth, 3), 1)

  if (nrow(edges) > 0) {
    is_highlighted_edge <- edges$from %in% highlighted_nodes & edges$to %in% highlighted_nodes
    edges$color[!is_highlighted_edge] <- "#e8e8e8"
    edges$width <- ifelse(is_highlighted_edge, edges$width * 1.5, pmin(edges$width, 1))
  }

  list(nodes = nodes, edges = edges)
}

build_network_visual <- function(
    nodes,
    edges,
    graph,
    schema,
    use_dpsir_shapes = TRUE,
    node_size_mode = "all",
    node_size_weighted = FALSE,
    edge_width_by = "weight",
    confidence_threshold = 0.5,
    x_spacing = 200,
    y_spacing = 80,
    avoid_overlap = 0.5,
    node_font_size = 14,
    legend_font_size = 14,
    highlighted_nodes = NULL,
    layout_mode = "layered",
    manual_positions = NULL,
    show_node_legend = TRUE,
    show_edge_legend = TRUE,
    gates = NULL
) {
  req(nodes)

  if (is.null(edges) || !is.data.frame(edges)) {
    edges <- data.frame(
      id = character(),
      from = character(),
      to = character(),
      width = numeric(),
      dashes = logical(),
      arrows = character(),
      stringsAsFactors = FALSE
    )
  }

  nodes$id <- trimws(as.character(nodes$id))
  nodes <- apply_schema_visual_mapping(nodes, schema, use_shapes = use_dpsir_shapes)

  edges$from <- trimws(as.character(edges$from))
  edges$to <- trimws(as.character(edges$to))

  valid_nodes <- nodes$id
  edges <- edges[edges$from %in% valid_nodes & edges$to %in% valid_nodes, ]

  # ===================================================
  # LAYOUT (layered by category, or circular; manually
  # dragged positions override either on a per-node basis)
  # ===================================================

  # Manual drag positions only apply in layered mode - circular mode is a
  # precise ring, and re-applying a position dragged while in layered mode
  # would pull that one node off the ring, leaving it stranded outside the
  # circle instead of taking its place among the other nodes (reported bug:
  # switching to circular after dragging a node in layered view left that
  # node behind at its old layered coordinates). The position itself is not
  # lost - it stays in the savepoint/manual_positions and re-applies the next
  # time layout_mode is "layered". See compute_effective_layout()'s own
  # comment for this logic's other caller.
  layout <- compute_effective_layout(nodes, schema, layout_mode = layout_mode, x_spacing = x_spacing, y_spacing = y_spacing, manual_positions = manual_positions)
  nodes <- merge(nodes, layout, by = "id", sort = FALSE)

  # Revisao 2 (audit, 30/09): every node is excluded from the physics
  # simulation, in both layouts. Layered mode used to keep physics on so an
  # "avoid overlap" slider could spread same-category nodes - but with
  # fixed.x = FALSE (see below) the solver pulled nodes out of their
  # category columns and collapsed the diagram into a tangle (seen live on
  # the port example). The layout already spaces each column by y_spacing.
  #
  # Deliberately `physics = FALSE`, not `fixed.x/fixed.y = TRUE`: vis-network's
  # own drag handler snapshots each node's fixed.x/fixed.y at the START of
  # every drag gesture and only lets that axis follow the mouse if the
  # snapshot says FALSE (see vis-network's onDragStart/onDrag). Since a
  # node's very first drag round-trips through the server and re-renders the
  # widget with fixed.x/fixed.y baked into its initial options, locking
  # either axis there would make that axis unresponsive to drag from the very
  # first gesture (reported bug: dragging only ever moved a node on Y, never
  # X) - confirmed by tracing vis-network's minified source, not guessed.
  # `fixed.x`/`fixed.y` stay FALSE always instead, so every drag (not just
  # the first, and on both axes) responds; `physics = FALSE` is what actually
  # stops a dragged/circular node drifting afterward, and vis-network's drag
  # handler never consults `physics` when deciding whether to move a node.
  manually_placed <- if (!is.null(manual_positions) && nrow(manual_positions) > 0) manual_positions$id else character()
  nodes$`fixed.x` <- FALSE
  nodes$`fixed.y` <- FALSE
  nodes$physics <- FALSE

  # ===================================================
  # NODE SIZE (degree, optionally weighted by edge strength)
  # ===================================================

  nodes <- size_nodes_by_degree(nodes, graph, node_size_mode, node_size_weighted)

  # ===================================================
  # UNCERTAINTY -> BORDER WIDTH
  # ===================================================

  nodes <- border_by_threshold(nodes)

  # ===================================================
  # NODE TOOLTIP AND LABEL FONT SIZE
  # ===================================================

  nodes$title <- build_node_tooltip(nodes)
  nodes <- mark_unlinked_nodes(nodes, graph)
  nodes$`font.size` <- node_font_size

  # ===================================================
  # EDGES: DIRECTION ARROW, WIDTH, DASH BY CONFIDENCE,
  # COLOR BY INTERACTION TYPE
  # ===================================================

  edges <- style_edges_for_visual(edges, edge_width_by, confidence_threshold)

  # ===================================================
  # PATHWAY HIGHLIGHT (optional)
  # ===================================================

  highlighted <- apply_highlight(nodes, edges, highlighted_nodes)
  nodes <- highlighted$nodes
  edges <- highlighted$edges
  edges <- apply_gate_styles(edges, gates)

  # ===================================================
  # LEGEND AND RENDER
  # ===================================================

  legend_nodes <- build_dpsir_legend(schema)
  legend_nodes <- add_unlinked_legend(legend_nodes, nodes)
  legend_nodes$`font.size` <- legend_font_size

  legend_edges <- add_gate_legend(build_edge_legend(confidence_threshold), edges)
  legend_edges$`font.size` <- legend_font_size

  widget <- visNetwork(
    nodes,
    edges,
    width = "100%",
    height = "900px"
  ) %>%
    visNodes(
      shadow = TRUE
    ) %>%
    visEdges(
      smooth = FALSE
    ) %>%
    visPhysics(
      solver = "forceAtlas2Based",
      stabilization = TRUE,
      forceAtlas2Based = list(avoidOverlap = avoid_overlap)
    ) %>%
    visLayout(
      randomSeed = 123
    ) %>%
    visInteraction(
      navigationButtons = TRUE,
      keyboard = TRUE,
      multiselect = TRUE
    ) %>%
    visOptions(
      highlightNearest = list(
        enabled = TRUE,
        hover = TRUE
      ),
      selectedBy = "group"
    )

  if (isTRUE(show_node_legend) || isTRUE(show_edge_legend)) {
    widget <- widget %>%
      visLegend(
        useGroups = FALSE,
        addNodes = if (isTRUE(show_node_legend)) legend_nodes else NULL,
        addEdges = if (isTRUE(show_edge_legend)) legend_edges else NULL,
        position = "right",
        main = "DPSIR"
      )
  }

  widget
}

# =====================================================
# COMMUNITY VISUAL (grouped/colored by community membership
# instead of DPSIR category, same layered positions so it
# can be visually compared with the main graph)
# =====================================================

build_community_legend <- function(membership) {
  communities <- sort(unique(membership))
  palette <- scales::hue_pal()(length(communities))

  data.frame(
    label = paste("Community", communities),
    color = palette,
    shape = "dot",
    stringsAsFactors = FALSE
  )
}

build_community_visual <- function(
    nodes,
    edges,
    graph,
    schema,
    membership,
    node_size_mode = "all",
    node_size_weighted = FALSE,
    edge_width_by = "weight",
    confidence_threshold = 0.5,
    x_spacing = 200,
    y_spacing = 80,
    avoid_overlap = 0.5,
    node_font_size = 14,
    legend_font_size = 14,
    layout_mode = "layered",
    manual_positions = NULL,
    show_node_legend = TRUE,
    show_edge_legend = TRUE,
    use_shapes = TRUE,
    gates = NULL
) {
  req(nodes)

  if (is.null(edges) || !is.data.frame(edges)) {
    edges <- data.frame(
      id = character(),
      from = character(),
      to = character(),
      width = numeric(),
      dashes = logical(),
      arrows = character(),
      stringsAsFactors = FALSE
    )
  }

  nodes$id <- trimws(as.character(nodes$id))
  edges$from <- trimws(as.character(edges$from))
  edges$to <- trimws(as.character(edges$to))

  valid_nodes <- nodes$id
  edges <- edges[edges$from %in% valid_nodes & edges$to %in% valid_nodes, ]

  # ===================================================
  # COLOR/GROUP BY COMMUNITY (same layout as the main graph)
  # ===================================================

  community_labels <- setNames(paste("Community", unname(membership)), names(membership))
  nodes$group <- unname(community_labels[nodes$id])

  legend_nodes <- build_community_legend(membership)
  community_colors <- setNames(legend_nodes$color, legend_nodes$label)
  nodes$color <- unname(community_colors[nodes$group])
  # Audit: keep the category shapes, so the DPSIR level stays readable
  # while the color shows the community.
  shp <- schema_shapes(schema)[as.character(nodes$dpsir_category)]
  nodes$shape <- if (isTRUE(use_shapes)) ifelse(is.na(shp), "dot", unname(shp)) else "dot"

  # See compute_effective_layout()/build_network_visual() for why manual
  # positions are skipped in circular mode (a position dragged in layered
  # mode would otherwise strand that node off the ring).
  layout <- compute_effective_layout(nodes, schema, layout_mode = layout_mode, x_spacing = x_spacing, y_spacing = y_spacing, manual_positions = manual_positions)
  nodes <- merge(nodes, layout, by = "id", sort = FALSE)

  # See build_network_visual() for why physics (not fixed.x/fixed.y) is what
  # pins a dragged/circular node in place - fixed.x/fixed.y=TRUE would make
  # that axis undraggable on any attempt (vis-network snapshots fixed.x/y at
  # drag start).
  manually_placed <- if (!is.null(manual_positions) && nrow(manual_positions) > 0) manual_positions$id else character()
  nodes$`fixed.x` <- FALSE
  nodes$`fixed.y` <- FALSE
  nodes$physics <- FALSE

  nodes <- size_nodes_by_degree(nodes, graph, node_size_mode, node_size_weighted)
  nodes <- border_by_threshold(nodes)

  nodes$title <- build_node_tooltip(nodes)
  nodes <- mark_unlinked_nodes(nodes, graph)
  nodes$`font.size` <- node_font_size

  edges <- style_edges_for_visual(edges, edge_width_by, confidence_threshold)
  edges <- apply_gate_styles(edges, gates)

  legend_nodes <- add_unlinked_legend(legend_nodes, nodes)
  legend_nodes$`font.size` <- legend_font_size
  legend_edges <- add_gate_legend(build_edge_legend(confidence_threshold), edges)
  legend_edges$`font.size` <- legend_font_size

  widget <- visNetwork(
    nodes,
    edges,
    width = "100%",
    height = "900px"
  ) %>%
    visNodes(
      shadow = TRUE
    ) %>%
    visEdges(
      smooth = FALSE
    ) %>%
    visPhysics(
      solver = "forceAtlas2Based",
      stabilization = TRUE,
      forceAtlas2Based = list(avoidOverlap = avoid_overlap)
    ) %>%
    visLayout(
      randomSeed = 123
    ) %>%
    visInteraction(
      navigationButtons = TRUE,
      keyboard = TRUE,
      multiselect = TRUE
    ) %>%
    visOptions(
      highlightNearest = list(
        enabled = TRUE,
        hover = TRUE
      ),
      selectedBy = "group"
    )

  if (isTRUE(show_node_legend) || isTRUE(show_edge_legend)) {
    widget <- widget %>%
      visLegend(
        useGroups = FALSE,
        addNodes = if (isTRUE(show_node_legend)) legend_nodes else NULL,
        addEdges = if (isTRUE(show_edge_legend)) legend_edges else NULL,
        position = "right",
        main = "Community"
      )
  }

  widget
}

# =====================================================
# SANITIZE EDGES
# =====================================================

sanitize_edges <- function(edges, nodes) {
  if (is.null(edges) || nrow(edges) == 0) {
    return(
      data.frame(
        id = character(),
        from = character(),
        to = character(),
        width = numeric(),
        dashes = logical(),
        arrows = character(),
        stringsAsFactors = FALSE
      )
    )
  }

  nodes$id <- trimws(as.character(nodes$id))
  edges$from <- trimws(as.character(edges$from))
  edges$to <- trimws(as.character(edges$to))

  edges <- edges[!is.na(edges$from) & !is.na(edges$to), ]
  edges <- edges[edges$from %in% nodes$id & edges$to %in% nodes$id, ]

  if (!"id" %in% names(edges)) {
    edges$id <- paste0("edge_", seq_len(nrow(edges)))
  }

  if (!"width" %in% names(edges)) {
    edges$width <- 1
  }

  if (!"dashes" %in% names(edges)) {
    edges$dashes <- FALSE
  }

  if (!"arrows" %in% names(edges)) {
    edges$arrows <- "to"
  }

  edges$id <- as.character(edges$id)
  edges$width <- as.numeric(edges$width)
  edges$dashes <- as.logical(edges$dashes)
  edges$arrows <- as.character(edges$arrows)

  edges <- unique(edges)
  edges
}
