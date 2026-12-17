# Complex Numbers and Probability (seed formula sheet)

## Euler's formula and phasors
Euler's formula: $e^{j\theta} = \cos\theta + j\sin\theta$.

A sinusoid $v(t) = V_m\cos(\omega t + \phi)$ is represented by the phasor $\mathbf{V} = V_m\angle\phi = V_m e^{j\phi}$. Impedances: $Z_R = R$, $Z_L = j\omega L$, $Z_C = \frac{1}{j\omega C}$.

Magnitude and angle: for $z = x + jy$, $|z| = \sqrt{x^2+y^2}$ and $\angle z = \operatorname{atan2}(y, x)$.

## Probability
Definition: the expected value of a discrete random variable is $\mathbb{E}[X] = \sum_i x_i\, p(x_i)$, and the variance is
$$\operatorname{Var}(X) = \mathbb{E}[X^2] - \left(\mathbb{E}[X]\right)^2.$$

The Gaussian (normal distribution) probability density with mean $\mu$ and variance $\sigma^2$ is
$$f(x) = \frac{1}{\sigma\sqrt{2\pi}}\, e^{-\frac{(x-\mu)^2}{2\sigma^2}}.$$

Example: for independent random variables, $\operatorname{Var}(X+Y) = \operatorname{Var}(X) + \operatorname{Var}(Y)$, which is why uncorrelated noise powers add.
