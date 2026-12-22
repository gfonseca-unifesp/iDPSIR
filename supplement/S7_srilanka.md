# Supplementary Material S7. Sri Lankan small-scale fishery, parameterized from Gnanapragasam et al. (2026) (Section 5.3)

Savepoints (Start -> Load savepoint): `S7_example_gnanapragasam.idpsir.json` (published network and scenario, 2005-2030; in the repository `docs/example_gnanapragasam.idpsir.json`, built by `data-raw/gnanapragasam2026_build.R`), `S7_example_gnanapragasam_default.idpsir.json` (first run) and `S7_example_gnanapragasam_noaidfleet.idpsir.json` (variant without aid -> fleet). Network only, as CSV: `S7_srilanka_factors.csv` and `S7_srilanka_links.csv` (Start -> Import CSV files). One window = one year; window 0 = 2004. Observed effort: `data/gnanapragasam2026_effort_observed.csv`. The fit of the two aid strengths, the out-of-sample test and the comparison of networks are described in Supplement S2.

**Table S7.1. Parameters and sources.**

| Item | Value | Source |
|---|---|---|
| Window length | 1 year | Annual statistics (article, 1990-2021) |
| Window 0 | 2004 | Last year before the post-tsunami aid |
| Effort SD (P1, D3, R3 units) | 4877 thousand kW-days | SD of the 1990-2021 series digitized from Fig. 4 (vector figure) |
| Effort in 2004 (reference, P1 and D3) | 8328 thousand kW-days | Fig. 4 (digitized) |
| Fishing effort -> Fish stock (beta) | -0.825 | sqrt(R2 = 0.68), CPUE vs effort (section 3.3); sign: more effort, less stock |
| Fishing effort -> Fish stock (band) | 0.622 - 1.027 | 95% interval of beta from R2 and n = 32 years |
| Carrying capacity K | 690 kt | 2 x B_MSY; B_MSY = 1.5 x H_MSY (section 3.5.1, Table 3) |
| Intrinsic growth r | 1.33 per year | 4 x H_MSY / K (Gordon-Schaefer) |
| Fish stock in 2004 (reference) | 504.4 kt | Equilibrium K (1 - E / E_max) at the 2004 effort; reproduces Table 4 |
| Fish stock SD | 108.9 kt | (K / E_max) x effort SD |
| Fish stock self-regulation | 1 | Biomass taken at its Schaefer equilibrium each year (r = 1.33/yr: recovery rate r B / K about 0.72/yr); sr = 1 keeps the temporal equilibrium equal to B(E) |
| Fish stock threshold (B_MSY) | 345.2 kt (falling) | B_MSY = 1.5 x H_MSY (article). B_lim = 0.5 B_MSY (convention) was tested and is never crossed |
| Coastal population growth | 0.8% per year | External (national statistics), not in the article |
| Coastal population in 2004 | 19.4 million | External (national statistics), not in the article |
| Per-capita demand growth | 2.3% per year | Consumption doubled over three decades (section 3.1, Fig. 5) |
| Per-capita demand ceiling | 31 kg per person | Peak of 31 kg in 2016 (section 3.1) |
| Per-capita demand in 2004 | 23.5 kg per person | 31 kg discounted at 2.3%/yr back to 2004 |
| Fleet capacity growth | 1% per year | Effort trend 1990-2004 (Fig. 4), before the aid |
| Fleet capacity self-regulation | 0.02 | Boats persist; effort stayed on a plateau after the aid (Fig. 4) |
| Post-tsunami aid -> Fleet capacity | 0.34 | Fitted with the post-war aid by least squares to Fig. 4, 2006-2021 (R2 = 0.93; a common value fits worse, R2 = 0.84) |
| Post-war aid -> Fleet capacity | 0.08 | Fitted with the post-tsunami aid (same fit) |
| Aid periods | 2005-2009 (windows 1-5); 2010-2012 (windows 6-8) | Section 3.1 and Fig. 6 |
| Fleet capacity -> Fishing effort | 0.85 (band 0.75 - 0.95) | Effort = boat power x fishing days (section 2.2.1): capacity sets effort; kept below 0.9 so the three drivers of effort explain at most 100% of its variation |
| Fleet motorization in 2004 / SD | 40% / 15.5 points | Fleet split 60:40 non-motorized before 2004, 60:40 motorized now (section 3.4); SD calibrated to that rise |
| Effort-based quota -> Fishing effort | 1 (definitional) | The quota cuts effort directly, in effort units |
| Quota size | 5% of 2021 effort = 827; 25% = 4,133 thousand kW-days | Table 4 (5% = MSY, 25% = MEY) |
| Flow factors' self-regulation | 1 (no memory) | Effort, demand, catch and income are flows, not stocks |
| Other edge strengths | classes weak 0.15 / moderate 0.45 / strong 0.80 | Qualitative links (section 3, Table 2) |

