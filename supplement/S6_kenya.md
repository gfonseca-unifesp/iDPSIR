# Supplementary Material S6. Kenyan reef fishery, rebuilt from Mangi et al. (2007) (Section 5.2)

Savepoints: `S6_example_mangi.idpsir.json` (in the repository, `docs/example_mangi.idpsir.json`, built by `data-raw/mangi2007_build.R`) and its first-run version `S6_example_mangi_default.idpsir.json` (`data-raw/first_run_build.R`): load them with Start -> Load savepoint. Network only, as CSV: `S6_kenya_factors.csv` and `S6_kenya_links.csv` (Start -> Import CSV files). One window = one year. The article gives no link strengths: every strength is a class. The only number taken from the article is the coastal population growth of 3.7% per year. Each link cites the section of Mangi et al. (2007), doi:10.1016/j.ocecoaman.2006.10.003.

**Table S6.1. Factors.**

| Id | Factor | DPSIR level | Subsystem | Self-regulation | Growth rate | Growth cap | Reference level | SD | Threshold (direction) | Impact class | Value v | Description |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| D1 | Coastal population | Driver | Society | 1 | 0.037 |  | 2.5 |  |  |  |  | Coastal population, million (2.5 in 1999), growing 3.7% per year (3.1.1). |
| D2 | Poverty | Driver | Society | 1 |  |  |  |  |  |  |  | Share of the population below the poverty line (42%, 3.1.4). |
| D3 | Unemployment | Driver | Society | 1 |  |  |  |  |  |  |  | Unemployment rate (40% in 2001, 3.1.2). |
| D4 | Tourism employment | Driver | Society | 1 |  |  |  |  |  |  |  | Jobs in coastal tourism; when tourism fell (1997-98) boat operators turned to fishing (3.1.5). |
| D5 | Traditional fishing customs | Driver | Society | 1 |  |  |  |  |  |  |  | Customary rules (taboos, elders) that regulate where and how to fish; their decay leads young fishers to non-traditional gears (3.1.3). |
| D6 | Sea warming | Driver | Climate | 1 |  |  |  |  |  |  |  | Rising sea surface temperature (external variability; +1.5 C in the 1998 event, 3.3.4). |
| P1 | General fishing effort | Pressure | Fishery | 1 |  |  |  |  |  |  |  | Number of fishers per km2 and the catch they take (3.2.1-3.2.2); the trend in total catch is the alternative indicator. |
| P2 | Triggerfish fishing | Pressure | Fishery | 1 |  |  |  |  |  |  |  | Fishing of the urchin's predators, e.g. the red-lined triggerfish Balistapus undulatus (3.3.3). |
| P3 | Destructive gear use | Pressure | Fishery | 1 |  |  |  |  |  |  |  | Frequency of use of beach seines and spear guns (3.2.3). |
| P4 | Thermal stress (bleaching) | Pressure | Climate | 1 |  |  |  |  |  |  |  | Coral bleaching episodes driven by warm-water anomalies (3.3.4). |
| S1 | Fish abundance | State | Reef | 0.5 |  |  |  |  |  |  |  | Fish biomass, kg/ha (3.3.1). |
| S2 | Live coral cover | State | Reef | 0.5 |  |  |  |  |  |  |  | Percentage of live hard coral and reef complexity; fished reefs have half the cover of unfished ones (3.3.2). |
| S3 | Sea urchin density | State | Reef | 0.5 |  |  |  |  |  |  |  | Density of grazing and rock-boring urchins (no./m2), released when their predators are fished; they erode the reef and compete with fish (3.3.3). |
| I1 | Declining catch per fisher | Impact | Fishery | 0.5 |  |  |  |  |  | service | 1 | Catch per unit effort, kg per fisher (3-4 kg/day, 3.4.1). |
| I2 | Livelihood benefits compromised | Impact | Human welfare | 0.5 |  |  |  |  |  | welfare | 1 | Share of household income and food that depends on the reef (3.4.2). |
| I3 | Exclusion and conflicts | Impact | Human welfare | 0.5 |  |  |  |  |  | welfare | 1 | Fishers excluded and number of conflicts among reef users (3.4.3). |
| R1 | No-take marine parks | Response | Management | 1 |  |  |  |  |  |  |  | Existing in 2007: four marine parks with no extraction (3.5.1). Also excludes fishers. |
| R2 | Gear restrictions | Response | Management | 1 |  |  |  |  |  |  |  | Existing in 2007: Fisheries Act gear and mesh rules, reserves with gear restrictions; beach seines banned but still used (3.5.1). |
| R3 | Education and awareness | Response | Management | 1 |  |  |  |  |  |  |  | Existing in 2007: awareness campaigns and meetings with fishers (3.5.2). |
| R4 | Tourism-based alternative livelihoods | Response | Management | 1 |  |  |  |  |  |  |  | Recommended (section 6): develop tourism and other income around parks to remove fishers from the reef. |
| R5 | Co-management with access rights | Response | Management | 1 |  |  |  |  |  |  |  | Recommended (section 6): licences, exclusive access rights and collaborative (ICZM) management with local fishers. |
| R6 | Gear exchange with credit | Response | Management | 1 |  |  |  |  |  |  |  | Recommended (section 6): credit to buy authorized gear and compensation for gear declared illegal. |

