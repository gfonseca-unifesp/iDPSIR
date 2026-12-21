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
