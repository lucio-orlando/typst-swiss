#import "../../lib.typ": *
// Grid rows in the text column of a two-sided thesis: on the right-hand
// and the left-hand page the cells start and end on page-grid columns.
// Inside a callout (off the grid) they keep the twelve equal tracks.
#show: thesis.with(title: "Grid rows", authors: "Max Muster", toc: false, declaration: none,
  two-sided: true)
= Rows
#label-row[Label][A label row, three twelfths and nine.]
#meta-list(("City", [Zurich]), ("Year", [2026]))
#timeline(("2025", [Start]), ("2026", [End]))
#steps([First], [Second])
#columns-from(4)[From the fourth twelfth on.]
#span-row((6, [Half]), (6, [Half]))
#callout[#label-row[Inside][A callout: the tracks of its own width.]]
#pagebreak()
#label-row[Label][The same rows on the left-hand page.]
#timeline(("2025", [Start]), ("2026", [End]))
#span-row((4, [Third]), (4, [Third]), (4, [Third]))
