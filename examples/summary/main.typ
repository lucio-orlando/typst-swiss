// Example: exam summary. In your own projects use
//   #import "@local/swiss:0.6.0": *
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

#callout(title: "Definition: basis")[
  A family $(v_1, dots, v_n)$ is a _basis_ of $V$ if it is linearly
  independent and spans $V$.
]

== Linear independence

$ sum_(i=1)^n lambda_i v_i = 0 quad => quad lambda_1 = dots = lambda_n = 0 $

- Every subfamily of an independent family is independent.
- #lorem(10)
- #lorem(8)

== Dimension

#lorem(40)

= Linear maps

A map $f: V -> W$ is linear if
$f(lambda x + mu y) = lambda f(x) + mu f(y)$ for all $x, y in V$.

== Kernel and image

$ dim V = dim ker f + dim im f $

#lorem(35)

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

#callout(title: "Remember")[
  $lambda$ is an eigenvalue of $A$ if and only if $det(A - lambda I) = 0$.
]

#lorem(60)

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

#lorem(60)

#lorem(90)
