#import "../../lib.typ": *
// figures-list without figures: no list, no page for it.
#show: report.with(title: "Lists", authors: "Max Muster", toc: false, title-page: false,
  figures-list: true, tables-list: true)
= Chapter
#lorem(30)
#figure(table(columns: 2, [A], [B], [1], [2]), caption: [A table.])
