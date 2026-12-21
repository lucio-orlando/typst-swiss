// swiss:summary — two-column exam summary
#import "@local/swiss:0.1.0": *

#show: summary.with(
  title: "Subject",
  subtitle: "Module / exam",
  author: "First Last",
  date: auto,
  columns: 2,
  numbering: "1.1",
  // flipped: true, columns: 3,
  // column-rule: true,   // hair rule between the columns
  // column-break: true,  // every = heading starts a new column
  // toc: true,
)

= Topic

Text, $f(x) = x^2$, lists:

- Point
- Point

#callout(title: "Remember")[An important sentence.]
