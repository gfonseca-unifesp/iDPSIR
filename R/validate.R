# =====================================================
# VALIDACAO - NOS E ARESTAS (SCHEMA-DRIVEN)
# =====================================================

# Revisao 2, item A8 (D20): share of a factor's deviation that fades by
# itself each window, for nodes that do not say otherwise.
DEFAULT_SELF_REGULATION <- 0.5

# Revisao 2, item B1: endpoint classes of an Impact (specification V1).
get_endpoint_classes <- function() c("ecological", "service", "welfare")

# Revisao 2, item B6: sign vocabulary of the relevance specification.
interaction_type_aliases <- function() {
  c(
    increases = "positive", triggers = "positive", improves = "positive", sustains = "positive",
    reduces = "negative", mitigates = "negative", decreases = "negative"
  )
}

get_required_dpsir_node_fields <- function() {
  c("id", "label", "dpsir_category")
}

get_required_dpsir_edge_fields <- function() {
  c("from", "to")
}

get_known_dpsir_node_fields <- function() {
  c(
    "id", "label", "dpsir_category", "subsystem",
    "self_regulation", "growth_rate", "reference_value", "activation_threshold", "descriptor",
    "endpoint_class", "value_v", "sd", "threshold_level", "threshold_direction", "growth_cap",
    "threshold_low", "threshold_high"
  )
}

get_known_dpsir_edge_fields <- function() {
  c(
    "from", "to", "weight", "weight_low", "weight_high", "strength_class", "weight_source",
    "confidence", "interaction_type", "evidence_type", "reference"
  )
}

# =====================================================
# IMPORT PREFLIGHT (CSV format/vocabulary check, run at import time -
# before normalize_dpsir_nodes()/normalize_dpsir_edges() silently apply
# defaults for anything missing, so a mis-shaped spreadsheet gets caught
# right where it was uploaded instead of surfacing as a confusing error,
# or worse, an accepted-but-wrong network, several steps later).
#
# Returns list(blocking = character(), warnings = character()) - blocking
# messages mean the file should NOT be imported as-is (missing/renamed
# required column, out-of-vocabulary value, non-numeric where a number is
# expected); warnings are informational only (unknown column ignored, or
# optional column absent so every row got the same default) and don't
# stop the import. Row numbers count the header as row 1, matching what a
# spreadsheet program shows.
# =====================================================

# Columns people often name differently (a readable table, another tool):
# when the app's name is missing, or the other name is present, the message
# says which column to rename - the import never renames by itself.
.pf_node_aliases <- list(
  id = c("node_id", "code", "factor_id"),
  label = c("factor", "name", "node", "node_name", "factor_name"),
  dpsir_category = c("level", "category", "dpsir_level", "dpsir", "dpsir_class"),
  descriptor = c("description"),
  endpoint_class = c("impact_class", "endpoint"),
  value_v = c("value", "v"),
  threshold_level = c("threshold", "critical_level"),
  self_regulation = c("selfregulation", "self_reg")
)
.pf_edge_aliases <- list(
  from = c("source", "cause", "from_id"),
  to = c("target", "effect", "to_id"),
  interaction_type = c("sign", "type", "polarity", "direction"),
  strength_class = c("class", "strength"),
  weight = c("beta", "strength_value", "coefficient"),
  evidence_type = c("evidence"),
  weight_low = c("band_low", "low"),
  weight_high = c("band_high", "high")
)
.pf_value_hint <- c(
  interaction_type = " with values positive/negative",
  dpsir_category = " with values Driver, Pressure, State, Impact or Response",
  strength_class = " with values weak, moderate or strong",
  endpoint_class = " with values ecological, service or welfare"
)
.pf_hint_of <- function(field) if (field %in% names(.pf_value_hint)) .pf_value_hint[[field]] else ""
# " Found column 'sign'; rename it to 'interaction_type' with values positive/negative."
.pf_rename_hint <- function(field, present, aliases) {
  found <- intersect(tolower(aliases[[field]] %||% character()), tolower(present))
  if (length(found) == 0) return("")
  orig <- present[match(found[1], tolower(present))]
  sprintf(" Found column '%s'; rename it to '%s'%s.", orig, field, .pf_hint_of(field))
}
# For a column the app does not know: which app column it probably is.
.pf_unknown_hint <- function(col, present, aliases) {
  if (tolower(col) == "band") return(" Split it into 'weight_low' and 'weight_high' (two numbers).")
  target <- names(Filter(function(a) tolower(col) %in% a, aliases))
  if (length(target) == 0 || target[1] %in% present) return("")
  sprintf(" If it holds '%s', rename it to '%s'%s.", target[1], target[1], .pf_hint_of(target[1]))
}

# A cell is "blank" if it's genuinely missing (NA - what an empty CSV cell
# parses to) or an empty/whitespace-only string - never based on its
# stringified form, which would turn a real NA into the text "NA" and
# misread a blank cell as "the user typed the word NA" (confirmed as a real
# bug while testing this: `as.character(NA)` %in% a values vector is a
# false positive for "has a value").
.pf_is_blank <- function(x) {
  is.na(x) | trimws(as.character(x)) == ""
}

