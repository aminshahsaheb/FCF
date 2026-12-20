# ADR-0002: One debtor per obligation; multiplicity through linked obligations

**Status:** Open (disputed).

**Context.** An earlier rule said every commitment has exactly one accountable principal. Real arrangements involve subcontracts, guarantees, joint liability, transfers and third-party beneficiaries. A rival proposal puts five roles (obligation holder, performance principal, liability principal, guarantor, remedy beneficiary) in one record.

**Decision (working).** A canonical obligation has one debtor and is never ownerless. A relationship layer links obligations (subcontract, guarantee as a conditional obligation, novation, recourse). Joint liability uses a **conserved-quantity group** so total recovery cannot exceed the claim, atomically, with partial payments, interest and fees. The five roles are derived views, not fixed fields. Whether a creditor must consent to novation is a parameter of governing law and contract.

**Consequences.** Clear "who is in breach" per obligation; more records. Paper tests on five contract types favour this model in three cases and tie in two (see [spec/invariants.md](../../spec/invariants.md)). Not settled until the formal model and real cases agree.
