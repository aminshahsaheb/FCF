#!/usr/bin/env python3
"""
E2 power simulation for the FCF project (baseline v0.4).

Changes from v0.3 after an independent re-run by GPT:
  1. Directional hypothesis -> one-sided test at alpha = 0.05 (v0.3 used two-sided p < 0.05
     together with mean > 0, an effective one-sided level of 0.025).
  2. Family difficulty is now a Beta-distributed per-family miss probability with mean P,
     so the marginal miss rate stays at P in the clustered case (v0.3 used a log-normal
     multiplier plus clipping, which drifted the marginals to about 0.28-0.29).
  3. Independent-groups, clustered analysis uses Welch's t-test (Welch-Satterthwaite d.f.).
  4. Output reports the number of independent families next to the number of defects.

Question: how many seeded defects are needed to detect that a SAME-FAMILY reviewer pair
shares more common-cause misses than a CROSS-FAMILY pair?

Model (beta-factor style, marginals matched):
  reviewers A (author family), B (same family as A), C (other family).
  Every reviewer misses a defect with marginal probability p.
  miss_A = I_A | S_AB | S_AC
  miss_B = I_B | S_AB
  miss_C = I_C | S_AC
  S_AB ~ Bernoulli(beta_s * p)   common cause shared by the same-family pair
  S_AC ~ Bernoulli(beta_c * p)   common cause shared by the cross-family pair
  I_*  independent causes, solved so that every marginal miss rate equals p exactly
       (before difficulty heterogeneity).

Defect families:
  Defects come in clusters of size m (e.g. one mutation family). Each family has its own miss
  probability p_f ~ Beta(KAPPA*P, KAPPA*(1-P)); inside a family the causes above are derived
  from p_f, so defects in one family are not independent observations, while every
  reviewer's overall marginal miss rate stays exactly P.

Tests:
  paired   : same defects for both pairs. z_i = missA_i * (missB_i - missC_i).
             H0: E[z]=0.  One-sample t-test over defects (m=1) or over family means (m>1).
  indep    : independent-groups design. Pair (A,B) on one set of n defects, pair (A,C) on a
             different set of n defects. m=1: two-proportion z-test on joint-miss rates;
             m>1: Welch t-test on family means.  Both tests are one-sided, alpha = 0.05.

Run:  python3 power_sim.py   (about a minute)
All numbers are approximations of a simplified model, not predictions about real LLMs.
"""
import warnings

import numpy as np
from scipy import stats

warnings.filterwarnings("ignore", category=RuntimeWarning)  # near-constant samples in tiny cells
RNG = np.random.default_rng(20261218)
P = 0.30            # marginal miss probability per reviewer
ALPHA = 0.05        # one-sided
REPS = 3000


KAPPA = 6.0         # Beta concentration for family difficulty (ICC of a miss indicator ~ 1/(KAPPA+1))


def draw(reps, n, m, beta_s, beta_c, rng):
    """Miss indicators (reps, n) for A, B, C. Defects are grouped in families of m.

    Each family f has a miss probability p_f ~ Beta(KAPPA*P, KAPPA*(1-P)) (mean exactly P).
    Inside a family the beta-factor causes are derived from p_f, so every reviewer's marginal
    miss probability equals p_f and the overall marginal equals P.
    """
    fam = n // m
    if m > 1:
        pf = rng.beta(KAPPA * P, KAPPA * (1 - P), size=(reps, fam))
        pf = np.repeat(pf, m, axis=1)
    else:
        pf = np.full((reps, n), P)
    s_ab, s_ac = beta_s * pf, beta_c * pf
    q_a = 1 - (1 - pf) / ((1 - s_ab) * (1 - s_ac))
    q_b = 1 - (1 - pf) / (1 - s_ab)
    q_c = 1 - (1 - pf) / (1 - s_ac)
    def bern(prob):
        return rng.random((reps, n)) < prob
    sab, sac = bern(s_ab), bern(s_ac)
    ia, ib, ic = bern(q_a), bern(q_b), bern(q_c)
    return ia | sab | sac, ib | sab, ic | sac


