# Roadmap and decision gates

> A plan, not a commitment. Time boxes are caps to be adjusted to the maintainer's available hours.

## Rule

Every near-term piece must be testable within weeks **and** be a real atom of the larger idea. No new abstraction is added before a gate unless it explains an observed failure.

## Phases

| Phase | Work | Gate to continue |
|---|---|---|
| 0, about 1 week | Prior-art atlas; read the closest sources in full; run AgentAck and Agent Security Harness as baselines | Residual gap stated precisely, or the direction is narrowed |
| 1, to week 6 | E1 temporal control testing; E3 discovery interviews (from week 1); E2 pilot after pre-registration | At least one reproducible failure on a real system **and** a buyer signal (three teams willing to pilot, one willing to pay or commit) |
| 2 | Pilots; turn probes into a CI-run suite; publish reproducible results | One repeat customer |
| 3 | Reference gate and minimal ledger, grown out of pilot failures; extend the TLA+ model | Invariants hold in the model and in execution |
| 4 | Two-organization pilot with commitments across a boundary | Comparison against baselines |

If gate 1 does not open by week six, the direction is changed or stopped. "A little longer" is not the default.

## Not until gate 1 opens

- A large simulator or lab.
- A new effect gate (compare with SOUNDGATE first: baselines A, B, C in [E1](../experiments/e1/README.md)).
- New abstract concepts in the architecture.

## Open commercial questions

Which of these has a buyer is unknown and is what E3 tests: independent test evidence for agent builders; readiness testing before a certification such as AIUC-1; a supplier role to certifiers; insurers. Tests and probes are expected to be open; value, if any, is in independent, reproducible reports and re-verification as models and frameworks change. See [decision log](decisions/README.md).
