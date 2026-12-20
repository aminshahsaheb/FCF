# Bounded formal core (TLA+)

`FCF_Core.tla` models one commitment per obligation with independent regions, a destination with optional fencing, and a conserved recovery group. It is checked with TLC on **tiny constants**.

> A passing run means no violation in the explored bounded state space. It is not a proof and says nothing about a real system. Evidence authenticity is abstracted: the world has a ground truth and a fallible sensor.

## Run

```bash
cd spec/tla
curl -fsSL -o tla2tools.jar https://github.com/tlaplus/tlaplus/releases/download/v1.8.0/tla2tools.jar   # Java 21+
python3 run_checks.py            # fast cases
python3 run_checks.py --all      # adds the heavy exhaustive case (about 2.7M distinct states)
```

Configurations are generated into `cases/` by the runner. Tool: TLC build 2026.12.16 (`tla2tools.jar` sha256 `b6cd3c359d6b9f5ee8af6699fb8e0e87606cbbff644954fbe79fd8f4b68da6f7`; the release tag is rolling, so record the hash with any result).

## Why injected bugs

A passing invariant proves little unless it can fail. Every guard has a switch in `Bugs`; switching it on must make TLC report the **intended** invariant. The runner checks this for nine bugs:

| Bug switch | What it removes | Invariant that must fail |
|---|---|---|
| `NoVersionBinding` | Acceptances bound to the commitment version | `NoActiveUnaccepted` |
| `NoFence` | Destination rejects stale generations | `NoStaleEffect` |
| `TrustClaim` | Verification needs evidence, not a claim | `NoFalseVerified` |
| `BreachOnUncertain` | Uncertain observation cannot prove breach | `NoUnsupportedBreach` |
| `ReceiptIsSettlement` | Receipt is not settlement | `NoInvalidSettlement` |
| `CloseWithPending` | Close needs every claim resolved | `NoInvalidClose` |
| `CloseWithoutResidual` | Defaulted remedy needs a residual obligation | `NoInvalidClose` |
| `NoGroupCap` | Joint recoveries share one cap | `NoDoubleRecovery` |
| `ReleaseWithoutFence` | Release of `UNKNOWN` needs fencing or proof | `DestinationSafe` |

`CloseWithPending` reproduces a real omission found in an earlier draft of the spec (closing a commitment with claims still pending).

## Not modelled

Novation; several claims inside a shared commitment (the derived performance operator exists but the heavy runs use one claim); liveness; the acceptance time limit has no negative test; locked-capacity cost when a destination does not support fencing (that case passes safety but its cost is unmeasured); evidence authenticity.

Results: [results.md](results.md).
