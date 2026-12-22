# iDPSIR 1.0.1 (2026-12-22)

Same engine and same results as 1.0.0: no number in the paper changes.

- The supplements are numbered in the order the paper cites them, and the files
  written by `data-raw/manuscript_supplement.R` follow: `S1_port_*` is now `S5_port_*`,
  `S2_kenya_*` is `S6_kenya_*` and `S3_srilanka_*` is `S7_srilanka_*` (savepoints too).
  Old to new: S5→S1, S7→S2, S6→S3, S8→S4, S1→S5, S2→S6, S3→S7, S4→S8.
- The tables of Supplements S5–S7 are now in the repository, in `supplement/`.
- The figures of the paper are renumbered (2–6 are now 1–5) in
  `data-raw/manuscript_figures.R`. The workflow figure left the paper and now opens the
  workflow section of the README (`docs/figures/workflow.png` and `.svg`).
- The README gives the Zenodo DOIs.

# iDPSIR 1.0.0 (2026-12-21)

First archived release, the version described in Fonseca & Davanso (submitted to
*Ocean & Coastal Management*). It contains:

- the app (R/Shiny, also in the browser at <https://gfonseca-unifesp.github.io/iDPSIR/>):
  DPSIR networks with standardized link strengths and uncertainty bands, the static
  sufficiency reading with confidence by resampling (strengths, structural uncertainty
  by evidence type and threshold bands), State triggers, Impact relevance and priority,
  the optional temporal simulation, Data needs, figure download and the HTML report;
- the savepoints of the three cases in `docs/` (port, Kenyan reef fishery, Sri Lankan
  fishery), with the first-run versions and the Sri Lankan variant without aid → fleet;
- the analyses in `analysis/`: validation of the Sri Lankan case, the simulated-network
  experiment with its pre-registration, the interaction screening, the tool search and
  the general validation template (`analysis/templates/validate_network.R`);
- empty templates of the factor and link tables in `templates/`;
- `data-raw/manuscript_build.R`, which produces every number in the paper; the cited
  values are frozen in `tests/testthat/fixtures/manuscript_numbers.json` and checked by
  the test suite.

The change history before this release is in `docs/CHANGELOG.md`.
