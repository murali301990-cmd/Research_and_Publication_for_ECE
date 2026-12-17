# $\pi$ (Pi) — Convergence Algorithms, Proofs & ECE Connections (`RevA`)

> **Study Level:** Advanced • Structured 6-Part Reference (`All-Domain Study Tutor`)

---

## 1. Goal
Compare four fundamentally different families of algorithms for computing $\pi \approx 3.141592653589793\dots$, spanning stochastic $O(N^{-1/2})$ sampling, geometric probability, $O(N^{-1}) / O(N^{-3})$ alternating series, and exponentially convergent $\arctan$ / modular-form series.

---

## 2. Assumptions & Definitions
- Exact reference: $\pi = 4\arctan(1) = \int_{-1}^{1} \frac{dx}{\sqrt{1 - x^2}}$.
- Convergence order: an estimator $\hat{\pi}_N$ has algebraic rate $O(N^{-p})$ if $|\hat{\pi}_N - \pi| \le C N^{-p}$, and exponential (geometric) rate if $|\hat{\pi}_k - \pi| \le C r^k$ with $0 < r < 1$.

---

## 3. Step-by-Step Derivations

### A. Monte Carlo Unit Quarter-Circle
1. Sample $(X_i, Y_i) \stackrel{\text{i.i.d.}}{\sim} \text{Uniform}([0,1]^2)$ and define $Z_i = \mathbf{1}\{X_i^2 + Y_i^2 \le 1\} \sim \text{Bernoulli}(p)$ with $p = \pi/4$.
2. The estimator $\hat{\pi}_N = 4 \bar{Z}_N$ is unbiased: $\mathbb{E}[\hat{\pi}_N] = 4p = \pi$.
3. Variance: $\operatorname{Var}(\hat{\pi}_N) = 16 \frac{p(1-p)}{N} = \frac{\pi(4-\pi)}{N} \approx \frac{2.6967}{N}$, so standard error $\sigma_N \approx \frac{1.642}{\sqrt{N}}$.

### B. Buffon's Needle
1. Drop a needle of length $L \le d$ onto parallel lines spaced $d$ apart. Let $Y \sim \text{Uniform}[0, d/2]$ be the center distance to the nearest line and $\Theta \sim \text{Uniform}[0, \pi/2]$ be the acute angle.
2. Crossing occurs iff $Y \le \frac{L}{2}\sin\Theta$:
   $$P(\text{cross}) = \frac{2}{\pi} \int_0^{\pi/2} \frac{(L/2)\sin\theta}{d/2}\,d\theta = \frac{2L}{\pi d} \implies \hat{\pi} = \frac{2LN}{N_{\text{cross}} d}.$$

### C. Leibniz & Nilakantha Alternating Series
- **Leibniz** (from $\arctan(1) = \int_0^1 \frac{dt}{1+t^2}$): $\frac{\pi}{4} = \sum_{k=0}^{\infty} \frac{(-1)^k}{2k+1}$, error bounded by the first omitted term $\frac{4}{2N+1} = O(N^{-1})$.
- **Nilakantha** (accelerated telescoping transformation):
  $$\pi = 3 + \sum_{k=1}^{\infty} \frac{(-1)^{k+1}\,4}{2k(2k+1)(2k+2)} = O(N^{-3}).$$

### D. Machin's Formula & Ramanujan's Modular Series
- **Machin (1706)** via complex argument addition:
  $$(5 + i)^4 = (239 + i)(2 + 2i) \implies 4\arctan\!\left(\frac{1}{5}\right) - \arctan\!\left(\frac{1}{239}\right) = \frac{\pi}{4}.$$
  Because $(1/5)^2 = 1/25$, each term adds $\approx \log_{10}(25) \approx 1.40$ decimal digits.
- **Ramanujan (1914)**:
  $$\frac{1}{\pi} = \frac{2\sqrt{2}}{9801}\sum_{k=0}^{\infty} \frac{(4k)!(1103 + 26390k)}{(k!)^4\,396^{4k}},$$
  adding $\approx 8$ decimal digits per term.

---

## 4. Verification & ECE Analogies
- **ECE Signal / DSP Connection:** $\pi$ governs DFT/FFT twiddle factors $e^{-j2\pi kn/N}$, Nyquist angular frequency $\omega = 2\pi f$, and Gibbs phenomenon overshoot ($\frac{1}{\pi}\int_0^\pi \frac{\sin t}{t}dt - \frac{1}{2} \approx 8.95\%$).
- Run `python Projects/Mathematic_World/02_Simulations_and_Calculations/Python/Mathematic_World_Pi_Verification_RevA.py` to verify all algorithms against `math.pi`.

---

## 5. Key Takeaway
Monte Carlo and Buffon's Needle trade simplicity for slow $O(N^{-1/2})$ variance decay, whereas complex-plane $\arctan$ identities (Machin) and modular hypergeometric series (Ramanujan) achieve exponential convergence.