preflight_import_nodes <- function(nodes_raw, schema = get_default_dpsir_schema()) {
  nodes_raw <- as.data.frame(nodes_raw, stringsAsFactors = FALSE)
  blocking <- character()
  warn <- character()

  present <- names(nodes_raw)
  missing_required <- setdiff(get_required_dpsir_node_fields(), present)
  if (length(missing_required) > 0) {
    blocking <- c(blocking, paste0(
      sprintf("Nodes file: missing required column '%s'.", missing_required),
      vapply(missing_required, .pf_rename_hint, "", present = present, aliases = .pf_node_aliases)
    ))
  }

  unknown_cols <- setdiff(present, get_known_dpsir_node_fields())
  if (length(unknown_cols) > 0) {
    warn <- c(warn, paste0(
      sprintf("Nodes file: column '%s' is not a recognized field and was ignored.", unknown_cols),
      vapply(unknown_cols, .pf_unknown_hint, "", present = present, aliases = .pf_node_aliases)
    ))
  }

  optional_defaults <- c(
    self_regulation = "0.5 (half of a deviation fades each window)", growth_rate = "0",
    reference_value = "blank (results in the model's own units)", descriptor = "blank"
  )
  # Revisao 2, item B1: Impact-only fields - a missing column is normal (not
  # warned about), every Impact then defaults to ecological / value 1.
  missing_optional <- setdiff(names(optional_defaults), present)
  if (length(missing_optional) > 0) {
    warn <- c(warn, sprintf(
      "Nodes file: column '%s' is missing - every node defaults to %s.",
      missing_optional, optional_defaults[missing_optional]
    ))
  }

  if (length(missing_required) == 0 && nrow(nodes_raw) > 0) {
    valid_categories <- schema_categories(schema)
    category_vals <- trimws(as.character(nodes_raw$dpsir_category))
    bad <- which(!.pf_is_blank(nodes_raw$dpsir_category) & !category_vals %in% valid_categories)
    if (length(bad) > 0) {
      blocking <- c(blocking, sprintf(
        "Nodes file, row %d: dpsir_category '%s' is not one of %s.",
        bad + 1, category_vals[bad], paste(valid_categories, collapse = ", ")
      ))
    }
  }

  if (nrow(nodes_raw) > 0) {
    # Revisao 2 (30/09): uncertainty/controllability were removed - they never
    # entered any calculation; an older file's columns are reported as not
    # recognized and ignored.
    if ("self_regulation" %in% present) {
      raw <- nodes_raw$self_regulation
      legacy_levels <- c("none", "low", "medium", "high") # pre-Revisao-1 vocabulary, still accepted
      raw_chr <- trimws(as.character(raw))
      blank <- .pf_is_blank(raw)
      is_legacy <- raw_chr %in% legacy_levels
      numeric_vals <- suppressWarnings(as.numeric(raw))
      bad_type <- which(!blank & !is_legacy & is.na(numeric_vals))
      if (length(bad_type) > 0) {
        blocking <- c(blocking, sprintf(
          "Nodes file, row %d: self_regulation '%s' is not a number.",
          bad_type + 1, raw_chr[bad_type]
        ))
      }
      # Revisao 2, item A8: 1 is allowed now (no memory, D20).
      bad_range <- which(!blank & !is_legacy & !is.na(numeric_vals) & (numeric_vals < 0 | numeric_vals > 1))
      if (length(bad_range) > 0) {
        blocking <- c(blocking, sprintf(
          "Nodes file, row %d: self_regulation %s is outside the valid range [0, 1].",
          bad_range + 1, numeric_vals[bad_range]
        ))
      }
      if (any(blank)) {
        warn <- c(warn, sprintf(
          "Nodes file, row %d: self_regulation is blank - defaults to 0.5.", which(blank) + 1
        ))
      }
    }

    if ("activation_threshold" %in% present) {
      raw <- nodes_raw$activation_threshold
      raw_chr <- trimws(as.character(raw))
      blank <- .pf_is_blank(raw)
      numeric_vals <- suppressWarnings(as.numeric(raw))
      bad_type <- which(!blank & is.na(numeric_vals))
      if (length(bad_type) > 0) {
        blocking <- c(blocking, sprintf(
          "Nodes file, row %d: activation_threshold '%s' is not a number.",
          bad_type + 1, raw_chr[bad_type]
        ))
      }
      has_value <- !blank & !is.na(numeric_vals)
      is_state <- if ("dpsir_category" %in% present) {
        roles_of(trimws(as.character(nodes_raw$dpsir_category)), schema) %in% "state"
      } else {
        rep(TRUE, nrow(nodes_raw))
      }
      bad_category <- which(has_value & !is_state)
      if (length(bad_category) > 0) {
        blocking <- c(blocking, sprintf(
          "Nodes file, row %d: activation_threshold is set but this node is not a State factor.",
          bad_category + 1
        ))
      }
      bad_range <- which(has_value & (numeric_vals < 0 | numeric_vals > 1))
      if (length(bad_range) > 0) {
        blocking <- c(blocking, sprintf(
          "Nodes file, row %d: activation_threshold %s is outside the valid range [0, 1].",
          bad_range + 1, numeric_vals[bad_range]
        ))
      }
    }
  }

  # Revisao 2, item D4: growth rate (g <= -1 would flip the base level's
  # sign; above 0.5 per window is unusual) and the optional growth ceiling.
  if (nrow(nodes_raw) > 0 && "growth_rate" %in% present) {
    raw <- nodes_raw$growth_rate
    vals <- suppressWarnings(as.numeric(raw))
    filled <- !.pf_is_blank(raw)
    bad <- which(filled & is.na(vals))
    if (length(bad) > 0) {
      blocking <- c(blocking, sprintf("Nodes file, row %d: growth_rate '%s' is not a number.", bad + 1, trimws(as.character(raw))[bad]))
    }
    low <- which(filled & !is.na(vals) & vals <= -1)
    if (length(low) > 0) {
      blocking <- c(blocking, sprintf("Nodes file, row %d: growth_rate %s must be greater than -1.", low + 1, vals[low]))
    }
    high <- which(filled & !is.na(vals) & vals > 0.5)
    if (length(high) > 0) {
      warn <- c(warn, sprintf("Nodes file, row %d: growth_rate %s is above 0.5 per window - check the window length.", high + 1, vals[high]))
    }
  }
  if (nrow(nodes_raw) > 0 && "growth_cap" %in% present) {
    raw <- nodes_raw$growth_cap
    vals <- suppressWarnings(as.numeric(raw))
    bad <- which(!.pf_is_blank(raw) & (is.na(vals) | vals <= 0))
    if (length(bad) > 0) {
      blocking <- c(blocking, sprintf("Nodes file, row %d: growth_cap '%s' must be a number greater than 0.", bad + 1, trimws(as.character(raw))[bad]))
    }
  }

  # Revisao 2, item C0: measurement layer.
  if (nrow(nodes_raw) > 0) {
    for (field in c("reference_value", "sd")) {
      if (field %in% present) {
        raw <- nodes_raw[[field]]
        vals <- suppressWarnings(as.numeric(raw))
        bad <- which(!.pf_is_blank(raw) & (is.na(vals) | vals <= 0))
        if (length(bad) > 0) {
          blocking <- c(blocking, sprintf(
            "Nodes file, row %d: %s '%s' must be a number greater than 0.", bad + 1, field, trimws(as.character(raw))[bad]
          ))
        }
      }
    }
    if ("threshold_level" %in% present) {
      raw <- nodes_raw$threshold_level
      vals <- suppressWarnings(as.numeric(raw))
      filled <- !.pf_is_blank(raw)
      bad <- which(filled & is.na(vals))
      if (length(bad) > 0) {
        blocking <- c(blocking, sprintf("Nodes file, row %d: threshold_level '%s' is not a number.", bad + 1, trimws(as.character(raw))[bad]))
      }
      is_state <- if ("dpsir_category" %in% present) roles_of(trimws(as.character(nodes_raw$dpsir_category)), schema) %in% "state" else rep(TRUE, nrow(nodes_raw))
      not_state <- which(filled & !is_state)
      if (length(not_state) > 0) {
        blocking <- c(blocking, sprintf("Nodes file, row %d: threshold_level is only for State factors.", not_state + 1))
      }
    }
    # Revisao 3 (16/12, D6): uncertainty band of the threshold, in the same
    # units: threshold_low <= threshold_level <= threshold_high.
    lvl <- if ("threshold_level" %in% present) suppressWarnings(as.numeric(nodes_raw$threshold_level)) else rep(NA_real_, nrow(nodes_raw))
    for (field in intersect(c("threshold_low", "threshold_high"), present)) {
      raw <- nodes_raw[[field]]
      vals <- suppressWarnings(as.numeric(raw))
      filled <- !.pf_is_blank(raw)
      bad <- which(filled & is.na(vals))
      if (length(bad) > 0) {
        blocking <- c(blocking, sprintf("Nodes file, row %d: %s '%s' is not a number.", bad + 1, field, trimws(as.character(raw))[bad]))
      }
      orphan <- which(filled & !is.na(vals) & is.na(lvl))
      if (length(orphan) > 0) {
        blocking <- c(blocking, sprintf("Nodes file, row %d: %s needs a threshold_level.", orphan + 1, field))
      }
      wrong <- which(filled & !is.na(vals) & !is.na(lvl) & (if (field == "threshold_low") vals > lvl else vals < lvl))
      if (length(wrong) > 0) {
        blocking <- c(blocking, sprintf("Nodes file, row %d: %s must be %s threshold_level.", wrong + 1, field,
                                        if (field == "threshold_low") "at or below" else "at or above"))
      }
    }
    if ("threshold_direction" %in% present) {
      raw <- nodes_raw$threshold_direction
      vals <- tolower(trimws(as.character(raw)))
      bad <- which(!.pf_is_blank(raw) & !vals %in% c("auto", "both"))
      if (length(bad) > 0) {
        blocking <- c(blocking, sprintf("Nodes file, row %d: threshold_direction '%s' must be auto or both.", bad + 1, vals[bad]))
      }
    }
  }

  # Revisao 2, item B1: endpoint_class / value_v - Impact nodes only.
  if (nrow(nodes_raw) > 0 && "dpsir_category" %in% present) {
    is_impact <- roles_of(trimws(as.character(nodes_raw$dpsir_category)), schema) %in% "impact"
    if ("endpoint_class" %in% present) {
      raw <- nodes_raw$endpoint_class
      vals <- tolower(trimws(as.character(raw)))
      filled <- !.pf_is_blank(raw)
      bad <- which(filled & !vals %in% get_endpoint_classes())
      if (length(bad) > 0) {
        blocking <- c(blocking, sprintf(
          "Nodes file, row %d: endpoint_class '%s' must be one of %s.",
          bad + 1, vals[bad], paste(get_endpoint_classes(), collapse = ", ")
        ))
      }
      not_impact <- which(filled & !is_impact)
      if (length(not_impact) > 0) {
        blocking <- c(blocking, sprintf(
          "Nodes file, row %d: endpoint_class is only for Impact factors.", not_impact + 1
        ))
      }
    }
    if ("value_v" %in% present) {
      raw <- nodes_raw$value_v
      vals <- suppressWarnings(as.numeric(raw))
      filled <- !.pf_is_blank(raw)
      bad <- which(filled & (is.na(vals) | vals < 0 | vals > 1))
      if (length(bad) > 0) {
        blocking <- c(blocking, sprintf(
          "Nodes file, row %d: value_v '%s' must be a number in [0, 1].", bad + 1, trimws(as.character(raw))[bad]
        ))
      }
      not_impact <- which(filled & !is_impact)
      if (length(not_impact) > 0) {
        blocking <- c(blocking, sprintf(
          "Nodes file, row %d: value_v is only for Impact factors.", not_impact + 1
        ))
      }
    }
  }

  list(blocking = blocking, warnings = warn)
}

