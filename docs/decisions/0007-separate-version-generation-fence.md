# ADR-0007: Version, generation and fence token are separate identifiers

**Status:** Adopted.

**Context.** One counter ("epoch") was serving three jobs: what the parties accepted, which executor generation acts, and what a destination may still accept.

**Decision.** `CommitmentVersion`, `AssignmentGeneration` and `ResourceFenceToken` are independent.

**Consequences.** Replacing an agent does not void an acceptance; amending a rulebook does not carry an old request past a destination.
