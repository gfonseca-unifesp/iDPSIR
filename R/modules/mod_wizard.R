# =====================================================
# MOD_WIZARD - WIZARD SHELL (Start/Model/Nodes/Edges/Review/Explore)
# =====================================================
#
# Orquestra os passos guiados (mod_data) e o painel leve de exploracao
# (mod_graph + mod_metrics). Revisao 2, item 3.1: o passo atual vive no
# servidor (reactiveVal) e cada passo e um painel de um tabsetPanel oculto
# (type = "hidden") trocado com updateTabsetPanel() - em vez dos
# conditionalPanel guiados por um numericInput escondido, que dependiam do
# JavaScript do cliente avaliar a condicao (fragil entre maquinas).
# Savepoint fica disponivel em qualquer passo.

WIZARD_STEP_LABELS <- c("Start", "Model", "Nodes", "Edges", "Review and build", "Explore")

mod_wizard_ui <- function(id) {
  ns <- NS(id)

  tagList(
    uiOutput(ns("progress_ui")),

    tabsetPanel(
      id = ns("steps"), type = "hidden", selected = "1",
      tabPanelBody("1", uiOutput(ns("data-start_step"))),
      tabPanelBody("2", uiOutput(ns("data-model_step"))),
      tabPanelBody("3", uiOutput(ns("data-nodes_step"))),
      tabPanelBody("4", uiOutput(ns("data-edges_step"))),
      tabPanelBody("5", uiOutput(ns("data-review_step"))),
    # Explore's tabsetPanel (mod_graph_ui/mod_responses_ui/mod_metrics_ui/
    # mod_report_ui combined) is a LOT of DOM/JS up front - a visNetwork
    # widget, ~12 collapsible bs4Dash boxes, a dozen+ selectize dropdowns,
    # sliders. Embedding it here directly (as before) means every fresh
    # page load ships and initializes all of that immediately, even though
    # step 1 (Start) is the only thing visible - conditionalPanel only
    # hides it with CSS display:none, it's still fully in the DOM. On a
    # user report of the Start step rendering blank with zero error
    # anywhere (not even Shiny's own client-side error text - see
    # CLAUDE.md, "app nao abre uniforme em todos os computadores"), that
    # much upfront JS widget initialization is a real, testable risk
    # factor for exactly this kind of silent client-side failure - so
    # Explore is now built server-side via uiOutput/renderUI, the first
    # time (and only the first time) the user actually reaches step 6.
      tabPanelBody("6", uiOutput(ns("explore_ui")))
    ),

    tags$hr(),
    fluidRow(
      column(width = 3, actionButton(ns("prev_step"), "Back", icon = icon("arrow-left"), width = "100%")),
      # Audit: hidden until a project exists (on step 1 it wrote an empty file).
      column(width = 6, conditionalPanel(
        condition = sprintf("output['%s']", ns("project_loaded")),
        downloadButton(ns("download_savepoint"), "Save savepoint (.idpsir.json)", width = "100%")
      )),
      column(
        width = 3,
        # Next has nowhere left to go once Explore (the last step) is reached,
        # so it stops being rendered there instead of sitting around inert.
        uiOutput(ns("next_ui"))
      )
    )
  )
}

