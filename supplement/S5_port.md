# Supplementary Material S5. Port (hypothetical case, Section 5.1)

Savepoint: `S5_example_port.idpsir.json` (in the repository, `docs/example_port.idpsir.json`, built by `data-raw/port_build.R`): load it with Start -> Load savepoint to get the network and the four scenarios. Network only, as CSV: `S5_port_factors.csv` and `S5_port_links.csv` (Start -> Import CSV files). One window = one season; 12 windows. All strengths are classes (weak 0.15, moderate 0.45, strong 0.80), with the class band.

**Table S5.1. Factors.**

| Id | Factor | DPSIR level | Subsystem | Self-regulation | Growth rate | Growth cap | Reference level | SD | Threshold (direction) | Impact class | Value v | Description |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| D1 | Maintenance dredging | Driver | Port operation | 1 |  |  |  |  |  |  |  | Periodic dredging campaigns to keep the access channel navigable. |
| D2 | Cargo terminal (land site) | Driver | Port operation | 1 |  |  |  |  |  |  |  | Cargo terminal and industrial plant on land; its paved area drains to the bay. |
| D3 | Vessel traffic and operation | Driver | Port operation | 1 |  |  |  |  |  |  |  | Ship traffic and berthing operations in the port. |
| P1 | Surface runoff | Pressure | Water | 1 |  |  |  |  |  |  |  | Rainwater runoff from the terminal, carrying metals. |
| P2 | Sediment resuspension | Pressure | Water | 1 |  |  |  |  |  |  |  | Fine sediment put back in suspension by dredging and ship propellers. |
| S1 | Water turbidity | State | Water | 0.7 |  |  |  |  |  |  |  | Water turbidity (clears within weeks once resuspension stops). |
| S2 | Dissolved Zn in water | State | Water | 0.2 |  |  |  |  |  |  |  | Dissolved zinc in the water column (persists; slow to clear). |
| S3 | Dissolved Cu in water | State | Water | 0.2 |  |  |  |  |  |  |  | Dissolved copper in the water column (persists; slow to clear). |
| I1 | Behavioral alterations of fauna | Impact | Ecosystem | 0.8 |  |  |  |  |  | ecological | 1 | Changes in fish and invertebrate behaviour under turbid water (reversible). |
| I2 | Biota contamination (seafood) | Impact | Human welfare | 0.1 |  |  |  |  |  | welfare | 1 | Metal accumulation in fish and shellfish eaten by people (bioaccumulates; slow to reverse). |
| I3 | Water quality loss (CONAMA classes) | Impact | Human welfare | 0.5 |  |  |  |  |  | welfare | 0.6 | Loss of the water-quality class set by CONAMA Resolution 357 (legal compliance). |
| I4 | Loss of primary production | Impact | Ecosystem service | 0.5 |  |  |  |  |  | service | 0.4 | Loss of phytoplankton primary production when turbidity blocks light. |
| R1 | Runoff treatment system | Response | Management | 1 |  |  |  |  |  |  |  | Collection and treatment of the terminal's runoff before it reaches the bay. |
| R4 | Environmental work window | Response | Management | 1 |  |  |  |  |  |  |  | Dredging restricted to the environmentally least sensitive period. |
| R5 | Best practices adoption | Response | Management | 1 |  |  |  |  |  |  |  | General good practices (dredging methods, speed limits, waste and spill management). |

**Table S5.2. Links.**

