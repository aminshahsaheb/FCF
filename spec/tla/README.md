# Bounded formal core (TLA+)

`FCF_Core.tla` models one commitment per obligation with independent regions, a destination that checks fence tokens, one conserved recovery claim shared by the obligations, and an amount-bearing residual claim after default. It is checked with TLC on **tiny constants**.

> A passing run means no violation in the explored bounded state space. It is not a proof and says nothing about a real system. Evidence authenticity is abstracted: the world has a ground truth and a fallible sensor.

## Run

```bash
cd spec/tla
curl -fsSL -o tla2tools.jar https://github.com/tlaplus/tlaplus/releases/download/v1.8.0/tla2tools.jar   # Java 21+
sha256sum -c TLA2TOOLS.sha256     # the release tag is rolling: a mismatch means upstream changed, update the hash deliberately
python3 run_checks.py             # all 17 cases, about three minutes
```

Configurations are generated into `cases/` by the runner. Results: [results.md](results.md).

## Why injected bugs

A passing invariant proves little unless it can fail. Every guard has a switch in `Bugs`; switching it on must make TLC report the **intended** invariant. The runner checks this for twelve bugs:

| Bug switch | What it removes | Invariant that must fail |
|---|---|---|
| `NoVersionBinding` | Acceptances bound to the commitment version | `NoActiveUnaccepted` |
| `AcceptAfterExpiry` | Acceptance time limit | `NoLateAcceptance` |
| `NoFence` | Destination rejects stale generations | `NoStaleEffect` |
| `CloseKeepsAssignment` | Closing revokes the executor and bumps the generation | `NoAssignmentAfterClose` |
| `TrustClaim` | Verification needs evidence, not a claim | `NoFalseVerified` |
| `BreachOnUncertain` | Uncertain observation cannot prove breach | `NoUnsupportedBreach` |
| `OverturnWithoutChallenge` | A ruling overturns a verification only after a challenge | `VerifiedHistoryKept` |
| `ReceiptIsSettlement` | Settled means the shared claim is fully recovered | `NoInvalidSettlement` |
| `CloseWithPending` | Close needs every claim resolved | `NoInvalidClose` |
| `CloseWithoutResidual` | A defaulted remedy needs a residual claim with an amount | `NoInvalidClose` |
| `NoGroupCap` | Joint recoveries share one cap | `NoDoubleRecovery` |
| `ReleaseWithoutFence` | Release of `UNKNOWN` needs fencing or proof | `DestinationSafe` |

`CloseWithPending` reproduces a real omission found in an earlier draft of the spec. `CloseKeepsAssignment`, `OverturnWithoutChallenge` and `AcceptAfterExpiry` were added after an independent review found that the model did not catch those cases ([review round 4](../../docs/reviews/round-4.md)).

## Changes after review (v0.4.1)

The destination now checks fence tokens only, not our lifecycle; closing revokes the executor and bumps the generation. Settlement is the only recovery path and `SETTLED` requires the shared claim to be fully recovered. The residual after default carries an amount. Verification history is protected by an explicit challenge step. `Claims` must be non-empty and `TypeOK` covers every variable.

## Not modelled

Novation; several recovery groups and resource-scoped fences (one conserved claim and one resource are modelled); liveness and fairness; a versioned verification history (G7 uses two flags); a residual claim as a separate obligation with its own lifecycle (an amount is modelled); the locked-capacity cost when a destination cannot fence (that case passes safety but its cost is unmeasured); evidence authenticity.
