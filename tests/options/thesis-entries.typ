#import "../../lib.typ": *
// Abbreviations and the glossary share one mechanism: label rows on the
// page grid, sorted without regard to case and accents, linked from
// abbr() and term() in the text. The symbols as a table on the grid.
// modes: one-sided two-sided hang-0
#let mode = sys.inputs.at("swiss-mode", default: "one-sided")
#let mode-args = (two-sided: mode == "two-sided", hang: if mode == "hang-0" { 0 } else { 4 })
#show: thesis.with(..mode-args, title: "Entries", authors: "Max Muster", declaration: none, toc: false,
  abbreviations: (UI: "User Interface", CSS: "Cascading Style Sheets"),
  symbols: (
    (symbol: $v$, unit: [m/s], meaning: [Speed]),
    (symbol: $F_"max"$, unit: [N], meaning: [Largest force on the beam]),
    (symbol: $phi$, meaning: [Relative humidity, without a unit]),
  ),
  glossary: (
    "Grid": [The columns and lines that place everything on a page.],
    "baseline grid": [Lines one unit apart on which the body text sits, so lines of text line up across columns and pages.],
    "Überlauf": [Text that does not fit its box.],
  ),
)
= Terms
The #abbr("UI") follows a #term("Grid"); text sits on the #term("baseline grid"),
and #term("Grid")[grids] keep their #term("Überlauf") small. A second #abbr("UI").
