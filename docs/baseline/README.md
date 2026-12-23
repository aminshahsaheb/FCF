# Baseline v0.4

A **research baseline**: the state of the project at one moment, with its evidence and its disagreements. It is not approval to build a product and not approval of the architecture.

| File | Contents |
|---|---|
| [FCF_Charter_v0.4.fa.md](FCF_Charter_v0.4.fa.md) | The Persian working charter: history of the work, decisions, experiments, collaboration protocol, instructions for the next round. It includes internal working notes and is kept for continuity |

> **Erratum.** The Persian charter was written before review round 4. Its section 8.11 reports 13 model-checking cases and 9 injected bugs; the current model has 17 cases and 12 injected bugs ([spec/tla/results.md](../../spec/tla/results.md)). The repository is the source of truth where they differ.

## Where the project stands (2026-12-19)

- **Question.** What can be built that remains needed when machine intelligence is cheap and abundant? Working answer: infrastructure for what intelligence cannot produce alone: independent evidence, consent, shared limited resources and accountable consequences.
- **Prior art is dense.** Most architectural ideas in the early discussion already had 2026 preprints. Novelty of ideas is not the strategy; verified measurement on real systems is.
- **Formal core.** A bounded TLA+ model with twelve injectable bugs, all caught by the intended invariants. An independent review found gaps in the first version; they are fixed and recorded in [reviews/round-4.md](../reviews/round-4.md).
- **Entry hypothesis.** Temporal integrity testing: do cancel, timeout, approval, delegation and resource-use controls hold under concurrency and failure? Existing tools (SOUNDGATE, AgentAck, Agent Security Harness) cover part of it; E1 targets the residual with a destination-side oracle. `[Hypothesis]`
- **Market.** AIUC-1 already runs independent technical testing, and accredited auditors review controls but do not run the tests, so "independent audit" is no longer a differentiator. Who would pay for what is unknown and is the purpose of E3. `[Hypothesis]`

## Open disagreements

| Topic | Positions | How it gets settled |
|---|---|---|
| INV-03 responsibility model | One debtor per obligation with linked obligations and conserved groups, versus several roles in one record | Model five real contract types in the formal model; the maintainer decides |
| Differentiation from AIUC-1 | "Destination-side evidence under controlled schedules" versus judged traces | Read its test catalog; E3 |
| Commercial model with open tools | Open probes make the tests a commodity; value may sit in independent reports and re-verification | E3 and the maintainer |

## Next gate

At most six weeks: at least one reproducible failure on a real system **and** a buyer signal. Otherwise change direction or stop. See [../roadmap.md](../roadmap.md).
