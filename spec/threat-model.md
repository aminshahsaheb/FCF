# Threat model

> Status: `[Decision]` proposed. Listed threats are assumptions to be tested, not claims of coverage.

| # | Threat | Notes | Mitigation | Test |
|---|---|---|---|---|
| 1 | Malicious agent | Acts outside its mandate | INV-02, INV-10, INV-11 | E1 |
| 2 | Malicious principal | Issues authority it does not have; disputes in bad faith | INV-15, INV-08 | none |
| 3 | Colluding coalition | Coordinated approvals or votes | INV-07, INV-15, independence axes | E2 |
| 4 | Sybil network | Many fake identities | INV-07 | none |
| 5 | Compromised coordinator | Reorders or forges proposals | Coordinator has no authority; gate decides locally | none |
| 6 | Compromised verifier | Reports false findings | INV-05, anchors | E2 |
| 7 | Infrastructure failure | Partition, lost acknowledgement, restart | INV-04, INV-09, INV-10 | Model, E1 |
| 8 | Governance capture | Rules changed to favour a faction | INV-06, G9, independent adjudication | none |
| 9 | Monoculture | Everyone honest and wrong together, no adversary needed | Evidence axes, anchors, INV-17 | E2 |
| 10 | Human approval fatigue | A human is in the loop but approves everything | Oversight tests; irreversibility gate (INV-13) | E1 `[Reported]` tools |
| 11 | Evaluator gaming | The agent learns to pass the audit, not to be correct | Held-out cases, destination-side oracle, re-verification | E1, E2 |
| 12 | Conflicted auditor | An auditor paid by the party audited | Results policy in [GOVERNANCE.md](../GOVERNANCE.md): negative results cannot be removed, fees independent of the result, scope fixed in advance | n/a |

Out of scope: aligning a dominant superintelligence; a world with fully concentrated power; deciding what is legitimate. An unaddressed externality that flows through a resource with no governing owner can only be declared, disclosed and referred to an external authority.
