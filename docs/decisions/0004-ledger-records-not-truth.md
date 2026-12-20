# ADR-0004: The ledger records; it does not assert the truth of the world

**Status:** Adopted.

**Context.** A destination can answer 200 OK and the bank can later reject the payment; a signed record can still be a false claim by a faulty system.

**Decision.** Keep event record, receipt and settlement evidence apart. The ledger gives order and history of known events; "done" and "settled" require evidence that the evidence plan accepts.

**Consequences.** Slightly more bookkeeping; no silent promotion of receipts to settlements (`INV-18`).
