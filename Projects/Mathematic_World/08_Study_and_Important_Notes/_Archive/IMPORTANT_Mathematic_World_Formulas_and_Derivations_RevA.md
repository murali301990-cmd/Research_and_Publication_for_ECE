# Mathematic World — Core Formulas & Derivations (`RevA`)

> Reference companion to the interactive sandboxes in `09_Interactive_Sandboxes/` and verification scripts in `02_Simulations_and_Calculations/`.

---

## 1. Linear Algebra & State-Space
For a $2\times 2$ real matrix $A = \begin{bmatrix} a & b \\ c & d \end{bmatrix}$:
- **Trace & Determinant**: $\operatorname{tr}(A) = a + d$, $\det(A) = ad - bc$ (signed area scaling factor).
- **Characteristic Polynomial**: $\lambda^2 - \operatorname{tr}(A)\lambda + \det(A) = 0$, giving eigenvalues
  $$\lambda_{1,2} = \frac{\operatorname{tr}(A) \pm \sqrt{\operatorname{tr}(A)^2 - 4\det(A)}}{2}.$$
- **Singular Value Decomposition (SVD)**: $A = U\Sigma V^T$, where $\sigma_i = \sqrt{\lambda_i(A^T A)}$ are the semi-axes of the image of the unit circle $\{Ax : \|x\|_2 = 1\}$.
- **State-Space Stability ($\dot{x} = Ax$)**:
  - Asymptotically stable iff $\operatorname{Re}(\lambda_i) < 0$ for all $i$ (for $2\times 2$: $\operatorname{tr}(A) < 0$ and $\det(A) > 0$).

---

## 2. Calculus, ODEs & Numerical Integration
For a first-order autonomous system $\dot{\mathbf{x}} = \mathbf{f}(\mathbf{x})$ with step size $h$:
- **Classical RK4**:
  $$\mathbf{k}_1 = \mathbf{f}(\mathbf{x}_n),\quad \mathbf{k}_2 = \mathbf{f}\!\left(\mathbf{x}_n + \frac{h}{2}\mathbf{k}_1\right),\quad \mathbf{k}_3 = \mathbf{f}\!\left(\mathbf{x}_n + \frac{h}{2}\mathbf{k}_2\right),\quad \mathbf{k}_4 = \mathbf{f}(\mathbf{x}_n + h\mathbf{k}_3)$$
  $$\mathbf{x}_{n+1} = \mathbf{x}_n + \frac{h}{6}(\mathbf{k}_1 + 2\mathbf{k}_2 + 2\mathbf{k}_3 + \mathbf{k}_4).$$
- **Van der Pol Oscillator**: $\ddot{x} - \mu(1 - x^2)\dot{x} + x = 0 \implies \dot{x}_1 = x_2,\; \dot{x}_2 = \mu(1-x_1^2)x_2 - x_1$.
- **1D Heat Equation (FTCS)**: $u_t = \alpha u_{xx}$, stable for $r = \frac{\alpha \Delta t}{\Delta x^2} \le \frac{1}{2}$.

---

## 3. Transforms & Signal Math
- **Fourier Series** (period $T$, $\omega_0 = 2\pi/T$):
  $$x(t) = a_0 + \sum_{n=1}^{\infty} \left[a_n \cos(n\omega_0 t) + b_n \sin(n\omega_0 t)\right].$$
- **Continuous-Time Transfer Function** ($s$-plane):
  $$H(s) = K \frac{\prod_{m}(s - z_m)}{\prod_{k}(s - p_k)}, \quad H(j\omega) = |H(j\omega)| e^{j\angle H(j\omega)}.$$
  BIBO stability requires all poles $p_k$ in the open left-half plane ($\operatorname{Re}(p_k) < 0$).
- **Discrete-Time Transfer Function** ($z$-plane):
  BIBO stability requires all poles inside the unit circle ($|p_k| < 1$).

---

## 4. Probability, Statistics & Stochastic Processes
- **Gaussian PDF**: $f(x) = \frac{1}{\sigma\sqrt{2\pi}} \exp\!\left(-\frac{(x-\mu)^2}{2\sigma^2}\right)$.
- **Central Limit Theorem**: For i.i.d. $X_1,\dots,X_n$ with mean $\mu$ and variance $\sigma^2 < \infty$,
  $$\frac{\bar{X}_n - \mu}{\sigma/\sqrt{n}} \xrightarrow{d} \mathcal{N}(0, 1).$$
- **Wiener Process (Brownian Motion)**: $W_0 = 0$, independent increments $W_{t+\Delta t} - W_t \sim \mathcal{N}(0, \Delta t)$, simulated via $W_{k+1} = W_k + \sqrt{\Delta t}\,Z_k$ with $Z_k \sim \mathcal{N}(0,1)$.

---

## 5. Optimization & Numerical Methods
- **Gradient Descent**: $\mathbf{x}_{k+1} = \mathbf{x}_k - \eta \nabla f(\mathbf{x}_k)$.
- **Adam**:
  $$m_k = \beta_1 m_{k-1} + (1-\beta_1)g_k,\quad v_k = \beta_2 v_{k-1} + (1-\beta_2)g_k^2,$$
  $$\hat{m}_k = \frac{m_k}{1-\beta_1^k},\quad \hat{v}_k = \frac{v_k}{1-\beta_2^k},\quad \mathbf{x}_{k+1} = \mathbf{x}_k - \eta \frac{\hat{m}_k}{\sqrt{\hat{v}_k}+\epsilon}.$$
- **Newton's Method**: $\mathbf{x}_{k+1} = \mathbf{x}_k - [H_f(\mathbf{x}_k)]^{-1}\nabla f(\mathbf{x}_k)$ (quadratic local convergence near a strict local minimum).
