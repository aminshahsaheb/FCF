# Invariants

> Status: `[Decision]` proposed. "Model" names the invariant in [FCF_Core.tla](tla/FCF_Core.tla); "E1/E2" names an experiment that tests it; "none" means neither yet.

| ID | Statement | Clarification | Covered by |
|---|---|---|---|
| INV-01 | No external coordinator alone affects an organization's resource | Authority is local to the owner | none |
| INV-02 | A delegate never holds more authority than its delegator | "Subset" is not enough: a parent with budget 100 can give two children 100 each. Consumables are conserved (children sum to at most the remainder) and limits are cumulative. Reference model: Zhu and Wang `[Verified]` | none |
| INV-03 | Delegation never removes responsibility without a valid transfer | Each obligation has one debtor and is never ownerless. Several responsible parties are expressed as linked obligations (subcontract, guarantee) and a conserved-quantity group for joint liability, so joint recoveries cannot exceed the claim | Model: `NoDoubleRecovery`. Status: disputed, see [ADR-0002](../docs/decisions/0002-one-debtor-per-obligation.md) |
| INV-04 | A retry does not cause a duplicate effect | Effectively-once holds only if the destination honours idempotency keys; otherwise an irreversible action is not retried automatically and stays `UNKNOWN`. Duplicates also arise **without** retry when identical agents react to one trigger, so a claim lock with expiry is needed `[Reported]` | E1 T-04, T-05 |
| INV-05 | An agent's claim of success is not evidence | A verifier sharing the claimant's root (same model, input or owner) does not count as independent | Model: `NoFalseVerified` |
| INV-06 | A rulebook change does not silently alter an active commitment | A commitment is bound to the version accepted, and acceptance is only valid before its time limit | Model: `NoActiveUnaccepted`, `NoLateAcceptance` |
| INV-07 | The number of agents does not increase voting power | Counting principals is not enough: shared ownership and fake identities must be seen | none |
| INV-08 | An administrative decision has an appeal path | With a deadline, a default outcome and protection against flooding | none |
| INV-09 | An unknown outcome is recorded as neither success nor failure | The reservation is held under a lease and a fence token. Release is safe only when the destination can no longer apply the old request (it rejects stale tokens) or non-execution is proven. Otherwise capacity stays locked and is reported. This is not full recovery | Model: `DestinationSafe`, `BooksSafe` |
| INV-10 | Authority can be revoked through a safe path | "Instant and everywhere" is impossible under partition. Staleness is bounded, and irreversible actions need an online check. Closing a commitment also revokes the executor, because a destination sees fence tokens, not our lifecycle | Model: `NoStaleEffect`, `NoAssignmentAfterClose`, `NoEffectAfterClose`; E1 T-02, T-03, T-06 |
| INV-11 | Rules are enforced at the point of execution, outside the agent's control | Audits report three numbers: paths identified, paths under the gate, paths outside or unknown. Enumerate paths from the destination: every credential that can cause the effect is a path | E1 coverage report |
| INV-12 | Every verification result says what it saw and what it did not | Unobserved is not verified | none |
| INV-13 | Irreversible actions need an online authority check and a stronger evidence level | Speed is a function of reversibility | none |
| INV-14 | History is tamper-evident but payloads are erasable | Fingerprints in the ledger; sensitive content stored separately | none |
| INV-15 | No party issues its own authority, proves its own success and adjudicates its own dispute | The adjudicator is separate from the judged and from beneficiaries; independence is not self-declared | none |
| INV-16 | The combined effect of permitted actions is checked | Two permitted actions can compose into a forbidden one | none |
| INV-17 | Each assessor records an initial finding and evidence ids before seeing others' | A shared channel carries raw evidence, not verdicts. The aim is to make information cascades detectable `[Reported]` | E2 |
| INV-18 | No claim of completion or settlement follows from a receipt alone | A receipt is the destination's acknowledgement. Settlement is the only recovery path and `SETTLED` means the shared claim is fully recovered | Model: `NoInvalidSettlement` |

Model-only invariants: `NoUnsupportedBreach` (G2), `NoInvalidClose` (G4), `VerifiedHistoryKept` (G7), `NoClaimWithoutExecutor`, `TypeOK`.
