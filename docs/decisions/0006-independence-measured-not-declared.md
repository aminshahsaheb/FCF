# ADR-0006: Independence is measured, not declared

**Status:** Adopted.

**Context.** Independent juries block capture in one study, but with the same model family; reviewers from different vendors can share a data source; extra same-source voters barely lower common-cause failure.

**Decision.** Treat interests, errors and evidence as separate axes. Record a provenance graph per decision. Report joint miss, conditional miss and evidence overlap; keep beta factor and effective sample size as secondary, descriptive quantities. Prefer anchors to votes.

**Consequences.** No single independence score. Experiments must be paired and analysed with clustering.