preflight_import_edges <- function(edges_raw) {
  edges_raw <- as.data.frame(edges_raw, stringsAsFactors = FALSE)
  blocking <- character()
  warn <- character()

  if (nrow(edges_raw) == 0) {
    return(list(blocking = blocking, warnings = warn))
  }

  present <- names(edges_raw)
  missing_required <- setdiff(get_required_dpsir_edge_fields(), present)
  if (length(missing_required) > 0) {
    blocking <- c(blocking, paste0(
      sprintf("Edges file: missing required column '%s'.", missing_required),
      vapply(missing_required, .pf_rename_hint, "", present = present, aliases = .pf_edge_aliases)
    ))
  }

  unknown_cols <- setdiff(present, get_known_dpsir_edge_fields())
  if (length(unknown_cols) > 0) {
    warn <- c(warn, paste0(
      sprintf("Edges file: column '%s' is not a recognized field and was ignored.", unknown_cols),
      vapply(unknown_cols, .pf_unknown_hint, "", present = present, aliases = .pf_edge_aliases)
    ))
  }

  # Revisao 2, item 0.7: interaction_type is no longer optional - the sign
  # of an edge has no safe default (a missing sign used to silently become
  # +1, i.e. "increases"), so a missing column blocks the import below.
  # Revisao 2, Fase 1: weight is |beta|; blank = the class given in
  # strength_class, or "moderate" (0.45). The band comes from
  # weight_low/weight_high, or the (legacy) confidence, or the class.
  optional_defaults <- c(
    weight = "its strength_class, or 'moderate' (0.45) when that is blank too",
    evidence_type = "blank", reference = "blank"
  )
  missing_optional <- setdiff(names(optional_defaults), present)
  if (length(missing_optional) > 0) {
    warn <- c(warn, sprintf(
      "Edges file: column '%s' is missing - every edge defaults to %s.",
      missing_optional, optional_defaults[missing_optional]
    ))
  }

  if (length(missing_required) == 0) {
    if (!"interaction_type" %in% present) {
      blocking <- c(blocking, paste0(paste(
        "Edges file: missing column 'interaction_type'. Every edge needs a sign",
        "(positive = increases the target, negative = reduces it); there is no safe default."
      ), .pf_rename_hint("interaction_type", present, .pf_edge_aliases)))
    } else {
      raw <- edges_raw$interaction_type
      vals <- trimws(as.character(raw))
      blank <- .pf_is_blank(raw)
      # Revisao 2, item B6: the vocabulary of the relevance specification
      # (increases/reduces/...) is accepted and mapped to positive/negative.
      aliased <- !blank & tolower(vals) %in% names(interaction_type_aliases())
      if (any(aliased)) {
        warn <- c(warn, sprintf(
          "Edges file: %d interaction_type value(s) mapped to positive/negative (%s).",
          sum(aliased), paste(unique(tolower(vals[aliased])), collapse = ", ")
        ))
        vals[aliased] <- interaction_type_aliases()[tolower(vals[aliased])]
      }
      bad <- which(!blank & !vals %in% c("positive", "negative"))
      if (length(bad) > 0) {
        blocking <- c(blocking, sprintf(
          "Edges file, row %d: interaction_type '%s' must be positive or negative.",
          bad + 1, vals[bad]
        ))
      }
      if (any(blank)) {
        blocking <- c(blocking, sprintf(
          "Edges file, row %d: interaction_type is empty - every edge needs a sign (positive or negative).",
          which(blank) + 1
        ))
      }
    }

    if ("weight" %in% present) {
      raw <- edges_raw$weight
      raw_chr <- trimws(as.character(raw))
      blank <- .pf_is_blank(raw)
      numeric_vals <- suppressWarnings(as.numeric(raw))
      bad_type <- which(!blank & is.na(numeric_vals))
      if (length(bad_type) > 0) {
        blocking <- c(blocking, sprintf(
          "Edges file, row %d: weight '%s' is not a number.", bad_type + 1, raw_chr[bad_type]
        ))
      }
      bad_range <- which(!blank & !is.na(numeric_vals) & numeric_vals <= 0)
      if (length(bad_range) > 0) {
        blocking <- c(blocking, sprintf(
          "Edges file, row %d: weight %s must be greater than 0.", bad_range + 1, numeric_vals[bad_range]
        ))
      }
      # Revisao 2, Fase 1: a standardized beta above 1 is possible (multiple
      # regression with correlated sources) but unusual - warn, don't block.
      above_one <- which(!blank & !is.na(numeric_vals) & numeric_vals > 1)
      if (length(above_one) > 0) {
        warn <- c(warn, sprintf(
          "Edges file, row %d: weight %s is above 1 - unusual for a standardized strength (beta). If this is an older file with relative weights, tick 'Convert from older relative weights'.",
          above_one + 1, numeric_vals[above_one]
        ))
      }
    }

    if ("strength_class" %in% present) {
      raw <- edges_raw$strength_class
      vals <- tolower(trimws(as.character(raw)))
      bad <- which(!.pf_is_blank(raw) & !vals %in% strength_classes()$class)
      if (length(bad) > 0) {
        blocking <- c(blocking, sprintf(
          "Edges file, row %d: strength_class '%s' must be weak, moderate or strong.", bad + 1, vals[bad]
        ))
      }
    }

    band <- list()
    for (field in c("weight_low", "weight_high")) {
      if (field %in% present) {
        raw <- edges_raw[[field]]
        vals <- suppressWarnings(as.numeric(raw))
        bad <- which(!.pf_is_blank(raw) & (is.na(vals) | vals < 0))
        if (length(bad) > 0) {
          blocking <- c(blocking, sprintf(
            "Edges file, row %d: %s '%s' must be a number of at least 0.", bad + 1, field, trimws(as.character(raw))[bad]
          ))
        }
        band[[field]] <- vals
      }
    }
    if (length(band) == 2) {
      w <- if ("weight" %in% present) suppressWarnings(as.numeric(edges_raw$weight)) else rep(NA_real_, nrow(edges_raw))
      bad <- which(!is.na(band$weight_low) & !is.na(band$weight_high) & band$weight_low > band$weight_high)
      bad <- union(bad, which(!is.na(w) & !is.na(band$weight_low) & band$weight_low > w))
      bad <- union(bad, which(!is.na(w) & !is.na(band$weight_high) & band$weight_high < w))
      if (length(bad) > 0) {
        blocking <- c(blocking, sprintf(
          "Edges file, row %d: the uncertainty band (weight_low to weight_high) must contain the weight.", sort(bad) + 1
        ))
      }
    }

    if ("confidence" %in% present) {
      raw <- edges_raw$confidence
      raw_chr <- trimws(as.character(raw))
      blank <- .pf_is_blank(raw)
      numeric_vals <- suppressWarnings(as.numeric(raw))
      bad_type <- which(!blank & is.na(numeric_vals))
      if (length(bad_type) > 0) {
        blocking <- c(blocking, sprintf(
          "Edges file, row %d: confidence '%s' is not a number.", bad_type + 1, raw_chr[bad_type]
        ))
      }
      bad_range <- which(!blank & !is.na(numeric_vals) & (numeric_vals < 0 | numeric_vals > 1))
      if (length(bad_range) > 0) {
        blocking <- c(blocking, sprintf(
          "Edges file, row %d: confidence %s is outside the valid range [0, 1].", bad_range + 1, numeric_vals[bad_range]
        ))
      }
    }
  }

  list(blocking = blocking, warnings = warn)
}