| From | To | Sign | Class | Strength (beta) | Band | Strength from | Evidence type | Reference |
|---|---|---|---|---|---|---|---|---|
| Maintenance dredging | Sediment resuspension | + | strong | 0.8 | 0.6-1 | class | expert_assessment | Expert judgement (illustrative; typical port EIA impacts) |
| Vessel traffic and operation | Sediment resuspension | + | moderate | 0.45 | 0.3-0.6 | class | expert_assessment | Expert judgement (illustrative; typical port EIA impacts) |
| Cargo terminal (land site) | Surface runoff | + | strong | 0.8 | 0.6-1 | class | expert_assessment | Expert judgement (illustrative; typical port EIA impacts) |
| Surface runoff | Water turbidity | + | weak | 0.15 | 0-0.3 | class | expert_assessment |  |
| Surface runoff | Dissolved Zn in water | + | strong | 0.8 | 0.6-1 | class | expert_assessment |  |
| Surface runoff | Dissolved Cu in water | + | strong | 0.8 | 0.6-1 | class | expert_assessment |  |
| Sediment resuspension | Water turbidity | + | strong | 0.8 | 0.6-1 | class | expert_assessment |  |
| Sediment resuspension | Dissolved Zn in water | + | weak | 0.15 | 0-0.3 | class | expert_assessment |  |
| Sediment resuspension | Dissolved Cu in water | + | weak | 0.15 | 0-0.3 | class | expert_assessment |  |
| Water turbidity | Behavioral alterations of fauna | + | strong | 0.8 | 0.6-1 | class | expert_assessment |  |
| Water turbidity | Loss of primary production | + | strong | 0.8 | 0.6-1 | class | expert_assessment |  |
| Water turbidity | Water quality loss (CONAMA classes) | + | weak | 0.15 | 0-0.3 | class | expert_assessment |  |
| Dissolved Zn in water | Biota contamination (seafood) | + | moderate | 0.45 | 0.3-0.6 | class | expert_assessment |  |
| Dissolved Zn in water | Water quality loss (CONAMA classes) | + | moderate | 0.45 | 0.3-0.6 | class | expert_assessment |  |
| Dissolved Cu in water | Biota contamination (seafood) | + | strong | 0.8 | 0.6-1 | class | expert_assessment |  |
| Dissolved Cu in water | Water quality loss (CONAMA classes) | + | moderate | 0.45 | 0.3-0.6 | class | expert_assessment |  |
| Runoff treatment system | Surface runoff | - | strong | 0.8 | 0.6-1 | class | expert_assessment |  |
| Environmental work window | Sediment resuspension | - | strong | 0.8 | 0.6-1 | class | expert_assessment |  |
| Best practices adoption | Maintenance dredging | - | moderate | 0.45 | 0.3-0.6 | class | expert_assessment |  |
| Best practices adoption | Vessel traffic and operation | - | moderate | 0.45 | 0.3-0.6 | class | expert_assessment |  |

**Table S5.3. The four scenarios and the schedule of each factor (windows = seasons; the dredging campaign is windows 3-5).**

| Scenario | Push | Factor | Strength (%) | Mode | Start (window) | Duration (windows) |
|---|---|---|---|---|---|---|
| 1. Best practices only | pressure | Maintenance dredging | 100 | for a period | 3 | 3 |
| 1. Best practices only | pressure | Cargo terminal (land site) | 100 | for a period | 1 | 12 |
| 1. Best practices only | pressure | Vessel traffic and operation | 100 | for a period | 1 | 12 |
| 1. Best practices only | response | Best practices adoption | 100 | for a period | 1 | 12 |
| 2. + Runoff treatment | pressure | Maintenance dredging | 100 | for a period | 3 | 3 |
| 2. + Runoff treatment | pressure | Cargo terminal (land site) | 100 | for a period | 1 | 12 |
| 2. + Runoff treatment | pressure | Vessel traffic and operation | 100 | for a period | 1 | 12 |
| 2. + Runoff treatment | response | Best practices adoption | 100 | for a period | 1 | 12 |
| 2. + Runoff treatment | response | Runoff treatment system | 100 | for a period | 1 | 12 |
| 3. + Work window during dredging | pressure | Maintenance dredging | 100 | for a period | 3 | 3 |
| 3. + Work window during dredging | pressure | Cargo terminal (land site) | 100 | for a period | 1 | 12 |
| 3. + Work window during dredging | pressure | Vessel traffic and operation | 100 | for a period | 1 | 12 |
| 3. + Work window during dredging | response | Best practices adoption | 100 | for a period | 1 | 12 |
| 3. + Work window during dredging | response | Runoff treatment system | 100 | for a period | 1 | 12 |
| 3. + Work window during dredging | response | Environmental work window | 100 | for a period | 3 | 3 |
| 4. Runoff treatment starts late | pressure | Maintenance dredging | 100 | for a period | 3 | 3 |
| 4. Runoff treatment starts late | pressure | Cargo terminal (land site) | 100 | for a period | 1 | 12 |
| 4. Runoff treatment starts late | pressure | Vessel traffic and operation | 100 | for a period | 1 | 12 |
| 4. Runoff treatment starts late | response | Best practices adoption | 100 | for a period | 1 | 12 |
| 4. Runoff treatment starts late | response | Runoff treatment system | 100 | for a period | 6 | 7 |
| 4. Runoff treatment starts late | response | Environmental work window | 100 | for a period | 3 | 3 |

