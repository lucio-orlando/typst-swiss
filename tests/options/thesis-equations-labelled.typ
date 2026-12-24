#import "../../lib.typ": *
// equation-numbering: "labelled" in the thesis, with the list of equations;
// the empty list of tables is left out.
#show: thesis.with(title: "Equations", authors: "Max Muster", toc: false, declaration: none,
  equation-numbering: "labelled", equations-list: true, tables-list: true)
= Chapter
$ a^2 + b^2 = c^2 $
$ E = m c^2 $ <eq-energy>
See @eq-energy.
