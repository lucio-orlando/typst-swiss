// swiss:summary — two-column exam summary
#import "@local/swiss:0.10.0": *

#show: summary.with(
  title: "Subject",
  subtitle: "Module / exam",
  authors: "First Last",
  date: auto,
  columns: 2,
  numbering: "1.1",
  // landscape: true, columns: 3,
  // column-rule: true,   // hair rule between the columns
  // column-break: true,  // every = heading starts a new column
  // toc: true,
)

= Topic

Text, $f(x) = x^2$, lists:

- Point
- Point

#callout(title: "Remember")[An important sentence.]
