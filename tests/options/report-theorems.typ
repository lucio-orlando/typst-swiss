// modes: one-sided two-sided
// Study blocks in a report: the numbers hang in the margin column, each
// kind counts on its own, in German.
#import "../../lib.typ": *
#show: report.with(title: "Sätze", title-page: false, toc: false, theorem-counter: "separate",
  tokens: (lang: "de"), two-sided: sys.inputs.at("swiss-mode", default: "") == "two-sided")
= Grundlagen
#definition[Eine Familie heisst linear unabhängig, wenn #lorem(12)] <def>
#theorem(title: "Pythagoras")[Im rechtwinkligen Dreieck gilt $a^2 + b^2 = c^2$.] <pyth>
#proof[#lorem(30)]
#theorem[#lorem(15)]
#lemma[#lorem(12)]
Nach @pyth und @def gilt #lorem(20)
