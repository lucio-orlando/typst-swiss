#import "../../lib.typ": *
// equations-list: the equations with a label; with the default
// equation-numbering "all" every equation is numbered, but only the
// labelled ones are listed.
#show: report.with(title: "Equations", title-page: false, toc: false, equations-list: true,
  tokens: (lang: "fr"))
= Équations
$ a^2 + b^2 = c^2 $
$ E = m c^2 $ <eq-energy>
$ F = m a $ <eq-force>
Voir @eq-energy.