**Table S7.2. Factors.**

| Id | Factor | DPSIR level | Subsystem | Self-regulation | Growth rate | Growth cap | Reference level | SD | Threshold (direction) | Impact class | Value v | Description |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| D1 | Coastal population | Driver | Sri Lanka small-scale fisheries | 0.5 | 0.008 |  | 19.4 |  |  |  |  | Population of Sri Lanka, millions (base-level trend only). |
| D2 | Per-capita fish demand | Driver | Sri Lanka small-scale fisheries | 1 | 0.023 | 31 | 23.5 |  |  |  |  | Fish consumption per person, kg/yr; doubled in three decades and peaked at 31 kg in 2016. |
| D3 | Fleet capacity (boats x power) | Driver | Sri Lanka small-scale fisheries | 0.02 | 0.01 |  | 8328 | 4877 |  |  |  | Fishing capacity of the fleet, in the same units as effort (thousand kW-days/yr). |
| D4 | Indian trawler incursions | Driver | Sri Lanka small-scale fisheries | 1 |  |  |  |  |  |  |  | Transboundary incursions by Indian bottom trawlers (qualitative in the article). |
| P1 | Fishing effort | Pressure | Sri Lanka small-scale fisheries | 1 |  |  | 8328 | 4877 |  |  |  | Standardized fishing effort, thousand kW-days/yr (Fig. 4). |
| P2 | Illegal bottom trawling | Pressure | Sri Lanka small-scale fisheries | 1 |  |  |  |  |  |  |  | Fishing pressure from illegal (mostly Indian) bottom trawling. |
| S1 | Fish stock (biomass) | State | Sri Lanka small-scale fisheries | 1 |  |  | 504.4 | 108.9 | 345.2 (auto) |  |  | Fish biomass, kt; Gordon-Schaefer equilibrium with the article's MSY benchmarks. |
| S2 | Fleet motorization (% motorized) | State | Sri Lanka small-scale fisheries | 1 |  |  | 40 | 15.5 |  |  |  | Share of motorized boats in the fleet, %; 40% before the tsunami, 60% now. |
| I1 | Catch decline | Impact | Sri Lanka small-scale fisheries | 1 |  |  |  |  |  | service | 1 | Loss of catch (in 2021 the catch equals pre-tsunami levels with twice the effort). |
| I2 | Fisher income loss | Impact | Sri Lanka small-scale fisheries | 1 |  |  |  |  |  | welfare | 1 | Loss of fishers' income. |
| I3 | Conflict with Indian fishermen | Impact | Sri Lanka small-scale fisheries | 0.5 |  |  |  |  |  | welfare | 0.6 | Conflicts with Indian fishers (arrests, lost fishing grounds). |
| I4 | Traditional fishing decline | Impact | Sri Lanka small-scale fisheries | 0.5 |  |  |  |  |  | welfare | 0.5 | Decline of the non-motorized traditional fleet. |
| I5 | Loss of traditional fishing culture | Impact | Sri Lanka small-scale fisheries | 0.3 |  |  |  |  |  | welfare | 0.5 | Erosion of traditional practices and local ecological knowledge. |
| R1 | Post-tsunami aid (2005-2009) | Response | Sri Lanka small-scale fisheries | 1 |  |  |  |  |  |  |  | Boats and gear given to rebuild livelihoods after the 2004 tsunami (article: +23% boats by 2008). |
| R2 | Post-war aid (2010-2012) | Response | Sri Lanka small-scale fisheries | 1 |  |  |  |  |  |  |  | Second wave of boats and gear after the end of the civil war in 2009. |
| R3 | Effort-based quota | Response | Sri Lanka small-scale fisheries | 1 |  |  |  | 4877 |  |  |  | Effort-based quota: 5% (MSY) to 25% (MEY) cut, via buybacks or fishing-free days (Table 4). |
| R4 | Combating poaching | Response | Sri Lanka small-scale fisheries | 1 |  |  |  |  |  |  |  | Joint patrols, surveillance and penalties against illegal trawling. |

