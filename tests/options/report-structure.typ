#import "../../lib.typ": *
// Structure: a mini-toc under each numbered chapter with sections (left
// out in a chapter without any, and under unnumbered headings); each
// chapter on a new page (chapter-pagebreak).
// modes: one-sided two-sided hang-0
#let mode = sys.inputs.at("swiss-mode", default: "one-sided")
#let mode-args = (two-sided: mode == "two-sided", hang: if mode == "hang-0" { 0 } else { 4 })
#show: report.with(..mode-args, title: "Structure", authors: "Max Muster", title-page: false, mini-toc: true,
  chapter-pagebreak: true)
= Grid
#lorem(30)
== Columns
#lorem(40)
== Gutters and margins
#lorem(40)
=== A level three heading
#lorem(20)
== Units
#lorem(30)
= Type
A chapter without sections: no mini-toc. #lorem(30)
= Colour
#lorem(20)
== Accent
#lorem(30)
