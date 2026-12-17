# Linear Algebra Reference (seed formula sheet)

## Determinant and inverse of a 2x2 matrix
For $A = \begin{bmatrix} a & b \\ c & d \end{bmatrix}$, the determinant is $\det A = ad - bc$ and, when $\det A \neq 0$,

$$A^{-1} = \frac{1}{ad-bc}\begin{bmatrix} d & -b \\ -c & a \end{bmatrix}$$

## Eigenvalues and eigenvectors
Definition: $\lambda$ is an eigenvalue of $A$ with eigenvector $v \neq 0$ when $Av = \lambda v$. The eigenvalues are the roots of the characteristic polynomial

$$\det(A - \lambda I) = 0.$$

For a 2x2 matrix this becomes $\lambda^2 - \operatorname{tr}(A)\,\lambda + \det A = 0$, so
$$\lambda_{1,2} = \frac{\operatorname{tr}(A) \pm \sqrt{\operatorname{tr}(A)^2 - 4\det A}}{2}.$$

Theorem: the sum of the eigenvalues equals the trace and their product equals the determinant.

## Cayley-Hamilton theorem
Theorem (Cayley-Hamilton): every square matrix satisfies its own characteristic equation. For a 2x2 matrix, $A^2 - \operatorname{tr}(A)A + (\det A) I = 0$.

## Stability link
Example: the state-space system $\dot{x} = Ax$ is asymptotically stable if and only if every eigenvalue of $A$ has a negative real part.
