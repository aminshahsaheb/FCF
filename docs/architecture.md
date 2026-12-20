# Architecture

> Status: proposed baseline. Components marked `[Hypothesis]` are not established. This is a working model for experiments, not an approved design.

## Four separations

| Concern | Question it answers | Held by |
|---|---|---|
| **Coordination** | Who proposes what to whom? | Coordinators. They propose and schedule; they hold no authority |
| **Authority** | Who may bind whom, to what limit? | Principals and their mandates, under a human-held rulebook |
| **Execution** | Does the effect actually happen? | An owner-local gate at the resource, plus the destination |
| **Adjudication** | Who decides a dispute? | A party independent of both sides |

Rule: no party may issue its own authority, prove its own success and adjudicate its own dispute (separation of duties).

## Entities

| Entity | Working definition |
|---|---|
| Principal | A party that can bear consequences (a person or legal entity). Not freely copyable |
| Agent instance | A replaceable executor acting under one principal through a mandate |
| Mandate | Scope and limits of delegated authority, with validity, delegation depth and revocation |
| Obligation | One named debtor owes something to one named creditor, with conditions and an evidence plan |
| Resource | A limited thing with an owner and an allocation rule |
| Evidence anchor | A source of evidence outside the claimant's control |
| Attestation | A verifier's finding, with provenance and coverage |
| Gate | The point where rules are enforced, at the owner of the resource |
| Rulebook | Versioned rules: operational, amendment and foundational |
| Dispute | An objection with a deadline and a binding outcome |

## Records

An **event ledger** keeps records and order of known events. It does not assert what happened in the world. Three things are kept apart: the **event record** (what was received or recorded), the **receipt** (what the destination acknowledged) and **settlement evidence** (the final, reliable outcome). The **commitment graph** is a derived view of dependencies and conflicts, not a source of truth.

## Failure paths the design must handle

- Cancel, timeout or restart followed by a late effect (fencing, generations).
- Duplicate effects from retries, and from identical agents reacting to one trigger.
- Lost acknowledgements: the outcome is `UNKNOWN`, capacity stays reserved until release is provably safe.
- Replacement of an agent, a model or an organization while commitments are open.
- Evidence that is stale, conflicting or produced by the claimant's own root of control.

See the [lifecycle](../spec/lifecycle.md), the [invariants](../spec/invariants.md) and the [threat model](../spec/threat-model.md).
