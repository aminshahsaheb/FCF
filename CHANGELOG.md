# Changelog

All notable changes. Format based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). The project is a research baseline; versions mark baselines, not product releases.

## [0.4.0] - 2026-12-19

### Added
- Repository foundation: Apache-2.0 license, community files, issue forms, CI, citation metadata, hero image.
- `spec/`: lifecycle (six independent regions, guards G1 to G10), invariants INV-01 to INV-18, evidence and independence model, threat model, glossary.
- `spec/tla/`: bounded TLA+ core with nine injectable bugs and a runner; 13 TLC cases behave as expected.
- `experiments/e1`, `e2`, `e3`: protocols; E2 power simulation with tests.
- `docs/`: architecture, roadmap, baseline, decision log with seven ADRs, prior-art atlas; `references/` with source depth and versions.

### Changed
- Flat state machine replaced by independent regions; observation and performance are per claim.
- `Custody` removed; Assignment separated from the obligation; novation treated as a legal event.
- E1 narrowed to eight tests with real baselines and a destination-side oracle.

### Corrected
- Earlier E2 power figures withdrawn (unmatched marginals); code now one-sided, marginal-preserving, Welch-corrected and reports independent families.
- Closing a commitment with pending claims was allowed in an earlier guard; the model now forbids it and has a bug switch that proves the invariant fails without it.

## [0.1.0] to [0.3.0] - 2026-12-17 to 2026-12-18

Working charter drafts, kept as history in the decision log.
