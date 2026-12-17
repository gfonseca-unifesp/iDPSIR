# Interaction check (Revisão 3, co-author review, decision D3)

The app propagates effects additively: where several pressures reach the same factor,
their effects add up (cumulative effects as a sum). Would synergy or antagonism between
them change the sufficiency verdicts? This screening answers that before deciding whether
the app needs an interaction button.

`interaction_check.R` multiplies the **joint** effect at every factor that receives two or
more active effects by (1 + m), m = −0.5, −0.25, +0.25, +0.5 (m > 0 synergy, m < 0
antagonism). A factor with a single active input is untouched, so m = 0 reproduces the app
exactly (checked in the script). Two forms:

- **pressures** (the cumulative-impacts question): the pressures' effects combine
  non-additively where they meet; the response still acts additively;
- **joint**: every joint effect is scaled, pressure and response alike. Scaling a sum keeps
  its sign, so where pressure and response meet it cannot turn a positive net negative.

State triggers keep the gates of the additive reading. Run from the repository root:
`Rscript analysis/interaction_check/interaction_check.R 1000` (a few minutes).

## Results (`out/`)

Share of verdicts (neutralized / not neutralized) that change; Impacts not affected in the
additive reading are left out.

| Form | m | Port | Kenya | 1,000 simulated networks | of which tight verdicts | others |
|---|---|---|---|---|---|---|
| pressures | −0.50 | 38% | 50% | 17.1% | 40% | 14% |
| pressures | −0.25 | 13% | 33% | 8.8% | 40% | 5% |
| pressures | +0.25 | 50% | 33% | 7.8% | 35% | 5% |
| pressures | +0.50 | 50% | 33% | 14.3% | 35% | 12% |
| joint | ±0.25 to ±0.50 | 0% | 0% | 3–7% | 20–29% | 1–5% |

- Synergy only removes neutralizations; antagonism only adds them.
- At ±50% the change is of the same order as the parameterization effects of E5 (link
  strengths 15.9%, thresholds 18.9%).
- The changes concentrate in **tight** verdicts (net within 20% of the worsening).
- In the port, +25% synergy is enough to undo the neutralization of all four Impacts in
  scenarios 3 and 4 (net −0.02 to −0.07 SD against a worsening of about 0.9–1.0 SD).
- Pressures converge somewhere in 95.5% of the simulated networks.
- Sri Lanka is left out: its static scenario does not worsen any Impact (the worsening
  there comes from growth, in the temporal reading).

Files:
- `cases.csv`: one row per case × scenario × Impact × form × m;
- `cases_flips.csv` and `sim_flips.csv`: the tables above;
- `sim.csv.gz`: the simulated networks, one row per network × Impact × form × m;
- `summary.md`: everything, as printed by the script.
