# Model-checking results

TLC 2.19 (release v1.7.4), Java 21, one machine (timings indicative). Constants are tiny; see [README.md](README.md) for what a pass does and does not mean. Generated from the `results.json` written by `run_checks.py`.

| Case | Expected | Observed | As expected | Distinct states | Seconds |
|---|---|---|---|---|---|
| `pass_assign_evidence` | no violation | no violation | yes | 31,150 | 4.8 |
| `pass_multiclaim` | no violation | no violation | yes | 1,002,056 | 71.5 |
| `pass_remedy_group` | no violation | no violation | yes | 876,554 | 55.9 |
| `pass_reserve_fencing` | no violation | no violation | yes | 17,652 | 3.7 |
| `pass_reserve_no_fence_support` | no violation | no violation | yes | 4,992 | 2.3 |
| `bug_NoVersionBinding` | `NoActiveUnaccepted` violated | `NoActiveUnaccepted` violated | yes | 48 | 1.4 |
| `bug_AcceptAfterExpiry` | `NoLateAcceptance` violated | `NoLateAcceptance` violated | yes | 9 | 1.4 |
| `bug_NoFence` | `NoStaleEffect` violated | `NoStaleEffect` violated | yes | 160 | 1.5 |
| `bug_CloseKeepsAssignment` | `NoAssignmentAfterClose` violated | `NoAssignmentAfterClose` violated | yes | 524 | 1.6 |
| `bug_TrustClaim` | `NoFalseVerified` violated | `NoFalseVerified` violated | yes | 169 | 1.4 |
| `bug_BreachOnUncertain` | `NoUnsupportedBreach` violated | `NoUnsupportedBreach` violated | yes | 60 | 1.4 |
| `bug_OverturnWithoutChallenge` | `VerifiedHistoryKept` violated | `VerifiedHistoryKept` violated | yes | 305 | 1.5 |
| `bug_ReceiptIsSettlement` | `NoInvalidSettlement` violated | `NoInvalidSettlement` violated | yes | 375 | 1.5 |
| `bug_CloseWithPending` | `NoInvalidClose` violated | `NoInvalidClose` violated | yes | 51 | 1.4 |
| `bug_CloseWithoutResidual` | `NoInvalidClose` violated | `NoInvalidClose` violated | yes | 379 | 1.5 |
| `bug_NoGroupCap` | `NoDoubleRecovery` violated | `NoDoubleRecovery` violated | yes | 317,495 | 17.9 |
| `bug_ReleaseWithoutFence` | `DestinationSafe` violated | `DestinationSafe` violated | yes | 9,925 | 3.0 |

All 17 cases behaved as expected: 5 cases with no violation (reservation with and without destination fencing support, the two-obligation case with a shared recovery claim, a two-claim commitment, and the evidence and assignment case) and 12 injected bugs, each caught by the intended invariant.
