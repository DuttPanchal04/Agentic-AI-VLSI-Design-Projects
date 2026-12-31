# Autonomous Iteration-2 RTL Candidates

This folder holds eight candidate RTL revisions generated during a report-driven optimization loop. Each was evaluated under the same 4 ns clock constraint and with the same functional contract.

| Candidate | Slack | Arrival | Area | Result |
|---|---:|---:|---:|---|
| 1 | −0.47 ns | 4.30 ns | 3854.95 µm² | Best initial precompute/barrel-shift variant |
| 2 | −1.04 ns | 4.87 ns | 3787.38 µm² | Smaller area, weak timing |
| 3 | −0.40 ns | 4.17 ns | 3758.60 µm² | Good timing/area balance, still violated |
| 4 | −0.83 ns | 4.61 ns | 3633.48 µm² | Lowest listed area, slower |
| 5 | −0.82 ns | 4.65 ns | 4086.42 µm² | Carry-select approach did not pay off here |
| 6 | **−0.22 ns** | **4.00 ns** | 3894.99 µm² | Best slack; not closed |
| 7 | −1.36 ns | 5.19 ns | 3827.42 µm² | Returned to baseline-like mapped structure |
| 8 | **−0.22 ns** | **4.00 ns** | 3894.99 µm² | Same mapped netlist/result as candidate 6 |

All eight passed the recorded lint and functional simulation checks. None met timing. Refer to [autonomous optimization results](../../comparison/autonomous_optimization_results.md) and per-candidate logs before interpreting these summaries.