preflight_import <- function(nodes_raw, edges_raw = NULL, schema = get_default_dpsir_schema()) {
  nodes_result <- preflight_import_nodes(nodes_raw, schema)
  edges_result <- if (is.null(edges_raw)) {
    list(blocking = character(), warnings = character())
  } else {
    preflight_import_edges(edges_raw)
  }

  # Every link must point at node ids. A file that uses the factors' names
  # (a readable table) is caught here, with the fix, instead of at Review.
  ends_blocking <- character()
  if (!is.null(edges_raw) && nrow(as.data.frame(edges_raw)) > 0 && all(c("from", "to") %in% names(edges_raw)) &&
      "id" %in% names(nodes_raw)) {
    ids <- trimws(as.character(nodes_raw$id))
    # The factors' names: `label`, or a column the hints above would rename to it.
    label_col <- intersect(c("label", .pf_node_aliases$label), names(nodes_raw))
    labels <- if (length(label_col)) trimws(as.character(nodes_raw[[label_col[1]]])) else character()
    ends <- unique(c(trimws(as.character(edges_raw$from)), trimws(as.character(edges_raw$to))))
    unknown <- setdiff(ends[!is.na(ends) & nzchar(ends)], ids)
    if (length(unknown) > 0) {
      as_labels <- unknown[unknown %in% labels]
      if (length(as_labels) > 0) {
        ends_blocking <- c(ends_blocking, sprintf(
          "Edges file: 'from' and 'to' must hold node ids, not names - e.g. '%s' is the label of node '%s'. Replace each name by its id from the nodes file.",
          as_labels[1], ids[match(as_labels[1], labels)]))
      }
      other <- setdiff(unknown, as_labels)
      if (length(other) > 0) {
        ends_blocking <- c(ends_blocking, sprintf(
          "Edges file: '%s' (in from/to) is not the id of any node in the nodes file.", utils::head(other, 10)))
      }
    }
  }

  list(
    blocking = c(nodes_result$blocking, edges_result$blocking, ends_blocking),
    warnings = c(nodes_result$warnings, edges_result$warnings)
  )
}

