# E2: reviewer independence

**Status:** simulation reproducible; study not run. `[Open]`

## Question

Does adding another reviewer reduce missed defects, or does it repeat the same mistake? How much do same-family reviewers share common-cause misses compared with cross-family reviewers?

## Files

| File | Purpose |
|---|---|
| [`power_sim.py`](power_sim.py) | Power simulation for the planned design |
| [`test_power_sim.py`](test_power_sim.py) | Sanity tests run in CI |
| [`results-v0.4.txt`](results-v0.4.txt) | Stored output of the simulation |

## What the simulation says (and does not)

Model: three reviewers, marginal miss probability 0.3, a beta-factor style common cause shared inside the same family and, less, across families; defects in families of size m with their own Beta-distributed difficulty so the marginal stays 0.3. One-sided tests at alpha 0.05. Paired design (same defects for both pairs):

| Defects | Independent families (m = 10) | Power, large gap, m = 1 | Power, large gap, m = 10 |
|---|---|---|---|
| 80 | 8 | 46% | 34% |
| 160 | 16 | 72% | 57% |
| 320 | 32 | 93% | 81% |
| 640 | 64 | 100% | 98% |

"Large gap" is beta 0.5 against 0.1. For a medium gap (0.4 against 0.15) the same rows give 24, 38, 62, 87% (m = 1) and 17, 28, 46, 73% (m = 10). A small gap stays below 30% even at 640. The independent-groups design is weaker.

Limits: a synthetic model; beta is a parameter of the model, not a measurement of real independence; the number of **families** matters more than the number of defects.

## Corrections (history)

An earlier version overstated power because it did not hold the marginal miss rate fixed; an independent re-run showed this. The current code uses a one-sided test, a Beta-distributed family difficulty that keeps marginals at 0.3, Welch degrees of freedom and reports the number of families. Earlier numbers are withdrawn.

## Study design (planned)

Pre-register hypothesis, tests and analysis before running. Five channels: same-family model, other model from the same provider, other provider, static analysis, deterministic test or formal checker; humans for the manual set. Seeded defects: hundreds of automatic mutations for power, 60 to 100 realistic manual defects for validity, reported separately; each with root cause, mutation family, defect class, realism, pre-recorded ground truth and an artifact hash. Development, validation and blind sets; the blind set is touched once. Ground truth must not rest on the defect's author alone. Record model and version, prompt hash, seeds, verdicts and cost; **never** store hidden reasoning. Analysis uses a clustered bootstrap or a hierarchical model. Primary metrics: joint miss, conditional miss, incremental recall, false positives, evidence overlap, dependence on root cause. The study must be able to report "no meaningful improvement" and publish it.

Run: `pip install -r requirements.txt && python power_sim.py`