mod_wizard_server <- function(id) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns

    data <- mod_data_server("data")
    # Revisao 3 (D6): the State triggers of the scenario shown, for the
    # Graph tab (filled once the Scenarios module exists).
    shown_gates <- reactiveVal(NULL)
    graph_result <- mod_graph_server(
      "graph", data$schema, data$nodes, data$edges, data$graph, data$positions, data$set_positions,
      epoch = data$epoch, scenario_gates = shown_gates
    )
    responses <- mod_responses_server(
      "responses", data$schema, data$nodes, data$edges, data$graph, data$scenario_state,
      epoch = data$epoch, graph_version = data$graph_version, restore_saved = data$saved_scenarios
    )
    observe({
      sc <- tryCatch(responses$shown_scenario(), error = function(e) NULL)
      gates <- if (!is.null(sc) && !is.null(sc$gates_net) && nrow(sc$gates_net) > 0) sc$gates_net else NULL
      if (!identical(gates, shown_gates())) shown_gates(gates)
    })
    metrics_result <- mod_metrics_server("metrics", data$schema, data$graph)
    mod_report_server(
      "report", data$schema, data$nodes, data$edges, data$graph,
      responses$saved_scenarios, graph_result$graph_snapshots, metrics_result$centrality_params,
      metadata = data$metadata, savepoint_filename = data$savepoint_filename
    )

    # Revisao 2, item 3.1: the current step lives on the server.
    current_step <- reactiveVal(1L)
    go_to_step <- function(n) {
      n <- max(1L, min(as.integer(n), length(WIZARD_STEP_LABELS)))
      current_step(n)
      updateTabsetPanel(session, "steps", selected = as.character(n))
    }

    output$progress_ui <- renderUI({
      tags$div(
        class = "alert alert-secondary",
        tags$strong(paste0(
          "Step ", current_step(), " of ", length(WIZARD_STEP_LABELS),
          ": ", WIZARD_STEP_LABELS[current_step()]
        ))
      )
    })

    output$next_ui <- renderUI({
      if (current_step() < length(WIZARD_STEP_LABELS)) {
        actionButton(ns("next_step"), "Next", icon = icon("arrow-right"), width = "100%", class = "btn-primary")
      }
    })

    # Build Explore's tabsetPanel once, the first time step 6 is reached,
    # and never again - explore_built() only ever flips FALSE -> TRUE, so
    # re-visiting step 6 later does not re-invalidate/rebuild output$explore_ui
    # (which would otherwise wipe graph zoom/selection, entered scenario
    # sliders, etc. every time the user steps away and back).
    explore_built <- reactiveVal(FALSE)

    observeEvent(current_step(), {
      if (identical(current_step(), length(WIZARD_STEP_LABELS)) && !isTRUE(explore_built())) {
        explore_built(TRUE)
      }
    }, ignoreInit = TRUE)

    output$explore_ui <- renderUI({
      req(explore_built())

      tabsetPanel(
        id = ns("explore_tabs"),
        tabPanel("Graph", mod_graph_ui(ns("graph"))),
        tabPanel("Scenarios", mod_responses_ui(ns("responses"))),
        tabPanel("Interpretation", mod_interpretation_ui(ns("responses"))),
        tabPanel("Metrics", mod_metrics_ui(ns("metrics"))),
        tabPanel("Report", mod_report_ui(ns("report")))
      )
    })

    observeEvent(input$prev_step, {
      go_to_step(current_step() - 1L)
    })

    observeEvent(input$next_step, {
      current <- current_step()
      block_reason <- NULL

      if (current == 1 && !isTRUE(data$loaded())) {
        block_reason <- "Choose how to start (new project, import matrices, or savepoint) before continuing."
      } else if (current == 3 && nrow(data$nodes()) == 0) {
        block_reason <- "Add at least one node before continuing."
      } else if (current == 5 && is.null(data$graph())) {
        block_reason <- "Build the graph (the 'Build/Rebuild graph' button) before going to Explore."
      }

      if (is.null(block_reason)) {
        go_to_step(current + 1L)
      } else {
        showNotification(block_reason, type = "warning")
      }
    })

    output$project_loaded <- reactive(isTRUE(data$loaded()))
    outputOptions(output, "project_loaded", suspendWhenHidden = FALSE)

    output$download_savepoint <- downloadHandler(
      filename = function() paste0("project_", Sys.Date(), ".idpsir.json"),
      content = function(file) {
        savepoint <- build_savepoint(
          schema = data$schema(),
          nodes = data$nodes(),
          edges = data$edges(),
          positions = data$positions(),
          # Audit: keep the project name, author, created_at and notes of a
          # loaded savepoint (they were dropped on every re-save).
          metadata = {
            m <- data$metadata() %||% list()
            m[c("project_name", "author", "created_at", "notes")[c("project_name", "author", "created_at", "notes") %in% names(m)]]
          },
          scenario_state = responses$scenario_state(),
          saved_scenarios = responses$saved_scenarios()
        )
        write_savepoint(savepoint, file)
      }
    )
  })
}
