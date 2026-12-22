# Empty templates

Two header-only CSV files to fill in a spreadsheet (Excel, LibreOffice, Google Sheets)
and import in the app (**Start → Import CSV files**). The same files can be downloaded
from the app itself ("Empty templates" on the Import card).

- `factors_template.csv` — one row per factor (node).
- `links_template.csv` — one row per link (edge). Optional at import: links can also be
  added in the app.

Keep the header row as it is. Leave a cell empty to use the default. Save as CSV
(comma-separated, UTF-8). Only `id`, `label` and `dpsir_category` (factors) and `from`,
`to` and `interaction_type` (links) are required; the rest can be filled in later, in
the app or in the file. The app checks the file when you import it and lists any problem
with its row number.

Filled-in examples with the same columns: the supplement tables of the paper
([`supplement/`](../supplement/): `S5_port_*`, `S6_kenya_*`, `S7_srilanka_*`) and `data/` in this repository.

## Factors (`factors_template.csv`)

| Column | Description |
|---|---|
| `id` | Short, unique identifier (e.g. D1, P2, S1); used by the links in `from` and `to`. Required. |
| `label` | Name of the factor as shown in the app and figures. Required. |
| `dpsir_category` | DPSIR level: Driver, Pressure, State, Impact or Response. Required. |
| `subsystem` | Group used to filter and summarise (e.g. Water, Ecosystem, Human welfare). Optional. |
| `self_regulation` | Share of a deviation that fades by itself in one time window, 0 to 1; default 0.5. Temporal reading only. |
| `growth_rate` | The factor's own trend per window (e.g. 0.037 = +3.7% a year); default 0. Temporal reading only. |
| `growth_cap` | Level, in the factor's units, at which growth stops. Optional. |
| `reference_value` | Usual level of the factor in its own units. Optional; allows pushes and thresholds in real units. |
| `sd` | Standard deviation in the same units. Optional; converts units into standard deviations. |
| `threshold_level` | States only: critical level, in the factor's units, beyond which the State passes its effects on. Empty = always passes. |
| `threshold_low` | States with a threshold only: lower bound of the threshold's uncertainty band (e.g. a confidence interval), same units. Optional. |
| `threshold_high` | Upper bound of that band. Optional. |
| `threshold_direction` | States with a threshold only: `auto` (the direction comes from the reference level) or `both`. |
| `endpoint_class` | Impacts only: `ecological`, `service` or `welfare`; default ecological. |
| `value_v` | Impacts only: relative value from 0 to 1, used only in the priority; default 1. |
| `descriptor` | Free description of what the factor represents and, where there is one, its indicator (the measured variable and unit, e.g. "stock biomass, kt"). Documentation only; not used in calculations. |

## Links (`links_template.csv`)

Allowed links follow the DPSIR order: Driver → Pressure → State → Impact; a Response can
act on any earlier level, and an Impact can trigger a Response (Impact → Response) when
the response is a rule that reacts to the Impact (this creates a feedback loop).

| Column | Description |
|---|---|
| `from` | `id` of the cause. Required. |
| `to` | `id` of the effect. Required. |
| `interaction_type` | Sign: `positive` (cause up, effect up) or `negative` (cause up, effect down). Required; no default. |
| `strength_class` | Qualitative strength: `weak` (0.15), `moderate` (0.45) or `strong` (0.80). Used when `weight` is empty; empty both = moderate. |
| `weight` | Strength as a standardized path coefficient (β > 0). Empty = taken from the class. |
| `weight_low` | Lower bound of the strength's uncertainty range. Empty = the class range (0–0.30; 0.30–0.60; 0.60–1.00). |
| `weight_high` | Upper bound of the range. |
| `weight_source` | Where the strength comes from: `class`, `default`, `given`, `r2` or `calibrated`. Optional. |
| `evidence_type` | literature, regression, calibration, definition, observational, monitoring, remote_sensing, epidemiological, expert_assessment, policy_document or management_plan. Sets the chance of the link being absent when structural uncertainty is on. |
| `reference` | Source of the link (DOI, report, section of a paper). |
