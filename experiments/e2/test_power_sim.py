"""Sanity tests for the E2 power simulation (fast; run in CI)."""
import numpy as np
import power_sim as ps


def test_clustered_marginals_stay_at_target():
    rng = np.random.default_rng(1)
    a, b, c = ps.draw(300, 640, 10, 0.5, 0.1, rng)
    for x in (a, b, c):
        assert abs(x.mean() - ps.P) < 0.01


def test_tests_have_nominal_size_under_the_null():
    for m in (1, 10):
        rate = ps.power_paired(160, m, 0.3, 0.3, reps=1500)
        assert 0.02 < rate < 0.09, (m, rate)
    assert 0.02 < ps.power_indep(160, 1, 0.3, 0.3, reps=1500) < 0.09


def test_power_grows_with_sample_size_and_shrinks_with_clustering():
    small = ps.power_paired(80, 1, 0.5, 0.1, reps=800)
    large = ps.power_paired(320, 1, 0.5, 0.1, reps=800)
    clustered = ps.power_paired(320, 10, 0.5, 0.1, reps=800)
    assert small < large
    assert clustered < large


def test_clustered_independent_groups_test_has_nominal_size():
    assert 0.02 < ps.power_indep(160, 10, 0.3, 0.3, reps=1500) < 0.09
