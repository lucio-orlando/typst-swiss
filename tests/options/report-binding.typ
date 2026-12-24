#import "../../lib.typ": *
// binding-offset adds 8mm to the inner margin of every page, the title
// page included; the 12 columns share what is left. Only two-sided (a
// one-sided document stops the build, see tests/cli.sh), with and
// without the margin column.
// modes: two-sided two-sided-hang-0
#let mode = sys.inputs.at("swiss-mode", default: "two-sided")
#show: report.with(two-sided: true, hang: if mode == "two-sided-hang-0" { 0 } else { 4 }, binding-offset: 8mm, title: "Binding", authors: "Max Muster", subtitle: "With a binding offset")
= Binding
Text on a right-hand page.#sidenote[A note on the outside.] #lorem(60)
#pagebreak()
Text on a left-hand page.#sidenote[A note on the outside.] #lorem(60)
#span-row((4, [*Label*]), (8, [Grid rows sit on the columns of the narrower grid.]))
