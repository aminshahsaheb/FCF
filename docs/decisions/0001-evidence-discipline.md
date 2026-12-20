# ADR-0001: Evidence discipline

**Status:** Adopted.

**Context.** The project is developed with two AI systems that tend to agree with each other and with their user. Prior art in this field is dense and changes weekly, and some figures from search snippets were wrong.

**Decision.** Every factual statement carries one label: `[Verified]` (the exact source, version and what was inspected are named), `[Reported]` (from a source not fully inspected), `[Hypothesis]`, `[Decision]` or `[Open]`. Agreement between AI systems never upgrades a label. Counts and versions are dated.

**Consequences.** Statements are sometimes weaker than readers expect. Corrections are cheap and recorded. Claims that cannot be labelled are removed.