**Table S7.3. Links and the source of each strength.**

| From | To | Sign | Class | Strength (beta) | Band | Strength from | Evidence type | Reference |
|---|---|---|---|---|---|---|---|---|
| Coastal population | Fishing effort | + | weak | 0.15 | 0-0.3 | class | literature | Gnanapragasam et al. 2026, Marine Policy 189:107095 |
| Per-capita fish demand | Fishing effort | + | moderate | 0.45 | 0.3-0.6 | class | literature | Gnanapragasam et al. 2026, Marine Policy 189:107095 |
| Fleet capacity (boats x power) | Fishing effort | + | strong | 0.85 | 0.75-0.95 | entered | definition | Gnanapragasam et al. 2026, Marine Policy 189:107095 |
| Indian trawler incursions | Illegal bottom trawling | + | strong | 0.8 | 0.6-1 | class | literature | Gnanapragasam et al. 2026, Marine Policy 189:107095 |
| Fishing effort | Fish stock (biomass) | - | strong | 0.825 | 0.622-1.03 | r2 (with n) | regression | Gnanapragasam et al. 2026, Marine Policy 189:107095 |
| Fishing effort | Fleet motorization (% motorized) | + | strong | 0.75 | 0.6-1 | calibrated | calibration | Gnanapragasam et al. 2026, Marine Policy 189:107095 |
| Illegal bottom trawling | Fish stock (biomass) | - | moderate | 0.45 | 0.3-0.6 | class | literature | Gnanapragasam et al. 2026, Marine Policy 189:107095 |
| Fish stock (biomass) | Catch decline | - | strong | 0.8 | 0.6-1 | class | expert_assessment | Gnanapragasam et al. 2026, Marine Policy 189:107095 |
| Fish stock (biomass) | Fisher income loss | - | moderate | 0.45 | 0.3-0.6 | class | expert_assessment | Gnanapragasam et al. 2026, Marine Policy 189:107095 |
| Fish stock (biomass) | Conflict with Indian fishermen | - | moderate | 0.45 | 0.3-0.6 | class | literature | Gnanapragasam et al. 2026, Marine Policy 189:107095 |
| Fleet motorization (% motorized) | Catch decline | + | moderate | 0.45 | 0.3-0.6 | class | literature | Gnanapragasam et al. 2026, Marine Policy 189:107095 |
| Fleet motorization (% motorized) | Conflict with Indian fishermen | + | weak | 0.15 | 0-0.3 | class | expert_assessment | Gnanapragasam et al. 2026, Marine Policy 189:107095 |
| Fleet motorization (% motorized) | Traditional fishing decline | + | strong | 0.8 | 0.6-1 | class | literature | Gnanapragasam et al. 2026, Marine Policy 189:107095 |
| Fleet motorization (% motorized) | Loss of traditional fishing culture | + | moderate | 0.45 | 0.3-0.6 | class | literature | Gnanapragasam et al. 2026, Marine Policy 189:107095 |
| Post-tsunami aid (2005-2009) | Fleet capacity (boats x power) | + | moderate | 0.345 | 0.3-0.6 | calibrated | calibration | Gnanapragasam et al. 2026, Marine Policy 189:107095 |
| Post-tsunami aid (2005-2009) | Fisher income loss | - | moderate | 0.45 | 0.3-0.6 | class | literature | Gnanapragasam et al. 2026, Marine Policy 189:107095 |
| Post-war aid (2010-2012) | Fleet capacity (boats x power) | + | weak | 0.085 | 0-0.3 | calibrated | calibration | Gnanapragasam et al. 2026, Marine Policy 189:107095 |
| Post-war aid (2010-2012) | Fisher income loss | - | moderate | 0.45 | 0.3-0.6 | class | literature | Gnanapragasam et al. 2026, Marine Policy 189:107095 |
| Effort-based quota | Fishing effort | - | strong | 1 | 0.9-1 | entered | definition | Gnanapragasam et al. 2026, Marine Policy 189:107095 |
| Combating poaching | Indian trawler incursions | - | moderate | 0.45 | 0.3-0.6 | class | literature | Gnanapragasam et al. 2026, Marine Policy 189:107095 |

