# FCF — Federated Coordination Fabric

> زیرساختِ آنچه هوش به‌تنهایی نمی‌سازد

**وضعیت پروژه:** Research / Pre-validation  
**Baseline:** v0.3 — 18 December 2026  
**Decision owner:** Amin  
**Approval status:** Proposed. No proposal in this repository is a project decision unless Amin records approval in the decision log.

## What this project investigates

FCF investigates how independent people, organizations, and agents can coordinate commitments, resources, actions, evidence, disputes, and remedies without transferring local authority to a global coordinator.

The long-term research question is:

> How can independent entities preserve authority, responsibility, and verifiable outcomes while coordinating across organizational and technical boundaries?

The near-term research question is narrower:

> Can we independently test whether an agentic system enforces its declared controls under concurrency, cancellation, timeout, restart, delegation, and partial failure — using evidence from the destination, not only the agent's own trace?

The near-term audit hypothesis is **not yet validated**. It must be tested against existing tools, standards, real deployments, and buyer demand.

## Current boundary

This repository is a research record. It is not yet a product implementation.

Until the first validation gate is passed, do not:
- build a large FCF simulator;
- build a new general-purpose execution Gate before baseline comparisons;
- treat the proposed architecture or invariants as proven;
- claim market demand, technical differentiation, or formal correctness without evidence.

The proposed entry point is independent testing of agent controls. FCF remains the longer-term research direction. This is a hypothesis, not a final product decision.

## Research workstreams

| Workstream | Purpose | Current status |
| --- | --- | --- |
| E0 — Research Atlas | Map prior work, standards, tools, and competitors | In progress |
| E1 — Temporal control testing | Test approval, cancellation, timeout, resume, fencing, and destination effects | Proposed |
| E2 — Reviewer independence | Measure correlated misses and the value of independent evidence anchors | Proposed; power simulation requires documented assumptions |
| E3 — Commercial discovery | Interview agent teams, auditors, insurers, and enterprise buyers | Proposed |
| Formal Foundation | Model the minimal commitment and reservation core; check invariants | Not implementation-ready |

## Evidence rules

- Agreement between models is not independent evidence.
- A repository, paper, standard, or product is not marked reviewed unless its relevant source was inspected.
- A test result must include the exact artifact/version, method, environment, seed or schedule where applicable, and limitations.
- An agent trace is an event record. It does not, by itself, prove that a destination effect did or did not happen.
- A destination receipt is not automatically settlement evidence. The evidence plan must define what is sufficient.
- NOT_OBSERVED and UNKNOWN must never be silently converted to PASS, VERIFIED, or FAILED.
- Negative results and scope limitations must remain in the record.

## Proposed repository layout

- docs/baseline/ — Research charter and versioned project baselines
- docs/decisions/ — Decisions approved by the owner; unresolved disagreements
- docs/research/ — Research atlas and source assessments
- spec/tla/ — Formal models and TLC configurations
- experiments/e1/ — Temporal control and destination-effect tests
- experiments/e2/ — Reviewer-independence protocol and analysis
- experiments/e3/ — Interview protocols and anonymized findings
- references/ — Stable references, versions, hashes, and source notes

Create files only when their content exists. Do not add empty placeholder directories or present proposed material as completed work.

## First validation gate

The current proposal sets a six-week first gate. It requires:
1. at least one real, material, reproducible control failure; and
2. at least three teams willing to run a pilot, with at least one willing to pay or make a purchase commitment.

If this gate is not met, change the entry hypothesis or stop. Do not extend the deadline by default.

## Decision authority

Amin is the sole project decision owner. GPT and Claude provide research, implementation proposals, and independent criticism. Their agreement is not evidence and does not approve a decision.

See the versioned project baseline and decision log before changing scope.
