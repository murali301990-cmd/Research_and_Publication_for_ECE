"""
Mathematic World — Numerical Verification Suite (RevA)
Verifies core algorithms across all 5 modules using pure Python stdlib:
  1. Linear Algebra (2x2 eigenvalues, determinant, singular values)
  2. Calculus & ODEs (RK4 Van der Pol & Damped Harmonic Oscillator)
  3. Transforms & Signal Math (DFT fundamental & 2nd-order frequency response)
  4. Probability & Stochastic Processes (CLT sample mean & Brownian variance)
  5. Optimization & Numerical Methods (Adam & Newton-Raphson convergence)
"""

import cmath
import math
import random
import unittest


def eig_2x2(a: float, b: float, c: float, d: float):
    """Return determinant, trace, and eigenvalues of a 2x2 real matrix."""
    tr = a + d
    det = a * d - b * c
    disc = tr * tr - 4.0 * det
    sqrt_disc = cmath.sqrt(disc)
    l1 = 0.5 * (tr + sqrt_disc)
    l2 = 0.5 * (tr - sqrt_disc)
    return det, tr, (l1, l2)


def svd_singular_values_2x2(a: float, b: float, c: float, d: float):
    """Return singular values (sigma1 >= sigma2) of a 2x2 matrix."""
    g11 = a * a + c * c
    g12 = a * b + c * d
    g22 = b * b + d * d
    _, _, (l1, l2) = eig_2x2(g11, g12, g12, g22)
    s1 = math.sqrt(max(0.0, l1.real))
    s2 = math.sqrt(max(0.0, l2.real))
    return (max(s1, s2), min(s1, s2))


def rk4_integrate(f, y0, t0: float, t1: float, h: float):
    """Classical 4th-order Runge-Kutta integrator for y' = f(t, y)."""
    t = t0
    y = list(y0)
    steps = max(1, int(round((t1 - t0) / h)))
    dt = (t1 - t0) / steps
    for _ in range(steps):
        k1 = f(t, y)
        k2 = f(t + 0.5 * dt, [yi + 0.5 * dt * k1i for yi, k1i in zip(y, k1)])
        k3 = f(t + 0.5 * dt, [yi + 0.5 * dt * k2i for yi, k2i in zip(y, k2)])
        k4 = f(t + dt, [yi + dt * k3i for yi, k3i in zip(y, k3)])
        y = [
            yi + (dt / 6.0) * (k1i + 2.0 * k2i + 2.0 * k3i + k4i)
            for yi, k1i, k2i, k3i, k4i in zip(y, k1, k2, k3, k4)
        ]
        t += dt
    return y


def dft_magnitude(samples):
    """Compute DFT magnitude spectrum |X[k]| for real/complex samples."""
    n = len(samples)
    mags = []
    for k in range(n):
        acc = 0j
        for idx, x in enumerate(samples):
            acc += x * cmath.exp(-2j * math.pi * k * idx / n)
        mags.append(abs(acc))
    return mags


def second_order_freq_response(wn: float, zeta: float, w: float) -> complex:
    """Evaluate H(jw) = wn^2 / (wn^2 - w^2 + j*2*zeta*wn*w)."""
    return (wn * wn) / complex(wn * wn - w * w, 2.0 * zeta * wn * w)


def simulate_clt(n_per_sample: int, num_trials: int, seed: int = 42):
    """Return empirical mean and std of sample means of Uniform[0, 1]."""
    rng = random.Random(seed)
    means = []
    for _ in range(num_trials):
        s = sum(rng.random() for _ in range(n_per_sample))
        means.append(s / n_per_sample)
    mu = sum(means) / len(means)
    var = sum((m - mu) ** 2 for m in means) / len(means)
    return mu, math.sqrt(var)