**Table S6.2. Links, with the section of the article each comes from.**

| From | To | Sign | Class | Strength (beta) | Band | Strength from | Evidence type | Article section | Reference |
|---|---|---|---|---|---|---|---|---|---|
| Coastal population | General fishing effort | + | strong | 0.8 | 0.6-1 | class | literature | 3.1.1 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Poverty | General fishing effort | + | weak | 0.15 | 0-0.3 | class | literature | 3.2.1 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Unemployment | General fishing effort | + | moderate | 0.45 | 0.3-0.6 | class | literature | 3.1.2 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Tourism employment | General fishing effort | - | weak | 0.15 | 0-0.3 | class | literature | 3.1.5 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Coastal population | Triggerfish fishing | + | moderate | 0.45 | 0.3-0.6 | class | literature | 3.2.2 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Poverty | Triggerfish fishing | + | moderate | 0.45 | 0.3-0.6 | class | literature | 3.2.2 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Coastal population | Destructive gear use | + | weak | 0.15 | 0-0.3 | class | literature | 3.1.1 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Poverty | Destructive gear use | + | strong | 0.8 | 0.6-1 | class | literature | 5 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Traditional fishing customs | Destructive gear use | - | moderate | 0.45 | 0.3-0.6 | class | literature | 3.1.3 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Sea warming | Thermal stress (bleaching) | + | strong | 0.8 | 0.6-1 | class | literature | 3.3.4 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| General fishing effort | Fish abundance | - | strong | 0.8 | 0.6-1 | class | literature | 3.3.1 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Destructive gear use | Fish abundance | - | moderate | 0.45 | 0.3-0.6 | class | literature | 3.2.3 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Destructive gear use | Live coral cover | - | strong | 0.8 | 0.6-1 | class | literature | 3.3.2 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Thermal stress (bleaching) | Live coral cover | - | moderate | 0.45 | 0.3-0.6 | class | literature | 3.3.4 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Triggerfish fishing | Sea urchin density | + | strong | 0.8 | 0.6-1 | class | literature | 3.3.3 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Fish abundance | Declining catch per fisher | - | strong | 0.8 | 0.6-1 | class | literature | 3.4.1 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Live coral cover | Declining catch per fisher | - | moderate | 0.45 | 0.3-0.6 | class | literature | 3.3.2 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Sea urchin density | Declining catch per fisher | + | weak | 0.15 | 0-0.3 | class | literature | 3.3.3 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Fish abundance | Livelihood benefits compromised | - | moderate | 0.45 | 0.3-0.6 | class | literature | 3.4.2 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Live coral cover | Livelihood benefits compromised | - | moderate | 0.45 | 0.3-0.6 | class | literature | 3.4.2 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Sea urchin density | Livelihood benefits compromised | + | moderate | 0.45 | 0.3-0.6 | class | literature | 3.3.3 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Fish abundance | Exclusion and conflicts | - | moderate | 0.45 | 0.3-0.6 | class | literature | 3.4.3 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| No-take marine parks | General fishing effort | - | moderate | 0.45 | 0.3-0.6 | class | literature | 3.5.1 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| No-take marine parks | Triggerfish fishing | - | moderate | 0.45 | 0.3-0.6 | class | literature | 3.5.1 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| No-take marine parks | Destructive gear use | - | moderate | 0.45 | 0.3-0.6 | class | literature | 3.5.1 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| No-take marine parks | Exclusion and conflicts | + | moderate | 0.45 | 0.3-0.6 | class | literature | 3.4.3 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Gear restrictions | Destructive gear use | - | strong | 0.8 | 0.6-1 | class | literature | 3.5.1 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Education and awareness | Destructive gear use | - | moderate | 0.45 | 0.3-0.6 | class | literature | 3.5.2 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Tourism-based alternative livelihoods | Tourism employment | + | strong | 0.8 | 0.6-1 | class | literature | 6 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Tourism-based alternative livelihoods | Unemployment | - | moderate | 0.45 | 0.3-0.6 | class | literature | 6 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Co-management with access rights | General fishing effort | - | moderate | 0.45 | 0.3-0.6 | class | literature | 6 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Co-management with access rights | Exclusion and conflicts | - | moderate | 0.45 | 0.3-0.6 | class | literature | 3.5.2 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |
| Gear exchange with credit | Destructive gear use | - | strong | 0.8 | 0.6-1 | class | literature | 6 | Mangi et al. 2007 (doi:10.1016/j.ocecoaman.2006.10.003) |

