# Decision log

Short architecture decision records (ADRs) and a log of decisions with their status. Format: context, decision, consequences. `[Decision]` means adopted as the working baseline by the maintainer's process; `[Open]` means disputed.

## ADRs

| ADR | Title | Status |
|---|---|---|
| [0001](0001-evidence-discipline.md) | Evidence discipline: every claim is labelled | Adopted |
| [0002](0002-one-debtor-per-obligation.md) | One debtor per obligation; multiplicity through linked obligations | Open (disputed) |
| [0003](0003-observation-per-claim.md) | Observation and performance are per claim; adjudication never refreshes observation | Adopted |
| [0004](0004-ledger-records-not-truth.md) | The ledger records; it does not assert the truth of the world | Adopted |
| [0005](0005-baseline-before-new-gate.md) | Compare with existing gates before building a new one | Adopted |
| [0006](0006-independence-measured-not-declared.md) | Independence is measured, not declared | Adopted |
| [0007](0007-separate-version-generation-fence.md) | Version, generation and fence token are separate identifiers | Adopted |

## Log

| Date | Decision | Reason | Status |
|---|---|---|---|
| 2026-12-17 | Start a charter; two AI systems review each other | Work had outgrown one chat | Adopted |
| 2026-12-18 | Replace the flat state machine with independent regions | Review: mixed unrelated questions | Adopted |
| 2026-12-18 | Remove `Custody`; separate Assignment from Obligation; novation is a legal event | Review: conflated execution and debt | Adopted |
| 2026-12-18 | Independence is not, by itself, the commercial differentiator | Existing independent-assurance firms | Adopted |
| 2026-12-18 | Earlier power-analysis numbers withdrawn; code and corrected results published | Independent re-run found unmatched marginals | Adopted |
| 2026-12-19 | E1 narrowed to eight tests with real baselines and a destination oracle | Overlap with existing tools | Adopted |
| 2026-12-19 | Bounded TLA+ core with injectable bugs | A passing invariant proves little unless it can fail | Adopted |
| 2026-12-19 | Auditors do not run AIUC-1 technical tests, so "sell tests to auditors" is weak | Primary and secondary sources | Hypothesis |
| 2026-12-19 | Default license Apache-2.0 | Corporate-friendly patent grant | Pending maintainer confirmation |
| 2026-12-19 | Baseline v0.4 is a research baseline, not approval to build | Independent review | Adopted |
| 2026-12-21 | Destination checks fence tokens only; closing revokes the executor and bumps the generation | Review: the model let the destination read our lifecycle | Adopted |
| 2026-12-21 | Settlement is the only recovery path; `SETTLED` means the shared claim is fully recovered | Review: two accounting paths | Adopted |
| 2026-12-21 | A ruling overturns a verification only after an explicit challenge | Review: G7 was not enforced in the model | Adopted |
| 2026-12-21 | Prospect lists and contact routes stay out of the public repository | Commercially sensitive; includes pointers to individuals | Adopted |
| 2026-12-21 | Licence is declared Apache-2.0 in several files while this log says pending | Inconsistency found in review | Open: maintainer to confirm |
