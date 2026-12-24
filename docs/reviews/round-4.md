# Review round 4 (2026-12-21)

An independent review of the first public baseline was recorded in draft [pull request #6](https://github.com/aminshahsaheb/FCF/pull/6) (full text, Persian). That pull request was not merged as submitted; the findings were checked against the model and handled as follows.

| Finding | Assessment | Action |
|---|---|---|
| Settlement and collection are two accounting paths; the shared-cap invariant only covered collection | Valid | Collection removed; settlement is the only recovery path; `SETTLED` requires the shared claim fully recovered |
| `Close` ignores requests in flight | Valid. Root cause: the model let the destination read our lifecycle | The destination checks fence tokens only; `Close` revokes the executor and bumps the generation; `NoEffectAfterClose` |
| `Close` with an active assignment | Valid | `NoAssignmentAfterClose`, bug switch `CloseKeepsAssignment` |
| `DEFAULTED` with a Boolean residual | Valid | The residual carries an amount; `NoInvalidClose` requires it |
| A ruling over a verified claim erases the verification (G7) | Valid; not caught by the earlier model | Explicit `Challenge` step, `VerifiedHistoryKept`, bug switch `OverturnWithoutChallenge`. History is still modelled with flags, not versions |
| Empty `Claims` makes some invariants vacuous; `TypeOK` incomplete | Valid | `ASSUME Claims # {}`; `TypeOK` covers every variable |
| The acceptance time limit has no negative test | Valid | `NoLateAcceptance`, bug switch `AcceptAfterExpiry` |
| Only single-claim cases | Valid | A passing case with two claims |
| No novation, liveness, several groups | Valid; deferred | Listed under "not modelled" |
| CI should verify the TLC checksum | Valid | `TLA2TOOLS.sha256`; the release tag is rolling, so a hash change is a deliberate pull request; a weekly run detects drift |
| The clustered independent-groups test is not tested for size | Valid | Test added |
| SOUNDGATE de-duplicates per run, not per resource fence | `[Reported]` by the reviewer from the code | Note added to [E1](../../experiments/e1/README.md); verify by reading |
| A list of 20 named organizations with contact routes was added to the public repository | Not adopted | An outreach list is commercially sensitive and one entry points to an individual's profile page; kept private ([ADR log](../decisions/README.md)) |
| Licence declared as Apache-2.0 in several files while the decision log says "pending" | Valid inconsistency | Left open until the maintainer confirms |

The review also stated, correctly, that "nine bugs found" shows only that those nine, in that bounded space, were caught; it does not show the model is complete.