**Table S6.3. The four scenarios (every push acts in every window; the temporal reading of scenario 4 runs 30 years).**

| Scenario | Push | Factor | Strength (%) | Mode | Start (window) | Duration (windows) |
|---|---|---|---|---|---|---|
| 1. Existing measures, as written | pressure | Coastal population | 100 | every window | 1 | all (30) |
| 1. Existing measures, as written | pressure | Poverty | 100 | every window | 1 | all (30) |
| 1. Existing measures, as written | pressure | Unemployment | 100 | every window | 1 | all (30) |
| 1. Existing measures, as written | pressure | Sea warming | 100 | every window | 1 | all (30) |
| 1. Existing measures, as written | response | No-take marine parks | 100 | every window | 1 | all (30) |
| 1. Existing measures, as written | response | Gear restrictions | 100 | every window | 1 | all (30) |
| 1. Existing measures, as written | response | Education and awareness | 100 | every window | 1 | all (30) |
| 2. Existing measures, as enforced (30%) | pressure | Coastal population | 100 | every window | 1 | all (30) |
| 2. Existing measures, as enforced (30%) | pressure | Poverty | 100 | every window | 1 | all (30) |
| 2. Existing measures, as enforced (30%) | pressure | Unemployment | 100 | every window | 1 | all (30) |
| 2. Existing measures, as enforced (30%) | pressure | Sea warming | 100 | every window | 1 | all (30) |
| 2. Existing measures, as enforced (30%) | response | No-take marine parks |  30 | every window | 1 | all (30) |
| 2. Existing measures, as enforced (30%) | response | Gear restrictions |  30 | every window | 1 | all (30) |
| 2. Existing measures, as enforced (30%) | response | Education and awareness |  30 | every window | 1 | all (30) |
| 3. + Recommended measures | pressure | Coastal population | 100 | every window | 1 | all (30) |
| 3. + Recommended measures | pressure | Poverty | 100 | every window | 1 | all (30) |
| 3. + Recommended measures | pressure | Unemployment | 100 | every window | 1 | all (30) |
| 3. + Recommended measures | pressure | Sea warming | 100 | every window | 1 | all (30) |
| 3. + Recommended measures | response | No-take marine parks |  30 | every window | 1 | all (30) |
| 3. + Recommended measures | response | Gear restrictions |  30 | every window | 1 | all (30) |
| 3. + Recommended measures | response | Education and awareness |  30 | every window | 1 | all (30) |
| 3. + Recommended measures | response | Tourism-based alternative livelihoods | 100 | every window | 1 | all (30) |
| 3. + Recommended measures | response | Co-management with access rights | 100 | every window | 1 | all (30) |
| 3. + Recommended measures | response | Gear exchange with credit | 100 | every window | 1 | all (30) |
| 4. All measures, fully complied | pressure | Coastal population | 100 | every window | 1 | all (30) |
| 4. All measures, fully complied | pressure | Poverty | 100 | every window | 1 | all (30) |
| 4. All measures, fully complied | pressure | Unemployment | 100 | every window | 1 | all (30) |
| 4. All measures, fully complied | pressure | Sea warming | 100 | every window | 1 | all (30) |
| 4. All measures, fully complied | response | No-take marine parks | 100 | every window | 1 | all (30) |
| 4. All measures, fully complied | response | Gear restrictions | 100 | every window | 1 | all (30) |
| 4. All measures, fully complied | response | Education and awareness | 100 | every window | 1 | all (30) |
| 4. All measures, fully complied | response | Tourism-based alternative livelihoods | 100 | every window | 1 | all (30) |
| 4. All measures, fully complied | response | Co-management with access rights | 100 | every window | 1 | all (30) |
| 4. All measures, fully complied | response | Gear exchange with credit | 100 | every window | 1 | all (30) |