normalize_dpsir_nodes <- function(nodes, schema = get_default_dpsir_schema()) {
  nodes <- as.data.frame(nodes, stringsAsFactors = FALSE)
  nodes$id <- trimws(as.character(nodes$id))
  nodes$label <- as.character(nodes$label)
  nodes$dpsir_category <- trimws(as.character(nodes$dpsir_category))
  # Audit: an imported file without `subsystem` crashed the Graph tab's
  # subsystem filter; it is optional, so default to empty.
  if (!"subsystem" %in% names(nodes)) nodes$subsystem <- if (nrow(nodes) == 0) character() else ""
  nodes$subsystem <- ifelse(is.na(nodes$subsystem), "", as.character(nodes$subsystem))

  # Revisao 2 (30/09): uncertainty/controllability removed (never used in
  # any calculation); dropped from older files, like temporal_scale.
  nodes$uncertainty <- NULL
  nodes$controllability <- NULL

  # Revisao 1, Fase 5: self_regulation deixou de ser um vocabulario
  # categorico (none/low/medium/high) e virou uma fracao continua em
  # [0,1) - ver R/temporal.R pro motivo real testado (as magnitudes
  # categoricas antigas oscilam em vez de decair na equacao de diferenca
  # discreta do motor temporal). Missing entirely e o caso normal (default
  # 0, mesmo comportamento de sempre) - ver R/loop_analysis.R's
  # self_regulation_diagonal(). Um savepoint/CSV de antes desta mudanca
  # ainda pode trazer as strings antigas - mapeadas aqui pra um valor
  # numerico so pra nao quebrar ao carregar, nao e o caminho principal.
  # Revisao 2, item A8 (D20): the default is 0.5 - half of a deviation
  # fades each window. A file that already has the column keeps the values
  # it stores; an older savepoint without the column keeps its old
  # behaviour (0), set by read_savepoint() before normalizing.
  if (!"self_regulation" %in% names(nodes)) {
    nodes$self_regulation <- DEFAULT_SELF_REGULATION
  } else {
    raw <- nodes$self_regulation
    legacy_levels <- c(none = 0, low = 0.2, medium = 0.4, high = 0.6)
    is_legacy_string <- as.character(raw) %in% names(legacy_levels)
    numeric_values <- suppressWarnings(as.numeric(raw))
    numeric_values[is_legacy_string] <- legacy_levels[as.character(raw)[is_legacy_string]]
    numeric_values[is.na(numeric_values)] <- DEFAULT_SELF_REGULATION
    nodes$self_regulation <- numeric_values
  }

  # Revisao 1, Fase 5: tendencia exogena propria do no (crescimento
  # populacional, tendencia de consumo), independente das arestas - ver
  # R/temporal.R. Opcional, default 0 (constante, comportamento de hoje).
  if (!"growth_rate" %in% names(nodes)) {
    nodes$growth_rate <- 0
  } else {
    nodes$growth_rate <- suppressWarnings(as.numeric(nodes$growth_rate))
    nodes$growth_rate[is.na(nodes$growth_rate)] <- 0
  }

  # Revisao 2, item C0 (D23): the measurement layer. reference_value is the
  # factor's initial level (> 0) and sd its typical variation, both in the
  # factor's own units. Blank stays NA (the engine then uses 1, i.e. the
  # model's own units) - no longer silently turned into 1, so the app can
  # tell "not given" from "1".
  if (!"reference_value" %in% names(nodes)) {
    nodes$reference_value <- NA_real_
  } else {
    nodes$reference_value <- suppressWarnings(as.numeric(nodes$reference_value))
    nodes$reference_value[!is.na(nodes$reference_value) & nodes$reference_value <= 0] <- NA_real_
  }
  # Revisao 2, Fase D: optional ceiling (or floor, for a negative growth
  # rate) of the base level reached through growth, in the factor's own
  # units. Blank = no ceiling.
  if (!"growth_cap" %in% names(nodes)) {
    nodes$growth_cap <- NA_real_
  } else {
    nodes$growth_cap <- suppressWarnings(as.numeric(nodes$growth_cap))
    nodes$growth_cap[!is.na(nodes$growth_cap) & nodes$growth_cap <= 0] <- NA_real_
  }
  if (!"sd" %in% names(nodes)) {
    nodes$sd <- NA_real_
  } else {
    nodes$sd <- suppressWarnings(as.numeric(nodes$sd))
    nodes$sd[!is.na(nodes$sd) & nodes$sd <= 0] <- NA_real_
  }

  # Descricao livre e opcional do no (uma frase explicando o que o fator
  # representa) - pedido do usuario pra documentar a rede pra um leitor
  # que nao participou da modelagem. Mesmo padrao ja usado por outros
  # campos de texto livre (reference nas arestas): default "", nunca NA,
  # sem validacao de formato.
  if (!"descriptor" %in% names(nodes)) {
    nodes$descriptor <- ""
  } else {
    nodes$descriptor[is.na(nodes$descriptor)] <- ""
    nodes$descriptor <- trimws(as.character(nodes$descriptor))
  }

  # Segunda rodada da Revisao 1: threshold deixou de ser atributo de
  # ARESTA e virou atributo de NO (renomeado `activation_threshold`) - um
  # unico gatilho por State, disparando TODAS as suas arestas de saida
  # juntas, em vez de um gatilho independente por aresta individual (ver
  # R/loop_analysis.R's build_threshold_matrix()). Mesmo padrao opcional
  # de sempre: ausente/NA e o caso normal ("sempre ligado", comportamento
  # de hoje), so significativo pra um no de categoria State - validado no
  # formulario (mod_data.R), nao aqui.
  # Revisao 2, item C0 (D23): the State's threshold is a LEVEL in the
  # factor's own units (threshold_level), with a direction: "auto" (from the
  # sign of level - reference: below it = a falling State, above = a rising
  # one) or "both" (either way). The older activation_threshold (a fraction
  # f of reference_value, direction-free, |x| / ref >= f) is converted to
  # level = ref * (1 - f) with direction "both", which reproduces the older
  # criterion exactly (engine unit sd = 1: |x| >= f * ref), then dropped.
  level <- if ("threshold_level" %in% names(nodes)) suppressWarnings(as.numeric(nodes$threshold_level)) else rep(NA_real_, nrow(nodes))
  direction <- if ("threshold_direction" %in% names(nodes)) tolower(trimws(as.character(nodes$threshold_direction))) else rep(NA_character_, nrow(nodes))
  if ("activation_threshold" %in% names(nodes)) {
    f <- suppressWarnings(as.numeric(nodes$activation_threshold))
    legacy <- !is.na(f) & is.na(level)
    ref_eff <- ifelse(is.na(nodes$reference_value), 1, nodes$reference_value)
    level[legacy] <- ref_eff[legacy] * (1 - f[legacy])
    direction[legacy] <- "both"
  }
  direction[is.na(direction) | direction == ""] <- "auto"
  direction[is.na(level)] <- NA_character_
  nodes$threshold_level <- level
  nodes$threshold_direction <- direction
  # Revisao 3 (D6): the threshold's uncertainty band (same units). Kept only
  # with a threshold and on the right side of it; a bound equal to the level
  # adds nothing.
  for (field in c("threshold_low", "threshold_high")) {
    b <- if (field %in% names(nodes)) suppressWarnings(as.numeric(nodes[[field]])) else rep(NA_real_, nrow(nodes))
    b[is.na(level)] <- NA_real_
    b[!is.na(b) & (if (field == "threshold_low") b > level else b < level)] <- NA_real_
    nodes[[field]] <- b
  }
  nodes$activation_threshold <- NULL

  # `temporal_scale` foi aposentado (ver R/schema.R) - removida aqui, nao
  # so ignorada, se um savepoint/CSV antigo ainda trouxer a coluna.
  #
  # Bug real, encontrado so ao testar ao vivo (carregar um savepoint
  # antigo com `temporal_scale`, editar um no existente): deixar a coluna
  # "so ignorada" (sem remover) fazia `rv$nodes` (carregado, com
  # `temporal_scale`) e o `new_row` reconstruido pelo formulario (sem
  # `temporal_scale`, ja que o formulario nao pergunta mais por ela) terem
  # um NUMERO DIFERENTE de colunas - `rv$nodes[idx, ] <- new_row`
  # (mod_data.R) faz a atribuicao POSICIONALMENTE quando as colunas nao
  # batem, nao por nome, deslocando every valor uma posicao a partir de
  # onde a coluna faltante ficaria (self_regulation acabava gravado na
  # posicao de temporal_scale, growth_rate na de self_regulation, etc, e
  # reference_value virava o proprio id do no por causa da reciclagem).
  # Remover a coluna aqui garante que `rv$nodes` sempre tem exatamente o
  # mesmo conjunto de colunas que o formulario produz, nao importa se os
  # dados de origem (savepoint/CSV) tinham `temporal_scale` ou nao.
  nodes$temporal_scale <- NULL

  # Revisao 2, item B1 (specification V1): an Impact is an ecological,
  # service or welfare endpoint, with a social value v in [0, 1] (forced to
  # 1 for ecological endpoints). Blank for every other category.
  # Revisao 2, item 2.6: by role, so a renamed impact level still counts.
  is_impact <- roles_of(nodes$dpsir_category, schema) %in% "impact"
  ec <- if ("endpoint_class" %in% names(nodes)) tolower(trimws(as.character(nodes$endpoint_class))) else rep(NA_character_, nrow(nodes))
  ec[is.na(ec) | ec == ""] <- NA_character_
  ec[is_impact & is.na(ec)] <- "ecological"
  ec[!is_impact] <- NA_character_
  nodes$endpoint_class <- ec

  v <- if ("value_v" %in% names(nodes)) suppressWarnings(as.numeric(nodes$value_v)) else rep(NA_real_, nrow(nodes))
  v[is_impact & (is.na(v) | ec == "ecological")] <- 1
  v[!is_impact] <- NA_real_
  nodes$value_v <- v

  nodes
}

