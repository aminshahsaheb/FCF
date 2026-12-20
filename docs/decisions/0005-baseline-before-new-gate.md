# ADR-0005: Compare with existing gates before building a new one

**Status:** Adopted.

**Context.** An external effect-admission gate (SOUNDGATE) and approval-integrity checkers (AgentAck, Agent Security Harness) already exist.

**Decision.** Run three configurations: A framework alone, B with SOUNDGATE, C with SOUNDGATE and a minimal commitment and reservation model. Build nothing new for a failure class that B already catches.

**Consequences.** The project may shrink. That is an acceptable outcome of E1.