**Table S6.4. Data needs, scenario 1 (existing measures, as written), static reading.**

| # | Type | Item | Affects | Why | Current source | Suggested source | Effect |
|---|---|---|---|---|---|---|---|
|  1 | Link behind a tight verdict | Gear restrictions -> Destructive gear use | Declining catch per fisher; Livelihood benefits compromised | Behind a tight verdict: beta +10% moves the net by 0.103 SD | class | regression on monitoring data (r2 with n), a published effect size, or calibration against an observed series | 0.103 |
|  2 | State without threshold | Fish abundance | Declining catch per fisher; Livelihood benefits compromised; Exclusion and conflicts | No threshold: the State never switches its links; thresholds change verdicts as often as strengths | none | monitoring series, legal/quality standard, literature |  |
|  3 | Link behind a tight verdict | Poverty -> Destructive gear use | Declining catch per fisher; Livelihood benefits compromised | Behind a tight verdict: beta +10% moves the net by 0.103 SD | class | regression on monitoring data (r2 with n), a published effect size, or calibration against an observed series | 0.103 |
|  4 | State without threshold | Live coral cover | Declining catch per fisher; Livelihood benefits compromised | No threshold: the State never switches its links; thresholds change verdicts as often as strengths | none | monitoring series, legal/quality standard, literature |  |
|  5 | Link behind a tight verdict | General fishing effort -> Fish abundance | Declining catch per fisher; Livelihood benefits compromised | Behind a tight verdict: beta +10% moves the net by 0.095 SD | class | regression on monitoring data (r2 with n), a published effect size, or calibration against an observed series | 0.095 |
|  6 | State without threshold | Sea urchin density | Declining catch per fisher; Livelihood benefits compromised | No threshold: the State never switches its links; thresholds change verdicts as often as strengths | none | monitoring series, legal/quality standard, literature |  |
|  7 | Link behind a tight verdict | Coastal population -> General fishing effort | Declining catch per fisher; Livelihood benefits compromised | Behind a tight verdict: beta +10% moves the net by 0.080 SD | class | regression on monitoring data (r2 with n), a published effect size, or calibration against an observed series | 0.080 |
|  8 | Link behind a tight verdict | Fish abundance -> Declining catch per fisher | Declining catch per fisher | Behind a tight verdict: beta +10% moves the net by 0.034 SD | class | regression on monitoring data (r2 with n), a published effect size, or calibration against an observed series | 0.034 |
|  9 | Link behind a tight verdict | Destructive gear use -> Live coral cover | Livelihood benefits compromised | Behind a tight verdict: beta +10% moves the net by 0.027 SD | class | regression on monitoring data (r2 with n), a published effect size, or calibration against an observed series | 0.027 |
| 10 | Response strength actually applied | No-take marine parks | Declining catch per fisher; Livelihood benefits compromised; Exclusion and conflicts | Assumed fully applied: monitor implementation and compliance | entered | implementation and compliance records, enforcement reports |  |
| 11 | Response strength actually applied | Gear restrictions | Declining catch per fisher; Livelihood benefits compromised; Exclusion and conflicts | Assumed fully applied: monitor implementation and compliance | entered | implementation and compliance records, enforcement reports |  |
| 12 | Response strength actually applied | Education and awareness | Declining catch per fisher; Livelihood benefits compromised; Exclusion and conflicts | Assumed fully applied: monitor implementation and compliance | entered | implementation and compliance records, enforcement reports |  |

