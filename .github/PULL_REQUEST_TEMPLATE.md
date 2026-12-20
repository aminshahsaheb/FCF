## What changes

<!-- One or two sentences. Link the issue, source or experiment it relates to. -->

## Evidence

- [ ] Every new factual claim carries a label: `[Verified]`, `[Reported]`, `[Hypothesis]`, `[Decision]` or `[Open]`
- [ ] `[Verified]` claims name the exact source, version and what was actually inspected
- [ ] Limitations and negative results are kept, not removed

## Specification and formal model

- [ ] Invariant or guard changes are reflected in `spec/` and, if modelled, in `spec/tla/`
- [ ] `python3 run_checks.py` (in `spec/tla/`) passes, including every bug-injection case
- [ ] A new guard has a matching bug switch, or the README of the model says it has no negative test

## Experiments

- [ ] Method, artifact versions, seeds or schedules and environment are recorded
- [ ] No system was tested without the owner's written authorization

## Housekeeping

- [ ] `CHANGELOG.md` updated for user-visible changes
- [ ] No secrets, personal data or hidden model reasoning included
