# Contributing

Thank you for helping. This project values corrections, counterexamples and negative results over additions.

## Ways to contribute

- **Challenge a claim.** Use the *Challenge a claim* issue form. Give a source, a version, a counterexample or a reproducible trace. "Another model agrees" is not evidence.
- **Report a source.** Use the *Report a source* form and say how much of it you inspected.
- **Propose or report an experiment.** Use the *Propose or report an experiment* form. State what would falsify the hypothesis.
- **Improve the formal model.** Add a guard together with a bug switch that breaks it, or say in the model README that it has no negative test.

## Ground rules

1. Every factual statement carries a label: `[Verified]`, `[Reported]`, `[Hypothesis]`, `[Decision]` or `[Open]` ([ADR-0001](docs/decisions/0001-evidence-discipline.md)).
2. Do not remove limitations or negative results to make something look stronger.
3. Date counts and versions; they change quickly.
4. Never test a system you do not own without the owner's written permission.
5. Do not commit secrets, personal data or hidden model reasoning.

## Pull requests

Use the template. Run the checks that apply:

```bash
python -m pytest experiments/e2 -q         # after: pip install -r experiments/e2/requirements.txt pytest
cd spec/tla && python3 run_checks.py       # needs Java 21+ and tla2tools.jar, see spec/tla/README.md
python3 scripts/check_links.py             # relative links in the Markdown files
```

Commit messages follow Conventional Commits (`feat:`, `fix:`, `docs:`, `chore:`). Contributions are accepted under the project license (Apache-2.0, section 5).

## Large changes

Architectural changes need a short ADR in `docs/decisions/` stating context, decision and consequences, and an entry in `CHANGELOG.md`.
