# ADR-0003: Observation and performance are per claim

**Status:** Adopted.

**Context.** A single state for a whole commitment cannot express "two of three conditions are done and the third is unknown", and it let a ruling look like fresh evidence.

**Decision.** Observation and performance are tracked for each claim of the evidence plan; commitment-level performance is derived. Adjudication changes rights (performance basis, remedy), never observations. The initial observation is `NOT_OBSERVED`.

**Consequences.** Larger state space, checked in the formal model. `STALE`, `CONFLICTING` and `UNKNOWN` can never prove breach.
