# Laplace Transform Reference (seed formula sheet)

## Definition
Definition: the unilateral Laplace transform of a causal signal $f(t)$ is

$$F(s) = \mathcal{L}\{f(t)\} = \int_{0^-}^{\infty} f(t)\, e^{-st}\, dt$$

and it exists for $\operatorname{Re}(s) > \sigma_0$ (the region of convergence).

## Common transform pairs
| $f(t)$, $t \ge 0$ | $F(s)$ |
|---|---|
| $\delta(t)$ | $1$ |
| $u(t)$ | $\frac{1}{s}$ |
| $t$ | $\frac{1}{s^2}$ |
| $t^n$ | $\frac{n!}{s^{n+1}}$ |
| $e^{-at}$ | $\frac{1}{s+a}$ |
| $\sin(\omega t)$ | $\frac{\omega}{s^2+\omega^2}$ |
| $\cos(\omega t)$ | $\frac{s}{s^2+\omega^2}$ |
| $e^{-at}\sin(\omega t)$ | $\frac{\omega}{(s+a)^2+\omega^2}$ |

## Properties
Linearity: $\mathcal{L}\{a f(t) + b g(t)\} = a F(s) + b G(s)$.

Time differentiation:
$$\mathcal{L}\{f'(t)\} = sF(s) - f(0^-), \qquad \mathcal{L}\{f''(t)\} = s^2F(s) - s f(0^-) - f'(0^-)$$

Time shift: $\mathcal{L}\{f(t-T)u(t-T)\} = e^{-sT}F(s)$.

Convolution: $\mathcal{L}\{(f*g)(t)\} = F(s)G(s)$.

## Initial and final value theorems
Theorem (Initial value): $f(0^+) = \lim_{s\to\infty} sF(s)$.

Theorem (Final value): if all poles of $sF(s)$ lie in the open left half-plane, then
$$\lim_{t\to\infty} f(t) = \lim_{s\to 0} sF(s).$$
Example: for a unit step into $G(s) = \frac{K}{\tau s + 1}$, the output is $Y(s) = \frac{K}{s(\tau s+1)}$, so the final value is $\lim_{s\to0} s\,Y(s) = K$.