normalize_dpsir_edges <- function(edges) {
  edges <- as.data.frame(edges, stringsAsFactors = FALSE)

  if (nrow(edges) == 0) {
    return(edges)
  }

  edges$from <- trimws(as.character(edges$from))
  edges$to <- trimws(as.character(edges$to))

  # Revisao 2, item B6: sign aliases -> positive/negative.
  if ("interaction_type" %in% names(edges)) {
    it <- trimws(as.character(edges$interaction_type))
    aliased <- !is.na(it) & tolower(it) %in% names(interaction_type_aliases())
    it[aliased] <- interaction_type_aliases()[tolower(it[aliased])]
    edges$interaction_type <- it
  }

  # Revisao 2, item 0.7 + Fase 1: every edge ends up with |beta|, an
  # uncertainty band, a class and where its value came from - a blank CELL
  # gets the class/default value too, not only a missing column
  # (R/structural.R, normalize_edge_strength()).
  edges <- normalize_edge_strength(edges)

  # `threshold` foi movido de aresta pra no (ver normalize_dpsir_nodes()'s
  # `activation_threshold`) - removida aqui, nao so ignorada, pelo mesmo
  # motivo real ja documentado pra `temporal_scale`: manter `rv$edges`
  # sempre com o mesmo conjunto de colunas que o formulario produz (que
  # nao pergunta mais por isso), evitando o bug de atribuicao posicional
  # `rv$edges[idx, ] <- new_row` deslocar valores pra coluna errada.
  edges$threshold <- NULL

  # Optional free-text citation for the edge (DOI, URL, or a plain reference
  # like "Smith et al. 2020") - deliberately not format-validated, the same
  # way evidence_type's sibling free-text fields aren't. Defaults to "" so
  # older savepoints/CSVs without the column keep working unchanged.
  if (!"reference" %in% names(edges)) {
    edges$reference <- ""
  } else {
    edges$reference[is.na(edges$reference)] <- ""
    edges$reference <- trimws(as.character(edges$reference))
  }

  edges
}