def power_paired(n, m, beta_s, beta_c, reps=REPS):
    """Paired design: the same defects for both pairs. One-sided H1: same-family excess > cross-family."""
    a, b, c = draw(reps, n, m, beta_s, beta_c, RNG)
    z = a * (b.astype(int) - c.astype(int))              # (reps, n)
    if m > 1:
        z = z.reshape(reps, n // m, m).mean(axis=2)       # family means (cluster-robust)
    res = stats.ttest_1samp(z, 0.0, axis=1, alternative="greater")
    return float(np.mean(np.nan_to_num(res.pvalue, nan=1.0) < ALPHA))


def power_indep(n, m, beta_s, beta_c, reps=REPS):
    """Independent-groups design (pair AB on one defect set, pair AC on another). One-sided.
    m=1: two-proportion z-test.  m>1: Welch t-test on family means (Welch-Satterthwaite d.f.)."""
    a1, b1, _ = draw(reps, n, m, beta_s, beta_c, RNG)
    a2, _, c2 = draw(reps, n, m, beta_s, beta_c, RNG)
    x1, x2 = (a1 & b1).astype(float), (a2 & c2).astype(float)
    if m > 1:
        x1 = x1.reshape(reps, n // m, m).mean(axis=2)
        x2 = x2.reshape(reps, n // m, m).mean(axis=2)
        res = stats.ttest_ind(x1, x2, axis=1, equal_var=False, alternative="greater")
        return float(np.mean(np.nan_to_num(res.pvalue, nan=1.0) < ALPHA))
    j1, j2 = x1.mean(axis=1), x2.mean(axis=1)
    pool = (j1 + j2) / 2
    se = np.sqrt(2 * pool * (1 - pool) / n)
    with np.errstate(divide="ignore", invalid="ignore"):
        zz = (j1 - j2) / se
    return float(np.mean(stats.norm.sf(np.nan_to_num(zz)) < ALPHA))


def joint_rates(beta_s, beta_c, n=200000):
    a, b, c = draw(1, n, 1, beta_s, beta_c, RNG)
    return float((a & b).mean()), float((a & c).mean())


if __name__ == "__main__":
    scenarios = [("large gap  (beta 0.5 vs 0.1)", 0.5, 0.1),
                 ("medium gap (beta 0.4 vs 0.15)", 0.4, 0.15),
                 ("small gap  (beta 0.3 vs 0.2)", 0.3, 0.2)]
    sizes = [80, 160, 320, 640]
    M = 10
    # sanity 1: marginal miss rates must equal P also in the clustered case
    a, b, c = draw(400, 640, M, 0.5, 0.1, RNG)
    print("marginal miss rates (clustered, m=10): A=%.3f B=%.3f C=%.3f (target %.2f)" % (
        a.mean(), b.mean(), c.mean(), P))
    # sanity 2: size of every test under the null (beta equal), one-sided alpha = 0.05
    print("null rejection rate at n=320 (should be about %.2f): paired m=1 %.3f | paired m=10 %.3f | "
          "indep m=1 %.3f | indep m=10 %.3f\n" % (ALPHA, power_paired(320, 1, 0.3, 0.3),
          power_paired(320, M, 0.3, 0.3), power_indep(320, 1, 0.3, 0.3), power_indep(320, M, 0.3, 0.3)))
    print(f"p={P}  one-sided alpha={ALPHA}  reps={REPS}  family size m={M}  Beta kappa={KAPPA}\n")
    for name, bs, bc in scenarios:
        jab, jac = joint_rates(bs, bc)
        print(f"{name}: true joint-miss  same-family={jab:.3f}  cross-family={jac:.3f}")
        print(f"  {'defects':>7} {'families':>8} | {'paired m=1':>10} {'paired m=10':>11} | {'indep m=1':>9} {'indep m=10':>10}")
        for n in sizes:
            print(f"  {n:>7} {n // M:>8} | {power_paired(n,1,bs,bc):>10.2f} {power_paired(n,M,bs,bc):>11.2f} | "
                  f"{power_indep(n,1,bs,bc):>9.2f} {power_indep(n,M,bs,bc):>10.2f}")
        print()
