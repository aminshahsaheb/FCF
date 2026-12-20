# Prior-art atlas

> Status: `[Reported]` unless stated. Dated 2026-12-19. Most entries are preprints; apart from those marked `[Verified]`, they were seen as abstracts, snippets or secondary descriptions and must be read in full before this project relies on them. "Not found" means "not found in a limited search", never "does not exist". Depth of reading for every source is in [references/sources.md](../../references/sources.md).

| Idea in this project | Existing work | What remains for FCF |
|---|---|---|
| Authority succession on agent replacement, fork, rollback; sibling duplication; self-certification | Zhu and Wang, arXiv 2610.00347 `[Verified]` (relevant sections) | Legal novation and commitments across organizations |
| Stop, cancel and approval controls that actually hold | Stop Means Stop, arXiv 2607.14166 and its SOUNDGATE repository `[Verified]` (abstract, repo); AgentAck 0.7.0 `[Verified]` (package); Agent Security Harness 4.35.0 `[Verified]` (package) | Cancel and timeout effects, replay, shared-trigger duplicates, destination fencing, reservation release |
| Protocol and delegation conformance, fault-tolerant budgets | AgentRFC 2603.23801; Fault-Tolerant Budget Conservation 2610.00349; DelegateGuard 2610.16005 | Cross-organization obligations and settlement |
| Multi-principal coordination | MPAC `[Reported]` (pre- and post-commit models, reference implementation) | Evidence, settlement, joint liability |
| Governance stress testing | Institutional Red-Teaming 2607.07695; DeepMind self-governance 2612.07908 `[Verified]` | A residual question for real deployments, not simulations |
| Multi-agent failure modes and which interventions work | Anthropic multi-agent governance study `[Verified]` | Mapping to enforceable invariants |
| Independence-aware quorums, correlated reviewer errors | Epistemic Fault Domains 2609.02925; EP-QUORUM IETF draft; Second Opinions or Echoes 2612.05742; Preference Optimization Drives Monoculture 2606.26583 | Per-decision provenance and anchors in a gate; measurement on a real pipeline |
| Governance as institutional design | Multi-Agent AI Safety as an Institutional Design Problem 2608.09828; Institutional AI 2601.11369; AgentCity 2604.07007 | n/a (context) |
| Simulated societies and markets of agents | GovSim 2404.16698; Magentic Marketplace 2510.25779; Concordia-based governance work 2603.18894 | Not built from scratch; reuse |
| Independent certification and testing of agents | AIUC-1 `[Verified]` (coding-agent technical docs, methodology); Lexic, Sigma Eval, Zeo (conversational agents) `[Reported]`; Cyara, Noma, Straiker, WitnessAI, Check Point `[Reported]` | Differentiation is a hypothesis (below) |

Older roots, not reviewed here: social commitments, normative multi-agent systems, electronic institutions, sagas for long-running transactions, capability-based security, double-entry bookkeeping (conserved quantities), legal novation and assignment, common-cause failure analysis in functional safety.

## Competitive position

- AIUC-1 runs independent technical testing itself, and accredited auditors review controls and evidence rather than running the tests `[Verified, several independent secondary sources]`. In coding-agent testing, a trace is judged by an LLM, with red and blue LLM roles, alongside tools such as Semgrep, in sandboxes `[Verified]`.
- Open tools already test approval binding, replay and denial (AgentAck, Agent Security Harness) and effect admission (SOUNDGATE).
- **Therefore** "independent audit", "behavioural testing" and "testing plus runtime control" are not differentiators `[Decision]`.
- **Hypothesis:** the residual is destination-side evidence under controlled schedules for cancel, timeout, resume, shared-trigger duplicates, fencing, credential-path coverage and safe release of unknown reservations. Whether a buyer exists is untested.
