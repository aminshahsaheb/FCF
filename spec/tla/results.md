# Model-checking results

TLC build 2026.12.16, Java 21, one machine (timings indicative). Constants are tiny; see [README.md](README.md) for what a pass does and does not mean. Generated from `results.json` produced by `run_checks.py --all`.

| Case | Expected | Observed | As expected | Distinct states | Seconds |
|---|---|---|---|---|---|
| `pass_assign_evidence` | no violation | no violation | yes | 27,694 | 5.1 |
| `pass_remedy_group` | no violation | no violation | yes | 2,710,082 | 167.5 |
| `pass_reserve_fencing` | no violation | no violation | yes | 17,652 | 4.3 |
| `pass_reserve_no_fence_support` | no violation | no violation | yes | 4,992 | 2.5 |
| `bug_NoVersionBinding` | `NoActiveUnaccepted` violated | `NoActiveUnaccepted` violated | yes | 48 | 1.5 |
| `bug_NoFence` | `NoStaleEffect` violated | `NoStaleEffect` violated | yes | 160 | 1.7 |
| `bug_TrustClaim` | `NoFalseVerified` violated | `NoFalseVerified` violated | yes | 169 | 1.7 |
| `bug_BreachOnUncertain` | `NoUnsupportedBreach` violated | `NoUnsupportedBreach` violated | yes | 60 | 1.6 |
| `bug_ReceiptIsSettlement` | `NoInvalidSettlement` violated | `NoInvalidSettlement` violated | yes | 380 | 1.7 |
| `bug_CloseWithPending` | `NoInvalidClose` violated | `NoInvalidClose` violated | yes | 51 | 1.6 |
| `bug_CloseWithoutResidual` | `NoInvalidClose` violated | `NoInvalidClose` violated | yes | 384 | 1.7 |
| `bug_NoGroupCap` | `NoDoubleRecovery` violated | `NoDoubleRecovery` violated | yes | 209,461 | 12.2 |
| `bug_ReleaseWithoutFence` | `DestinationSafe` violated | `DestinationSafe` violated | yes | 9,925 | 3.4 |

All 13 cases behaved as expected: 4 cases with no violation (including reservation with and without destination fencing support, and the heavy two-obligation case with a recovery group) and 9 injected bugs, each caught by the intended invariant.
