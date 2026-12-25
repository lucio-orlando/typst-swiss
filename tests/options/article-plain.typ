// Article in two columns with only a title: no authors, date, abstract or
// keywords; the text starts under the title. A figure across both columns
// at the top of the second page, a table caption above its table.
#import "../../lib.typ": *
#show: article.with(title: "Short note", date: none, columns: 2, header: none)
= One
#lorem(150)
#figure(table(columns: 2, [A], [B], [1], [2]), caption: [A table in a column.])
= Two
#lorem(300)
#figure(placement: top, scope: "parent", placeholder(height: 40mm)[Across both columns],
  caption: [A figure across both columns.])
#lorem(200)
