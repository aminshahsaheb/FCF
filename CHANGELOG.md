# Changelog

All notable changes. Format based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). The project is a research baseline; versions mark baselines, not product releases.

## [0.4.2] - 2026-12-25

### Fixed
- README.fa.md counts and CITATION.cff version corrected; CI no longer cancels runs on main.
- CI and docs pin the stable TLC release v1.7.4 (2.19) after the rolling build changed upstream. All 17 cases give the same outcomes and state counts.

## [0.4.1] - 2026-12-21

### Fixed (model, after independent review; see [docs/reviews/round-4.md](docs/reviews/round-4.md))
- The destination now checks fence tokens only; closing a commitment revokes the executor and bumps the generation.
- Settlement is the only recovery path and `SETTLED` requires the shared claim to be fully recovered.
- The residual claim after default carries an amount instead of a Boolean.
- A ruling can overturn a verification only after an explicit challenge.
- `Claims` must be non-empty; `TypeOK` covers every variable.

### Added
- Three bug switches (`CloseKeepsAssignment`, `OverturnWithoutChallenge`, `AcceptAfterExpiry`), a passing two-claim case; 17 cases in total.
- CI verifies the TLC checksum and runs weekly to detect upstream change; a test for the clustered independent-groups test size.
- `docs/reviews/` with the disposition of review round 4.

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
