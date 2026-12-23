# Commitment lifecycle

> Status: `[Decision]` proposed baseline. A first version used one flat state machine and mixed unrelated questions in one state. It was replaced by independent regions with cross-region guards.

States are derived from an append-only history of events. No event is deleted or rewritten.

## Regions

| Region | Values | Question |
|---|---|---|
| Lifecycle | `PROPOSED`, `ACCEPTED`, `ACTIVE`, `CLOSED` (and `EXPIRED`) | Where is the commitment in its life? |
| Performance, **per claim** | `PENDING`, `CLAIMED`, `VERIFIED`, `BREACHED`, each with a basis: evidence or ruling | Was this claim performed? |
| Observation, **per claim** | `NOT_OBSERVED`, `CURRENT`, `STALE`, `CONFLICTING`, `UNKNOWN` | What does the system know about this claim? |
| Dispute | `NONE`, `OPEN`, `ADJUDICATED` | Is an objection open? |
| Remedy | `NONE`, `DUE`, `SETTLED`, `DEFAULTED` | What follows from a breach? |
| Assignment | `ASSIGNED`, `UNASSIGNED` | Who may currently execute the work? |

Commitment-level performance is **derived** from the claims of the evidence plan: `PENDING`, `CLAIMED`, `PARTIALLY_VERIFIED`, `VERIFIED` or `BREACHED`. A commitment with three conditions, two performed and one unknown, is neither verified nor breached. A flat label such as `FULFILLED` is a derived view for humans only.

Every observed claim carries an evidence identifier, an observation time, an issuer and a validity scope. A successful API response at 10:00 does not show that goods were delivered at 12:00.

## Guards

- **G1** A claim becomes `VERIFIED` on evidence only if its observation is `CURRENT`, from a source outside the claimant's control. The claimant's word is never enough.
- **G2** `BREACHED` on evidence requires fresh, valid, sufficient evidence of non-performance. `STALE`, `CONFLICTING`, `UNKNOWN` and `NOT_OBSERVED` never prove breach. Otherwise breach rests on a ruling after `ADJUDICATED`.
- **G3** Observation returns from `UNKNOWN` to `CURRENT` only through fresh valid evidence or reconciliation with the authoritative source; conflicting valid sources give `CONFLICTING`. **Adjudication never changes an observation:** a ruling decides rights; it does not refresh data.
- **G4** `CLOSED` requires every required claim `VERIFIED` or `BREACHED`, no open dispute, and no open remedy. `DEFAULTED` is not `SETTLED`: an unpaid claim must be reified as a residual obligation with its own identifier, amount, creditor and priority. Nothing owed vanishes at close. Closing also revokes the executor and bumps the assignment generation, so a destination rejects any request still in flight.
- **G5** `UNASSIGNED` means nobody may execute now; the debt remains. Reassignment by the principal within the mandate is unilateral. Breach comes only through G2 and a deadline, never from losing an agent.
- **G6** `DUE` only after breach or a ruling.
- **G7** `VERIFIED` is never erased. A challenge appends `VERIFICATION_CHALLENGED`; a new evaluation is recorded with its own version.
- **G8** Every claim starts `NOT_OBSERVED`. Absence of evidence is not healthy evidence.
- **G9** A multi-party commitment becomes `ACCEPTED` only when every required party's signed acceptance is recorded. Each acceptance is bound to the exact commitment hash, rulebook version, commitment version, deadline and acceptance id. Until then it stays `PROPOSED` with a time limit; a late or stale-version acceptance is rejected.
- **G10** Three identifiers are never one counter: `CommitmentVersion` (what the parties accepted), `AssignmentGeneration` (which executor generation acts) and `ResourceFenceToken` (what a destination may still accept). Replacing an agent must not void an acceptance; amending a rulebook must not carry an old request past a destination without fencing.

## Novation

Changing the debtor is a legal event, not a region. In the working model the old obligation is closed with reason `NOVATED` and a linked new obligation opens for the new debtor, with remaining work and surviving guarantees stated explicitly. Whether the creditor's consent is required is a parameter of the governing law and the contract, **not a universal rule** `[Decision]`.

## What the formal model covers

| Guard or rule | TLA+ invariant | Injected bug that must break it |
|---|---|---|
| G1 | `NoFalseVerified` | `TrustClaim` |
| G2 | `NoUnsupportedBreach` | `BreachOnUncertain` |
| G4 close needs every claim resolved and no lost claim | `NoInvalidClose` | `CloseWithPending`, `CloseWithoutResidual` |
| G4, G5 closing revokes the executor; nothing lands after close | `NoAssignmentAfterClose`, `NoEffectAfterClose` | `CloseKeepsAssignment` |
| G5, G10 stale generation rejected | `NoStaleEffect` | `NoFence` |
| G7 a ruling overturns a verification only after a challenge | `VerifiedHistoryKept` | `OverturnWithoutChallenge` |
| G9 acceptance bound to the version | `NoActiveUnaccepted` | `NoVersionBinding` |
| G9 no acceptance after the time limit | `NoLateAcceptance` | `AcceptAfterExpiry` |
| Receipt is not settlement; settlement is the only recovery path | `NoInvalidSettlement` | `ReceiptIsSettlement` |
| Joint recovery | `NoDoubleRecovery` | `NoGroupCap` |
| Safe release of `UNKNOWN` | `DestinationSafe` | `ReleaseWithoutFence` |

Not modelled yet: novation; several recovery groups and resource-scoped fences; liveness and fairness; a versioned verification history (G7 is modelled with two flags); a residual claim as a separate obligation (an amount is modelled); evidence authenticity. Multi-claim commitments are covered by one passing case with two claims. See [tla/README.md](tla/README.md).
