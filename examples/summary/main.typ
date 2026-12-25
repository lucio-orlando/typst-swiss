// Example: exam summary. In your own projects use
//   #import "@local/swiss:0.10.0": *
#import "../../lib.typ": *

#show: summary.with(
  title: "Linear Algebra",
  subtitle: "Summary, module MA-201",
  authors: "Max Muster",
  date: datetime(year: 2026, month: 6, day: 1),
  numbering: "1.1",
)

= Vector spaces

A *vector space* over a field $K$ is a set $V$ with addition and scalar
multiplication that satisfies the usual axioms. #lorem(25)

#definition(title: "Basis")[
  A family $(v_1, dots, v_n)$ is a _basis_ of $V$ if it is linearly
  independent and spans $V$.
] <basis>

== Linear independence

$ sum_(i=1)^n lambda_i v_i = 0 quad => quad lambda_1 = dots = lambda_n = 0 $

#lemma[Every subfamily of an independent family is independent.] <sub>

#proof[A relation $sum lambda_i v_i = 0$ in the subfamily is a relation in
  the whole family, with the other coefficients 0; so every $lambda_i = 0$.]

#example[The unit vectors $e_1, dots, e_n$ are a basis of $K^n$
  (@basis): $sum lambda_i e_i = (lambda_1, dots, lambda_n)$ is 0 only
  when every $lambda_i$ is.]

== Dimension

#theorem(title: "Steinitz")[Any two bases of $V$ have the same number of
  vectors, the _dimension_ $dim V$.] <steinitz>

#lorem(25)

= Linear maps

A map $f: V -> W$ is linear if
$f(lambda x + mu y) = lambda f(x) + mu f(y)$ for all $x, y in V$.

== Kernel and image

#theorem(title: "Rank–nullity")[For a linear map $f: V -> W$ with $dim V < infinity$,
  $ dim V = dim ker f + dim im f. $] <rank>

#proof[Extend a basis $(u_1, dots, u_k)$ of $ker f$ to a basis
  $(u_1, dots, u_k, v_1, dots, v_r)$ of $V$ (@steinitz). The images
  $f(v_1), dots, f(v_r)$ span $im f$ and are independent by @sub, so
  $dim im f = r = dim V - k$.]

#lorem(20)

#figure(
  table(
    columns: (auto, 1fr),
    table.header[Term][Meaning],
    [Kernel], [$ker f = {v in V : f(v) = 0}$],
    [Image], [$im f = {f(v) : v in V}$],
    [Rank], [$"rk" f = dim im f$],
  ),
  caption: [Basic terms],
)

== Matrices

#lorem(45)

=== Determinant

$ det mat(a, b; c, d) = a d - b c $

#lorem(30)

= Eigenvalues

#definition[$lambda in K$ is an _eigenvalue_ of $A$ if $A v = lambda v$ for
  some $v != 0$, an _eigenvector_.]

#callout(title: "Remember")[
  $lambda$ is an eigenvalue of $A$ if and only if $det(A - lambda I) = 0$:
  by @rank, $A - lambda I$ has a kernel exactly when it is not invertible.
]

#lorem(40)

== Diagonalisation

#lorem(50)

```python
import numpy as np
w, v = np.linalg.eig(A)   # eigenvalues, eigenvectors
```

#lorem(70)

= Inner products

#lorem(80)

== Gram-Schmidt

#theorem[Every finite-dimensional inner product space has an orthonormal
  basis.]

#proof[Apply Gram-Schmidt to any basis: $w_k = v_k - sum_(i<k) chevron.l v_k, e_i chevron.r e_i$,
  then $e_k = w_k \/ norm(w_k)$; no $w_k$ is 0, as the $v_k$ are
  independent.]

#lorem(30)

#lorem(90)