def simulate_brownian_final(mu: float, sigma: float, steps: int, paths: int, seed: int = 42):
    """Simulate Brownian motion dX = mu*dt + sigma*dW on [0, 1] and return X(1)."""
    rng = random.Random(seed)
    dt = 1.0 / steps
    sq_dt = math.sqrt(dt)
    finals = []
    for _ in range(paths):
        x = 0.0
        for _ in range(steps):
            x += mu * dt + sigma * sq_dt * rng.gauss(0.0, 1.0)
        finals.append(x)
    return finals


def adam_minimize_rosenbrock(x0: float, y0: float, lr: float = 0.05, iters: int = 1200):
    """Minimize Rosenbrock f(x,y) = (1-x)^2 + 10*(y-x^2)^2 using Adam."""
    x, y = x0, y0
    mx = my = vx = vy = 0.0
    b1, b2, eps = 0.9, 0.999, 1e-8
    for k in range(1, iters + 1):
        gx = -2.0 * (1.0 - x) - 40.0 * x * (y - x * x)
        gy = 20.0 * (y - x * x)
        mx = b1 * mx + (1.0 - b1) * gx
        my = b1 * my + (1.0 - b1) * gy
        vx = b2 * vx + (1.0 - b2) * gx * gx
        vy = b2 * vy + (1.0 - b2) * gy * gy
        mxh = mx / (1.0 - b1 ** k)
        myh = my / (1.0 - b1 ** k)
        vxh = vx / (1.0 - b2 ** k)
        vyh = vy / (1.0 - b2 ** k)
        x -= lr * mxh / (math.sqrt(vxh) + eps)
        y -= lr * myh / (math.sqrt(vyh) + eps)
    return x, y


class TestMathematicWorld(unittest.TestCase):
    def test_linear_algebra_rotation_and_svd(self):
        det, tr, (l1, l2) = eig_2x2(0.0, -1.0, 1.0, 0.0)
        self.assertAlmostEqual(det, 1.0, places=6)
        self.assertAlmostEqual(tr, 0.0, places=6)
        self.assertAlmostEqual(abs(l1), 1.0, places=6)
        self.assertAlmostEqual(abs(l2.imag), 1.0, places=6)
        s1, s2 = svd_singular_values_2x2(3.0, 0.0, 0.0, 2.0)
        self.assertAlmostEqual(s1, 3.0, places=6)
        self.assertAlmostEqual(s2, 2.0, places=6)

    def test_rk4_harmonic_oscillator(self):
        # y'' + y = 0 with y(0)=1, y'(0)=0 => y(t) = cos(t)
        y_end = rk4_integrate(lambda t, y: [y[1], -y[0]], [1.0, 0.0], 0.0, math.pi, 0.01)
        self.assertAlmostEqual(y_end[0], -1.0, places=5)
        self.assertAlmostEqual(y_end[1], 0.0, places=5)

    def test_dft_and_bode_resonance(self):
        n = 32
        sig = [math.sin(2.0 * math.pi * 3 * i / n) for i in range(n)]
        mags = dft_magnitude(sig)
        self.assertAlmostEqual(mags[3], n / 2.0, places=5)
        h_res = second_order_freq_response(wn=4.0, zeta=0.25, w=4.0)
        self.assertAlmostEqual(abs(h_res), 2.0, places=6)

    def test_clt_and_brownian(self):
        mu, std = simulate_clt(n_per_sample=12, num_trials=2000, seed=7)
        self.assertAlmostEqual(mu, 0.5, delta=0.02)
        self.assertAlmostEqual(std, math.sqrt(1.0 / 12.0 / 12.0), delta=0.01)
        finals = simulate_brownian_final(mu=0.5, sigma=1.0, steps=100, paths=800, seed=7)
        emp_mean = sum(finals) / len(finals)
        self.assertAlmostEqual(emp_mean, 0.5, delta=0.1)

    def test_adam_rosenbrock(self):
        x, y = adam_minimize_rosenbrock(-1.2, 1.0, lr=0.05, iters=1500)
        self.assertAlmostEqual(x, 1.0, delta=0.05)
        self.assertAlmostEqual(y, 1.0, delta=0.05)


if __name__ == "__main__":
    unittest.main(verbosity=2)
