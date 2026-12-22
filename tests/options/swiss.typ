#import "../../lib.typ": *
#show: swiss.with(title: "Options", subtitle: "Free document", authors: "Max Muster", date: datetime(year: 2026, month: 1, day: 1),
  paper: "a5", landscape: true, columns: 2, numbering: "1.1", heading-style: "accent",
  header: auto, page-numbers: "1", show-grid: true, accent: rgb("#0050b4"))
= One
#lorem(200)
== Two
#label-row[Label][#lorem(10)]
= Three
#lorem(200)
