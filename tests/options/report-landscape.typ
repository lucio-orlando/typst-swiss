#import "../../lib.typ": *
// A landscape page for a wide table: margins, margin column, sidenotes,
// running heads and the grid on the longer edge; the text goes on after.
// modes: one-sided two-sided hang-0
#let mode = sys.inputs.at("swiss-mode", default: "one-sided")
#let mode-args = (two-sided: mode == "two-sided", hang: if mode == "hang-0" { 0 } else { 4 })
#show: report.with(..mode-args, title: "Landscape", authors: "Max Muster", title-page: false, toc: false)
= Measurements
Before the wide table.#sidenote[A note on a portrait page.] #lorem(40)
#landscape-page[
  The table needs the long edge.#sidenote[A note on the landscape page.]
  #figure(
    table(columns: 8,
      table.header[Site][Jan][Feb][Mar][Apr][May][Jun][Mean],
      ..range(6).map(i => ([Site #(i + 1)], ..range(7).map(j => [#(10 + i * 3 + j)]))).flatten(),
    ),
    caption: [Mean values per site and month.],
  )
  #span-row((4, [*Columns*]), (8, [Grid rows sit on the page columns of the turned page.]))
]
After the wide table. #lorem(30)
