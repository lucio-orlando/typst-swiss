#import "../../lib.typ": *
// Subfigures on the grid columns, a source line, chapter numbering
// (figure-numbering: "chapter") with references, the appendix as A.1.
#show: report.with(title: "Figures", title-page: false, toc: false, figure-numbering: "chapter",
  figures-list: true, tables-list: true)
#let pic(h) = rect(width: 100%, height: h, fill: luma(90%), stroke: none)
= Results
#subfigures(caption: [Two views of the same hall.],
  subfigure(pic(3cm), caption: [Before], label: <fig-before>),
  subfigure(pic(3cm), caption: [After the renovation, from the north side.]),
) <fig-views>
#figure(caption: [Visitors per year.])[
  #table(columns: 2, [Year], [Visitors], [2024], [12,500], [2025], [14,250])
  #source[Federal Statistical Office]
] <tab-visitors>
See @fig-views, @fig-before and @tab-visitors.
= Discussion
#figure(pic(2cm), caption: [A wide hall.]) <fig-wide>
#subfigures(caption: [Uneven columns.], columns: (5, 3),
  subfigure(pic(2cm), caption: [Plan]), subfigure(pic(2cm), caption: [Detail]))
See @fig-wide.
#show: appendix
= Data
#figure(pic(2cm), caption: [Raw data.]) <fig-raw>
See @fig-raw.
