# Supplementary tables of the paper

The tables of Supplements S5–S7, written from the savepoints in [`docs/`](../docs/) by
[`data-raw/manuscript_supplement.R`](../data-raw/manuscript_supplement.R). The `.md`
files hold the same tables in readable form.

| Supplement | Content | Where |
|---|---|---|
| S1 | Tool search: protocol and table with a source for each cell | [`analysis/tool_search/`](../analysis/tool_search/) |
| S2 | Calibration, validation and comparison of networks, outside the app | [`analysis/templates/validate_network.R`](../analysis/templates/validate_network.R), [`analysis/validation_srilanka/`](../analysis/validation_srilanka/) |
| S3 | Plain-language guide to inputs and results | Supplementary Material document |
| S4 | Empty templates of the factor and link tables | [`templates/`](../templates/) |
| S5 | Port | `S5_port_*` here; [savepoint](../docs/example_port.idpsir.json) |
| S6 | Kenyan reef fishery | `S6_kenya_*` here; [savepoint](../docs/example_mangi.idpsir.json), [first run](../docs/example_mangi_default.idpsir.json) |
| S7 | Sri Lankan fishery | `S7_srilanka_*` here; [savepoint](../docs/example_gnanapragasam.idpsir.json), [first run](../docs/example_gnanapragasam_default.idpsir.json), [variant without aid → fleet](../docs/example_gnanapragasam_noaidfleet.idpsir.json) |
| S8 | Pre-registration of the simulation experiment | [`analysis/sim_networks/PREREGISTRO.md`](../analysis/sim_networks/PREREGISTRO.md) |

To rebuild a network in the app, import `S*_factors.csv` (Nodes) and `S*_links.csv`
(Edges) with **Start → Import CSV files**, or load the savepoint with **Start → Load
savepoint**, which also brings the scenarios. The columns are described in
[`templates/README.md`](../templates/README.md).
