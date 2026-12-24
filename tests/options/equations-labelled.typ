#import "../../lib.typ": *
// equation-numbering: "labelled": only the equations with a label get a
// number, counted 1, 2; references point to them.
#show: report.with(title: "Equations", toc: false, title-page: false, equation-numbering: "labelled")
= Equations
An equation without a label:
$ a^2 + b^2 = c^2 $
One with a label:
$ E = m c^2 $ <eq-energy>
Another without:
$ x = (-b plus.minus sqrt(b^2 - 4 a c)) / (2 a) $
And a second labelled one:
$ F = m a $ <eq-force>
See @eq-energy and @eq-force.
