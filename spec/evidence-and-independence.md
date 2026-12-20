# Evidence and independence

## Three kinds of record

| Kind | Meaning | Example |
|---|---|---|
| Event record | What the system received or recorded | The request was sent |
| Receipt | What the destination acknowledged | HTTP 200 |
| Settlement evidence | The final, reliable outcome | The bank settled the payment |

A signed receipt can still be a false claim by a faulty system. The ledger keeps order and history; it is not the authority on the world.

## What the destination is worth as a witness

A destination receipt is independent evidence only if the destination is not under the control root of the claimant. In our experiments the destination is a test oracle we control. In a deployment, **who controls the destination** must be assessed separately `[Open]`.

## Three axes of independence

| Axis | Question | How to measure |
|---|---|---|
| Interests | Is the judge separate from the judged and from beneficiaries? | Ownership and control graph |
| Errors | Do they go blind in the same place? | Seeded defects, joint and conditional miss rates |
| Evidence | Did they all see the same input? | Provenance graph of inputs |

Two reviewers from different companies that read the same database and the same monitoring feed have nominal independence and no evidence independence. A per-decision provenance record is kept instead of a single independence score.

## Common-cause model (descriptive, with limits)

For a gate the practical question is the probability that **all** reviewers miss. Safety engineering models redundancy with a beta factor: a share `beta` of each channel's failures has a common cause `[Reported]`. For two channels, with per-channel miss probability `p`:

`P(both miss) ≈ (1 − beta)² · p² + beta · p`

| p | beta | two channels | three channels | independent, two |
|---|---|---|---|---|
| 0.1 | 0.1 | 0.018 | 0.011 | 0.010 |
| 0.1 | 0.3 | 0.035 | 0.030 | 0.010 |
| 0.1 | 0.5 | 0.053 | 0.050 | 0.010 |

The floor is `beta · p`: extra same-source channels barely lower it. Only real diversity or an independent **anchor** does.

Limits: the beta factor was built for hardware with constant failure rates; LLM errors on a defect set are not that. Here it is a descriptive parameter of a fitted model, reported with a confidence interval, never a universal measure of independence. `beta` is estimated by solving `p²β² + (p − 2p²)β + (p² − q) = 0` for the observed `p` and joint miss `q` (the shortcut `q/p` holds only for small `p`). Primary E2 metrics are joint miss, conditional miss, incremental recall, false positives, evidence overlap and dependence on root cause. The effective-sample-size formula `n / (1 + (n − 1)ρ)` is exact only for the variance of an average with equal pairwise correlation and is secondary.

## Anchors before votes

A shared-source majority adds little beyond a ceiling. What helps is an **anchor**: a source whose errors arise a different way, such as a proof checker, a test or specification written before the work, a physical measurement, a settled transaction, or a human with a stake who sees the raw evidence. Where an anchor can be built, build it; use governance and adjudication for what remains.

## What the literature does and does not show

- Independent juries blocked takeover in a 2026 study, but the jurors came from the same model family. That supports separation of **role and interest**, not decorrelation of **errors** `[Verified]`.
- A multi-agent study found that sharing conclusions on a common board made groups stay on a wrong answer, while sharing only raw evidence improved results `[Verified]`.
- The same work found that incentives such as money and peer sanctions were often ineffective on agents, so consequences must attach to principals and resources, not to agents `[Verified]`.