validate_required_fields <- function(data, required_fields, object_name) {
  missing_fields <- setdiff(required_fields, names(data))

  if (length(missing_fields) > 0) {
    stop(
      paste(
        object_name,
        "is missing required fields:",
        paste(missing_fields, collapse = ", ")
      ),
      call. = FALSE
    )
  }

  invisible(TRUE)
}

validate_dpsir_categories <- function(nodes, schema) {
  valid_categories <- schema_categories(schema)

  invalid <- is.na(nodes$dpsir_category) |
    !nodes$dpsir_category %in% valid_categories

  if (any(invalid)) {
    stop(
      paste(
        "Invalid DPSIR categories:",
        paste(unique(nodes$dpsir_category[invalid]), collapse = ", ")
      ),
      call. = FALSE
    )
  }

  invisible(TRUE)
}

validate_unique_node_ids <- function(nodes) {
  duplicated_ids <- unique(nodes$id[duplicated(nodes$id)])

  if (length(duplicated_ids) > 0) {
    stop(
      paste("Duplicated node ids:", paste(duplicated_ids, collapse = ", ")),
      call. = FALSE
    )
  }

  invisible(TRUE)
}

validate_dpsir_nodes <- function(nodes, schema = get_default_dpsir_schema()) {
  validate_required_fields(
    nodes,
    get_required_dpsir_node_fields(),
    "Nodes table"
  )

  nodes <- normalize_dpsir_nodes(nodes, schema)

  validate_unique_node_ids(nodes)
  validate_dpsir_categories(nodes, schema)

  invisible(TRUE)
}