**Table S7.4. Scenario: the pressure and the schedule of the aid programmes, the effort quota and the fight against illegal trawling (window 1 = 2005).**

| Scenario | Push | Factor | Strength (%) | Mode | Start (window) | Duration (windows) |
|---|---|---|---|---|---|---|
| Published scenario, 2005-2030 | pressure | Indian trawler incursions | 100 | every window | 1 | all (26) |
| Published scenario, 2005-2030 | response | Post-tsunami aid (2005-2009) | 100 | for a period | 1 | 5 |
| Published scenario, 2005-2030 | response | Post-war aid (2010-2012) | 100 | for a period | 6 | 3 |
| Published scenario, 2005-2030 | response | Effort-based quota |  85 | for a period | 18 | 13 |
| Published scenario, 2005-2030 | response | Combating poaching | 100 | for a period | 18 | 13 |

**Table S7.5. Data needs of the first run (every setting at its default), temporal reading on.**

| # | Type | Item | Affects | Why | Current source | Suggested source | Effect |
|---|---|---|---|---|---|---|---|
| 1 | State without threshold | Fish stock (biomass) | Catch decline; Fisher income loss; Conflict with Indian fishermen | No threshold: the State never switches its links; thresholds change verdicts as often as strengths | none | monitoring series, legal/quality standard, literature |  |
| 2 | State without threshold | Fleet motorization (% motorized) | Catch decline; Conflict with Indian fishermen | No threshold: the State never switches its links; thresholds change verdicts as often as strengths | none | monitoring series, legal/quality standard, literature |  |
| 3 | Response strength actually applied | Post-tsunami aid (2005-2009) | Catch decline; Fisher income loss; Conflict with Indian fishermen | Assumed fully applied: monitor implementation and compliance | entered | implementation and compliance records, enforcement reports |  |
| 4 | Response strength actually applied | Post-war aid (2010-2012) | Catch decline; Fisher income loss; Conflict with Indian fishermen | Assumed fully applied: monitor implementation and compliance | entered | implementation and compliance records, enforcement reports |  |
| 5 | Response strength actually applied | Effort-based quota | Catch decline; Fisher income loss; Conflict with Indian fishermen | Set at 85%: measure actual implementation and compliance | entered | implementation and compliance records, enforcement reports |  |
| 6 | Response strength actually applied | Combating poaching | Catch decline; Fisher income loss; Conflict with Indian fishermen | Assumed fully applied: monitor implementation and compliance | entered | implementation and compliance records, enforcement reports |  |
| 7 | Driver without growth trend | Indian trawler incursions | - | No growth trend: it changes when a response stops being enough, rarely whether it is | none | trend in official statistics or a monitoring series |  |

