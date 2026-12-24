#import "../../lib.typ": *
// The index: terms marked with index() over several pages, grouped by
// letter, sorted without regard to case and accents, in columns of
// whole page columns, after the appendix.
// modes: one-sided two-sided hang-0
#let mode = sys.inputs.at("swiss-mode", default: "one-sided")
#let mode-args = (two-sided: mode == "two-sided", hang: if mode == "hang-0" { 0 } else { 4 })
#let terms = ("Alignment", "Ascender", "Asymmetry", "Baseline grid", "Body text", "Bold",
  "Column", "Contrast", "Cap height", "Descender", "Display size", "Flush left",
  "Grid", "Gutter", "Hairline", "Hierarchy", "Kerning", "Leading", "Margin",
  "Measure", "Module", "Negative space", "Ölfarbe", "Page", "Ragged right", "Rule",
  "Sans-serif", "Spread", "Tracking", "Type size", "Unit", "Weight", "White space", "x-height")
#show: thesis.with(..mode-args, title: "Index", authors: "Max Muster", declaration: none, toc: false, index: true,
  appendix: [= Data
    #index("Grid", "Unit") The appendix also marks terms.])
= First chapter
#for (i, term) in terms.enumerate() { if calc.rem(i, 2) == 0 [#index(term)] }
#index("Grid") #lorem(80)
#pagebreak()
#index("Grid", "grid") #lorem(60)
= Second chapter
#for (i, term) in terms.enumerate() { if calc.rem(i, 3) == 0 [#index(term)] }
#lorem(60)
#pagebreak()
#index("Grid") #for (i, term) in terms.enumerate() { if calc.rem(i, 2) == 1 [#index(term)] }
#lorem(40)
