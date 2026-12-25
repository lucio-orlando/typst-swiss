// swiss:blank — free document: Swiss grid and type, you build the layout
#import "@local/swiss:0.10.0": *

#show: swiss.with(
  title: "Title of the document",
  subtitle: "What it is about, in one line",
  authors: "First Last",
  date: auto,
  // show-grid: true,          // draw the 12 columns and the 4 mm baseline grid
  // paper: "a5", landscape: true,
  // columns: 2,               // text in columns (2, 3, 4 or 6 fit the grid)
  // numbering: "1.1",         // numbered headings
  // heading-style: "accent",  // "rule" | "accent" | "plain"
  // header: auto,             // title in a header from page 2
  // header: (left: logo, right: [Text]), // or your own: left, middle, right
  // footer: none,             // or (left: [Text], right: page-number)
  // logo: path("logo.svg"),   // for `logo` in a header or footer
  // head: false,              // no title block, start with an empty page
  // accent: rgb("#0050b4"),
  // tokens: (size: (body: 10pt)),
)

// Everything below is an example: delete it and build your own layout.
// Every cell of span-row is (columns, content); the columns add up to 12.

= Section

#span-row(
  (8, lorem(40)),
  (4, muted[A note in the right four columns, small and grey.]),
)

#label-row[Label][Content in columns 4–12, the label in columns 1–3.]
#label-row[Another][#lorem(18)]

#vu(1)
#span-row(
  (4, stat("48", [a key figure])),
  (4, stat("12", [another one])),
  (4, stat("3", [and a third])),
)

= Second section

#callout(title: "Note")[A highlighted box with an accent bar.]

#table(
  columns: (1fr, 1fr, 1fr),
  [Item], [Value], [Comment],
  [First], [12], [#lorem(4)],
  [Second], [7], [#lorem(3)],
)