validate_edge_node_existence <- function(nodes, edges) {
  invalid_from <- !edges$from %in% nodes$id
  invalid_to <- !edges$to %in% nodes$id

  if (any(invalid_from)) {
    stop(
      paste(
        "Edges contain invalid 'from' node ids:",
        paste(unique(edges$from[invalid_from]), collapse = ", ")
      ),
      call. = FALSE
    )
  }

  if (any(invalid_to)) {
    stop(
      paste(
        "Edges contain invalid 'to' node ids:",
        paste(unique(edges$to[invalid_to]), collapse = ", ")
      ),
      call. = FALSE
    )
  }

  invisible(TRUE)
}

validate_dpsir_edge_logic <- function(nodes, edges, schema) {
  allowed_connections <- schema_allowed_connections(schema)
  node_categories <- setNames(nodes$dpsir_category, nodes$id)
  invalid_edges <- character()

  for (i in seq_len(nrow(edges))) {
    from_id <- edges$from[i]
    to_id <- edges$to[i]

    from_category <- unname(node_categories[from_id])
    to_category <- unname(node_categories[to_id])
    allowed_targets <- allowed_connections[[from_category]]

    if (is.null(allowed_targets) || !to_category %in% allowed_targets) {
      invalid_edges <- c(
        invalid_edges,
        paste0(
          from_id,
          " (",
          from_category,
          ") -> ",
          to_id,
          " (",
          to_category,
          ")"
        )
      )
    }
  }

  if (length(invalid_edges) > 0) {
    stop(
      paste(
        "Invalid DPSIR edge connections:",
        paste(invalid_edges, collapse = "; ")
      ),
      call. = FALSE
    )
  }

  invisible(TRUE)
}

validate_dpsir_edges <- function(nodes, edges, schema = get_default_dpsir_schema()) {
  validate_required_fields(
    edges,
    get_required_dpsir_edge_fields(),
    "Edges table"
  )

  nodes <- normalize_dpsir_nodes(nodes, schema)
  edges <- normalize_dpsir_edges(edges)

  if (nrow(edges) == 0) {
    return(invisible(TRUE))
  }

  validate_edge_node_existence(nodes, edges)
  validate_dpsir_edge_logic(nodes, edges, schema)

  # Revisao 2, item 0.7: a blank sign used to be read as +1 by
  # build_interaction_matrix(). It is an error now, wherever the edge came
  # from (form, CSV, savepoint).
  sign <- if ("interaction_type" %in% names(edges)) trimws(as.character(edges$interaction_type)) else rep(NA_character_, nrow(edges))
  bad_sign <- which(is.na(sign) | !sign %in% c("positive", "negative"))
  if (length(bad_sign) > 0) {
    stop(
      paste0(
        "Every edge needs a sign (positive or negative). Missing or invalid on: ",
        paste(sprintf("%s -> %s", edges$from[bad_sign], edges$to[bad_sign]), collapse = ", "),
        "."
      ),
      call. = FALSE
    )
  }

  invisible(TRUE)
}

is_valid_dpsir_network <- function(nodes, edges = NULL, schema = get_default_dpsir_schema()) {
  tryCatch(
    {
      validate_dpsir_nodes(nodes, schema)

      if (!is.null(edges)) {
        validate_dpsir_edges(nodes, edges, schema)
      }

      TRUE
    },
    error = function(e) {
      FALSE
    }
  )
}

# =====================================================
# VALIDACAO DE ENTRADA DO GRAFO
# =====================================================

validate_nodes <- function(nodes, schema = get_default_dpsir_schema()) {
  if (is.null(nodes) || !is.data.frame(nodes)) {
    stop("Nodes must be a data.frame.", call. = FALSE)
  }

  validate_dpsir_nodes(nodes, schema)
  invisible(TRUE)
}

validate_edges <- function(edges) {
  if (is.null(edges)) {
    return(invisible(TRUE))
  }

  if (!is.data.frame(edges)) {
    stop("Edges must be a data.frame.", call. = FALSE)
  }

  validate_required_fields(
    edges,
    get_required_dpsir_edge_fields(),
    "Edges table"
  )

  invisible(TRUE)
}

validate_graph_inputs <- function(nodes, edges = NULL, schema = get_default_dpsir_schema()) {
  validate_nodes(nodes, schema)

  if (!is.null(edges)) {
    validate_edges(edges)
    validate_dpsir_edges(nodes, edges, schema)
  }

  invisible(TRUE)
}