**Table S5.4. Data needs, scenario 2 (+ runoff treatment), static reading.**

| # | Type | Item | Affects | Why | Current source | Suggested source | Effect |
|---|---|---|---|---|---|---|---|
|  1 | Link behind a tight verdict | Cargo terminal (land site) -> Surface runoff | Biota contamination (seafood); Water quality loss (CONAMA classes) | Behind a tight verdict: beta +10% moves the net by 0.139 SD | class | regression on monitoring data (r2 with n), a published effect size, or calibration against an observed series | 0.139 |
|  2 | State without threshold | Water turbidity | Behavioral alterations of fauna; Water quality loss (CONAMA classes); Loss of primary production | No threshold: the State never switches its links; thresholds change verdicts as often as strengths | none | monitoring series, legal/quality standard, literature |  |
|  3 | Link behind a tight verdict | Runoff treatment system -> Surface runoff | Biota contamination (seafood); Water quality loss (CONAMA classes) | Behind a tight verdict: beta +10% moves the net by 0.139 SD | class | regression on monitoring data (r2 with n), a published effect size, or calibration against an observed series | 0.139 |
|  4 | State without threshold | Dissolved Zn in water | Biota contamination (seafood); Water quality loss (CONAMA classes) | No threshold: the State never switches its links; thresholds change verdicts as often as strengths | none | monitoring series, legal/quality standard, literature |  |
|  5 | Link behind a tight verdict | Maintenance dredging -> Sediment resuspension | Biota contamination (seafood); Water quality loss (CONAMA classes) | Behind a tight verdict: beta +10% moves the net by 0.019 SD | class | regression on monitoring data (r2 with n), a published effect size, or calibration against an observed series | 0.019 |
|  6 | State without threshold | Dissolved Cu in water | Biota contamination (seafood); Water quality loss (CONAMA classes) | No threshold: the State never switches its links; thresholds change verdicts as often as strengths | none | monitoring series, legal/quality standard, literature |  |
|  7 | Link behind a tight verdict | Best practices adoption -> Maintenance dredging | Water quality loss (CONAMA classes) | Behind a tight verdict: beta +10% moves the net by 0.009 SD | class | regression on monitoring data (r2 with n), a published effect size, or calibration against an observed series | 0.009 |
|  8 | Link behind a tight verdict | Dissolved Cu in water -> Biota contamination (seafood) | Biota contamination (seafood) | Behind a tight verdict: beta +10% moves the net by 0.008 SD | class | regression on monitoring data (r2 with n), a published effect size, or calibration against an observed series | 0.008 |
|  9 | Link behind a tight verdict | Water turbidity -> Water quality loss (CONAMA classes) | Water quality loss (CONAMA classes) | Behind a tight verdict: beta +10% moves the net by 0.008 SD | class | regression on monitoring data (r2 with n), a published effect size, or calibration against an observed series | 0.008 |
| 10 | Link behind a tight verdict | Sediment resuspension -> Dissolved Cu in water | Biota contamination (seafood) | Behind a tight verdict: beta +10% moves the net by 0.008 SD | class | regression on monitoring data (r2 with n), a published effect size, or calibration against an observed series | 0.008 |
| 11 | Assumed link on a path | Surface runoff -> Dissolved Cu in water | Biota contamination (seafood); Water quality loss (CONAMA classes) | Assumed strength, no reference, on a path to a worsened Impact (path product 0.512) | class | literature or monitoring data; record the reference | 0.512 |
| 12 | Assumed link on a path | Sediment resuspension -> Water turbidity | Behavioral alterations of fauna; Water quality loss (CONAMA classes); Loss of primary production | Assumed strength, no reference, on a path to a worsened Impact (path product 0.512) | class | literature or monitoring data; record the reference | 0.512 |
| 13 | Assumed link on a path | Water turbidity -> Behavioral alterations of fauna | Behavioral alterations of fauna | Assumed strength, no reference, on a path to a worsened Impact (path product 0.512) | class | literature or monitoring data; record the reference | 0.512 |
| 14 | Assumed link on a path | Water turbidity -> Loss of primary production | Loss of primary production | Assumed strength, no reference, on a path to a worsened Impact (path product 0.512) | class | literature or monitoring data; record the reference | 0.512 |
| 15 | Assumed link on a path | Surface runoff -> Dissolved Zn in water | Biota contamination (seafood); Water quality loss (CONAMA classes) | Assumed strength, no reference, on a path to a worsened Impact (path product 0.288) | class | literature or monitoring data; record the reference | 0.288 |
| 16 | Assumed link on a path | Dissolved Zn in water -> Biota contamination (seafood) | Biota contamination (seafood) | Assumed strength, no reference, on a path to a worsened Impact (path product 0.288) | class | literature or monitoring data; record the reference | 0.288 |
| 17 | Assumed link on a path | Dissolved Zn in water -> Water quality loss (CONAMA classes) | Water quality loss (CONAMA classes) | Assumed strength, no reference, on a path to a worsened Impact (path product 0.288) | class | literature or monitoring data; record the reference | 0.288 |
| 18 | Assumed link on a path | Dissolved Cu in water -> Water quality loss (CONAMA classes) | Water quality loss (CONAMA classes) | Assumed strength, no reference, on a path to a worsened Impact (path product 0.288) | class | literature or monitoring data; record the reference | 0.288 |
| 19 | Assumed link on a path | Best practices adoption -> Vessel traffic and operation | Behavioral alterations of fauna; Biota contamination (seafood); Water quality loss (CONAMA classes); Loss of primary production | Assumed strength, no reference, on a path to a worsened Impact (path product 0.130) | class | literature or monitoring data; record the reference | 0.130 |
| 20 | Assumed link on a path | Surface runoff -> Water turbidity | Behavioral alterations of fauna; Water quality loss (CONAMA classes); Loss of primary production | Assumed strength, no reference, on a path to a worsened Impact (path product 0.096) | class | literature or monitoring data; record the reference | 0.096 |
| 21 | Assumed link on a path | Sediment resuspension -> Dissolved Zn in water | Biota contamination (seafood); Water quality loss (CONAMA classes) | Assumed strength, no reference, on a path to a worsened Impact (path product 0.054) | class | literature or monitoring data; record the reference | 0.054 |
| 22 | Response strength actually applied | Runoff treatment system | Behavioral alterations of fauna; Biota contamination (seafood); Water quality loss (CONAMA classes); Loss of primary production | Assumed fully applied: monitor implementation and compliance | entered | implementation and compliance records, enforcement reports |  |
| 23 | Response strength actually applied | Best practices adoption | Behavioral alterations of fauna; Biota contamination (seafood); Water quality loss (CONAMA classes); Loss of primary production | Assumed fully applied: monitor implementation and compliance | entered | implementation and compliance records, enforcement reports |  |

