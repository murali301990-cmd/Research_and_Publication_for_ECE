"""
Mathematic World — Pi (pi) Convergence Verification Suite (RevA)
Verifies Monte Carlo, Buffon's Needle, Leibniz, Nilakantha, Machin, and Ramanujan series.
"""

import math
import random
import unittest


def pi_monte_carlo(n: int, seed: int = 42) -> float:
    rng = random.Random(seed)
    inside = sum(1 for _ in range(n) if (rng.random() ** 2 + rng.random() ** 2) <= 1.0)
    return 4.0 * inside / n


def pi_buffon(n: int, length_ratio: float = 0.8, seed: int = 42) -> float:
    rng = random.Random(seed)
    cross = 0
    for _ in range(n):
        y = rng.random() * 0.5
        theta = rng.random() * (math.pi / 2.0)
        if y <= 0.5 * length_ratio * math.sin(theta):
            cross += 1
    return (2.0 * length_ratio * n) / max(1, cross)


def pi_leibniz(terms: int) -> float:
    return 4.0 * sum((1.0 if k % 2 == 0 else -1.0) / (2 * k + 1) for k in range(terms))


def pi_nilakantha(terms: int) -> float:
    s = 3.0
    for k in range(1, terms + 1):
        d = 2 * k
        s += ((1.0 if k % 2 == 1 else -1.0) * 4.0) / (d * (d + 1) * (d + 2))
    return s


def pi_machin(terms: int = 12) -> float:
    def atan_s(x: float) -> float:
        return sum(((1.0 if k % 2 == 0 else -1.0) * (x ** (2 * k + 1))) / (2 * k + 1) for k in range(terms))
    return 4.0 * (4.0 * atan_s(1.0 / 5.0) - atan_s(1.0 / 239.0))


def pi_ramanujan(terms: int = 3) -> float:
    c = (2.0 * math.sqrt(2.0)) / 9801.0
    s = 0.0
    for k in range(terms):
        s += (math.factorial(4 * k) * (1103 + 26390 * k)) / ((math.factorial(k) ** 4) * (396 ** (4 * k)))
    return 1.0 / (c * s)


class TestPiConvergence(unittest.TestCase):
    def test_monte_carlo_and_buffon(self):
        self.assertAlmostEqual(pi_monte_carlo(20000), math.pi, delta=0.04)
        self.assertAlmostEqual(pi_buffon(20000, 0.8), math.pi, delta=0.06)

    def test_leibniz_and_nilakantha(self):
        self.assertAlmostEqual(pi_leibniz(2000), math.pi, delta=0.002)
        self.assertAlmostEqual(pi_nilakantha(100), math.pi, delta=1e-6)

    def test_machin_and_ramanujan(self):
        self.assertAlmostEqual(pi_machin(12), math.pi, places=14)
        self.assertAlmostEqual(pi_ramanujan(2), math.pi, places=14)


if __name__ == "__main__":
    unittest.main(verbosity=2)
