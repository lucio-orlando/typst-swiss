#import "../../lib.typ": *
// Lists only for what the thesis has: tables but no figures, so the
// list of tables opens the page and there is no empty list of figures.
#show: thesis.with(title: "Lists", authors: "Max Muster", toc: false,
  figures-list: true, tables-list: true, declaration: none)
= Chapter
#lorem(30)
#figure(table(columns: 2, [A], [B], [1], [2]), caption: [A table.])
