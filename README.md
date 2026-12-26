<p align="center">
  <img src="docs/assets/hero.svg" alt="FCF, Federated Coordination Fabric: verifiable commitments between independent parties" width="100%">
</p>

# FCF: Federated Coordination Fabric

[![Status](https://img.shields.io/badge/status-research%20baseline-F59E0B)](docs/roadmap.md)
[![CI](https://github.com/aminshahsaheb/FCF/actions/workflows/ci.yml/badge.svg)](https://github.com/aminshahsaheb/FCF/actions/workflows/ci.yml)
[![Formal](https://img.shields.io/badge/TLA%2B-bounded%20model%20checked-5319e7)](spec/tla/README.md)
[![Claims](https://img.shields.io/badge/claims-evidence--labelled-0075ca)](docs/decisions/0001-evidence-discipline.md)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue)](LICENSE)

**FCF is a research baseline for commitments between independent parties: people, organizations and AI agents.** It contains a specification, a bounded formal model and reproducible experiments. It is not a product, a protocol standard or a security guarantee.

> Research language: English. A Persian summary is in [README.fa.md](README.fa.md); the Persian working charter is in [docs/baseline](docs/baseline/README.md).

## Why this exists

AI agents now act across organizational boundaries: they buy, deploy, approve, reserve capacity and spend money on behalf of someone. The tooling around them covers identity, tool gateways, observability and model evaluation. Several questions stay open, and they are the ones this project works on:

- Who is bound by what, and what happens to a commitment when the agent, the model or the organization behind it changes?
- Can an effect still happen after a cancel, a timeout or a restart?
- Is "done" supported by evidence from outside the party that claims it, and what does the system do when the outcome is **unknown**?
- When several parties share a resource, who may reserve it, and how is it released safely after a failure?

## The idea in one paragraph

A claim is only as strong as what exists **outside the control of whoever made it**. FCF therefore treats a small number of things as first-class: an obligation with one named debtor; evidence kept separate from the claimant; an explicit `UNKNOWN` state; owner-local enforcement at the point of execution; and independence of verifiers that is **measured, not declared**. Intelligence makes claims cheap. It does not make independent evidence, consent, shared resources or accountable consequences cheap.

## What is in this repository

| Path | Contents | Status |
|---|---|---|
| [`spec/`](spec/README.md) | Lifecycle, invariants, evidence and independence model, threat model, glossary | Proposed; contested items marked |
| [`spec/tla/`](spec/tla/README.md) | Bounded TLA+ core with 12 injectable bugs, checked in CI | Verified within small bounds |
| [`experiments/e1`](experiments/e1/README.md) | Temporal control testing against real agent frameworks | Designed, not yet run |
| [`experiments/e2`](experiments/e2/README.md) | Reviewer-independence study and power simulation | Simulation reproducible; study not run |
| [`experiments/e3`](experiments/e3/README.md) | Discovery interviews: who has this problem and who pays | Not started |
| [`docs/`](docs/architecture.md) | Architecture, roadmap, decision records, prior-art atlas, baseline | Living |
| [`references/`](references/sources.md) | Sources with version, date and how deeply each was read | Living |

## Architecture at a glance

```mermaid
flowchart LR
  subgraph Authority
    R["Rulebook (human-held, versioned)"] --> M["Mandates"]
    P["Principals (can bear consequences)"] --> M
  end
  subgraph Coordination
    A["Agent instances (replaceable)"] -->|propose| C["Coordinator (no authority)"]
  end
  subgraph Execution
    G["Owner-local gate"] --> X["Resource or destination"]
  end
  subgraph Evidence["Evidence and judgment"]
    E["Evidence anchors: receipts, settlement"] --> V["Verifiers with provenance"]
    D["Independent adjudication"]
  end
  M --> A
  A -->|request| G
  X --> E
  C --> L[("Event ledger: records and order, not world truth")]
  G <--> L
  V --> L
  L <--> D
```

Coordination, authority, execution and adjudication are kept apart. No party may issue its own authority, prove its own success **and** adjudicate its own dispute. Details: [docs/architecture.md](docs/architecture.md).

## Evidence status

Every factual statement in this repository carries a label. See [ADR-0001](docs/decisions/0001-evidence-discipline.md).

| Component | Label | What that means |
|---|---|---|
| Bounded TLA+ core | `[Verified]` | 17 TLC runs: 5 pass; 12 injected bugs are each caught by the intended invariant. Tiny constants; a pass is not a proof |
| E2 power simulation | `[Verified]` | Reproducible and tested in CI, but a synthetic model, not a measurement of real LLMs |
| Lifecycle and invariants | `[Decision]` / `[Open]` | Proposed baseline; `INV-03` (responsibility model) is still disputed |
| E1 and E3 | `[Open]` | Designed; no results yet |
| Market, differentiation and product claims | `[Hypothesis]` | Not established; see the [atlas](docs/research/atlas.md) |

## Principles

1. **Evidence before assertion.** No claim without a label; agreement between AI systems is not evidence.
2. **Separation of duties.** Authority, evidence and adjudication belong to different parties.
3. **`UNKNOWN` is a state, not an error.** Silence never becomes success or failure by timeout.
4. **The ledger records; it does not assert the truth of the world.** Event record, receipt and settlement evidence are different things.
5. **Independence is measured.** Interests, errors and evidence are three different axes; adding more same-source voters does not add independence.
6. **Baseline before build.** Run existing tools first; build only the residual gap.
7. **Honest scope.** FCF does not solve alignment of a dominant superintelligence and assumes several independent centers of power.

## Positioning and related work

The space is crowded and moving quickly. Novelty of ideas is **not** claimed here. The work builds on, and should be compared with: Zhu and Wang on authorization succession (arXiv 2610.00347), the SOUNDGATE enforcement-gap measurements, AgentAck and Agent Security Harness for approval and oversight testing, MPAC for multi-principal coordination, DeepMind's and Anthropic's multi-agent governance studies, and AIUC-1 as an existing independent certification scheme. See the [atlas](docs/research/atlas.md) and [sources](references/sources.md).

## Reproduce

```bash
# E2 power simulation (about a minute)
pip install -r experiments/e2/requirements.txt pytest
python experiments/e2/power_sim.py
python -m pytest experiments/e2 -q

# TLA+ model checking, including every injected-bug case (Java 21+)
cd spec/tla
curl -fsSL -o tla2tools.jar https://github.com/tlaplus/tlaplus/releases/download/v1.7.4/tla2tools.jar
python3 run_checks.py          # fast cases; add --all for the heavy exhaustive case
```

## Roadmap and decision gates

The next steps are a prior-art atlas, a model-checked formal core, E1 against real frameworks with a destination-side oracle, and customer discovery from week one. If no reproducible failure is found on a real system and no buyer appears within six weeks, the direction is changed or stopped, not extended. See [docs/roadmap.md](docs/roadmap.md).

## Method and provenance

Developed by a human maintainer with the assistance of two AI systems that review each other's work. The maintainer decides. AI agreement is never counted as evidence; each `[Verified]` claim names an external source, a test run or a measurement. Disagreements are recorded in [docs/decisions](docs/decisions/README.md) together with the experiment that would settle them.

## Contributing, security, citation, license

- Contribute: [CONTRIBUTING.md](CONTRIBUTING.md), [GOVERNANCE.md](GOVERNANCE.md), [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md)
- Security or safety reports, privately: [SECURITY.md](SECURITY.md)
- Cite: [CITATION.cff](CITATION.cff)
- License: [Apache-2.0](LICENSE)

Testing someone else's system without written permission is out of scope and unwelcome.
