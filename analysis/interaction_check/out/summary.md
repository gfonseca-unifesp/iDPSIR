# Interaction check (D3)

Multipliers m on joint effects: -0.5, -0.25, 0.25, 0.5. Verdicts in three levels (neutralized / not neutralized / not affected); Impacts not affected in the additive reading are left out.

## Paper cases (saved scenarios, static reading)

mode | case | m | n | changed_pct | lost_pct | gained_pct
--- | --- | --- | --- | --- | --- | ---
joint | kenya | -0.50 | 12 |  0.0 |  0.0 |  0.0
pressures | kenya | -0.50 | 12 | 50.0 |  0.0 | 50.0
joint | port | -0.50 | 16 |  0.0 |  0.0 |  0.0
pressures | port | -0.50 | 16 | 37.5 |  0.0 | 37.5
joint | kenya | -0.25 | 12 |  0.0 |  0.0 |  0.0
pressures | kenya | -0.25 | 12 | 33.3 |  0.0 | 33.3
joint | port | -0.25 | 16 |  0.0 |  0.0 |  0.0
pressures | port | -0.25 | 16 | 12.5 |  0.0 | 12.5
joint | kenya |  0.25 | 12 |  0.0 |  0.0 |  0.0
pressures | kenya |  0.25 | 12 | 33.3 | 33.3 |  0.0
joint | port |  0.25 | 16 |  0.0 |  0.0 |  0.0
pressures | port |  0.25 | 16 | 50.0 | 50.0 |  0.0
joint | kenya |  0.50 | 12 |  0.0 |  0.0 |  0.0
pressures | kenya |  0.50 | 12 | 33.3 | 33.3 |  0.0
joint | port |  0.50 | 16 |  0.0 |  0.0 |  0.0
pressures | port |  0.50 | 16 | 50.0 | 50.0 |  0.0

Verdicts that change:

mode | case | scenario | impact | m | status0 | status | worsening0 | net0 | net
--- | --- | --- | --- | --- | --- | --- | --- | --- | ---
pressures | port | 1. Best practices only | I1 | -0.50 | partial | neutralized | 0.896 |  0.5360 | -0.112
pressures | port | 1. Best practices only | I4 | -0.50 | partial | neutralized | 0.896 |  0.5360 | -0.112
pressures | port | 2. + Runoff treatment | I1 | -0.50 | partial | neutralized | 0.896 |  0.4400 | -0.208
pressures | port | 2. + Runoff treatment | I2 | -0.50 | partial | neutralized | 1.034 |  0.1289 | -0.676
pressures | port | 2. + Runoff treatment | I3 | -0.50 | partial | neutralized | 0.913 |  0.1753 | -0.549
pressures | port | 2. + Runoff treatment | I4 | -0.50 | partial | neutralized | 0.896 |  0.4400 | -0.208
pressures | port | 2. + Runoff treatment | I2 | -0.25 | partial | neutralized | 1.034 |  0.1289 | -0.357
pressures | port | 2. + Runoff treatment | I3 | -0.25 | partial | neutralized | 0.913 |  0.1753 | -0.269
pressures | port | 3. + Work window during dredging | I1 |  0.25 | neutralized | partial | 0.896 | -0.0720 |  0.402
pressures | port | 3. + Work window during dredging | I2 |  0.25 | neutralized | partial | 1.034 | -0.0211 |  0.652
pressures | port | 3. + Work window during dredging | I3 |  0.25 | neutralized | partial | 0.913 | -0.0287 |  0.609
pressures | port | 3. + Work window during dredging | I4 |  0.25 | neutralized | partial | 0.896 | -0.0720 |  0.402
pressures | port | 3. + Work window during dredging | I1 |  0.50 | neutralized | partial | 0.896 | -0.0720 |  0.976
pressures | port | 3. + Work window during dredging | I2 |  0.50 | neutralized | partial | 1.034 | -0.0211 |  1.536
pressures | port | 3. + Work window during dredging | I3 |  0.50 | neutralized | partial | 0.913 | -0.0287 |  1.471
pressures | port | 3. + Work window during dredging | I4 |  0.50 | neutralized | partial | 0.896 | -0.0720 |  0.976
pressures | port | 4. Runoff treatment starts late | I1 |  0.25 | neutralized | partial | 0.896 | -0.0720 |  0.402
pressures | port | 4. Runoff treatment starts late | I2 |  0.25 | neutralized | partial | 1.034 | -0.0211 |  0.652
pressures | port | 4. Runoff treatment starts late | I3 |  0.25 | neutralized | partial | 0.913 | -0.0287 |  0.609
pressures | port | 4. Runoff treatment starts late | I4 |  0.25 | neutralized | partial | 0.896 | -0.0720 |  0.402
pressures | port | 4. Runoff treatment starts late | I1 |  0.50 | neutralized | partial | 0.896 | -0.0720 |  0.976
pressures | port | 4. Runoff treatment starts late | I2 |  0.50 | neutralized | partial | 1.034 | -0.0211 |  1.536
pressures | port | 4. Runoff treatment starts late | I3 |  0.50 | neutralized | partial | 0.913 | -0.0287 |  1.471
pressures | port | 4. Runoff treatment starts late | I4 |  0.50 | neutralized | partial | 0.896 | -0.0720 |  0.976
pressures | kenya | 1. Existing measures, as written | I1 | -0.50 | partial | neutralized | 1.850 |  0.2840 | -1.301
pressures | kenya | 1. Existing measures, as written | I2 | -0.50 | partial | neutralized | 1.524 |  0.2441 | -1.029
pressures | kenya | 1. Existing measures, as written | I1 | -0.25 | partial | neutralized | 1.850 |  0.2840 | -0.748
pressures | kenya | 1. Existing measures, as written | I2 | -0.25 | partial | neutralized | 1.524 |  0.2441 | -0.569
pressures | kenya | 2. Existing measures, as enforced (30%) | I1 | -0.50 | partial | neutralized | 1.850 |  1.3802 | -0.205
pressures | kenya | 2. Existing measures, as enforced (30%) | I2 | -0.50 | partial | neutralized | 1.524 |  1.1403 | -0.133
pressures | kenya | 3. + Recommended measures | I1 | -0.50 | partial | neutralized | 1.850 |  0.3098 | -1.275
pressures | kenya | 3. + Recommended measures | I2 | -0.50 | partial | neutralized | 1.524 |  0.4122 | -0.861
pressures | kenya | 3. + Recommended measures | I1 | -0.25 | partial | neutralized | 1.850 |  0.3098 | -0.722
pressures | kenya | 3. + Recommended measures | I2 | -0.25 | partial | neutralized | 1.524 |  0.4122 | -0.401
pressures | kenya | 3. + Recommended measures | I3 |  0.25 | neutralized | partial | 0.696 | -0.2106 |  0.181
pressures | kenya | 3. + Recommended measures | I3 |  0.50 | neutralized | partial | 0.696 | -0.2106 |  0.660
pressures | kenya | 4. All measures, fully complied | I1 |  0.25 | neutralized | partial | 1.850 | -0.7864 |  0.871
pressures | kenya | 4. All measures, fully complied | I2 |  0.25 | neutralized | partial | 1.524 | -0.4840 |  0.779
pressures | kenya | 4. All measures, fully complied | I3 |  0.25 | neutralized | partial | 0.696 | -0.2500 |  0.142
pressures | kenya | 4. All measures, fully complied | I1 |  0.50 | neutralized | partial | 1.850 | -0.7864 |  3.304
pressures | kenya | 4. All measures, fully complied | I2 |  0.50 | neutralized | partial | 1.524 | -0.4840 |  2.590
pressures | kenya | 4. All measures, fully complied | I3 |  0.50 | neutralized | partial | 0.696 | -0.2500 |  0.620

## Simulated networks (1000, one strength draw each, thresholds on)

mode | m | n | changed_pct | lost_pct | gained_pct | changed_near_pct | changed_far_pct | diverged_pct | networks_with_convergence_pct
--- | --- | --- | --- | --- | --- | --- | --- | --- | ---
joint | -0.50 | 3320 |  7.02 |  0.9639 |  5.7530 | 29.2 |  4.50 | 0.00 | 95.5
pressures | -0.50 | 3320 | 17.08 |  0.0904 | 16.9277 | 40.1 | 14.46 | 0.00 | 95.5
joint | -0.25 | 3320 |  3.25 |  0.4518 |  2.5904 | 22.1 |  1.11 | 0.00 | 95.5
pressures | -0.25 | 3320 |  8.83 |  0.0301 |  8.7349 | 39.5 |  5.33 | 0.00 | 95.5
joint |  0.25 | 3254 |  2.98 |  2.4585 |  0.4917 | 19.6 |  1.10 | 2.04 | 95.5
pressures |  0.25 | 3254 |  7.81 |  7.7136 |  0.0000 | 34.6 |  4.76 | 2.04 | 95.5
joint |  0.50 | 3123 |  5.83 |  5.0592 |  0.7365 | 24.1 |  3.72 | 5.85 | 95.5
pressures |  0.50 | 3130 | 14.25 | 14.1214 |  0.0319 | 34.8 | 11.87 | 5.60 | 95.5

changed_near_pct: Impacts whose additive net is within 20% of the worsening (tight verdicts).
