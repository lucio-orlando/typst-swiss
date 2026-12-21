// screenshots: 1,6,7
// Example: thesis. In your own projects use
//   #import "@local/swiss:0.1.0": *
#import "../../lib.typ": *

#show: thesis.with(
  kind: "Bachelor Thesis",
  title: "Typographic Grids in Responsive Interfaces",
  short-title: "Typographic Grids",
  subtitle: "How a fixed column system survives fluid screen sizes",
  authors: ((name: "Max Muster", id: "21-123-456", email: "max.muster@example.ch"),),
  programme: "BA Visual Communication",
  institution: "Muster University of Applied Sciences",
  department: "School of Design",
  supervisors: ("Prof. Dr. Erika Beispiel",),
  examiners: ("Hans Beispiel, Studio Lorem",),
  place: "Zurich",
  date: datetime(year: 2026, month: 6, day: 12),
  logo: path("logo.svg"),
  abstract: [
    Responsive interfaces seem to contradict the fixed grids of the Swiss
    Style. This thesis shows that a 12-column system with a base unit can
    adapt to fluid widths without losing its order. #lorem(60)
  ],
  abstracts: (de: [#lorem(70)]),
  acknowledgements: [
    I thank Erika Beispiel for her supervision and Hans Beispiel for his
    feedback. #lorem(30)
  ],
  figures-list: true,
  tables-list: true,
  abbreviations: (
    CSS: "Cascading Style Sheets",
    UI: "User Interface",
    WCAG: "Web Content Accessibility Guidelines",
  ),
  bibliography: path("refs.bib"),
  citation-style: "apa",
  appendix: [
    = Survey questionnaire
    #lorem(80)

    = Measurements
    #figure(
      table(
        columns: 4,
        table.header[Width][Columns][Gutter][Line length],
        [360 px], [4], [16 px], [38 ch],
        [768 px], [8], [20 px], [62 ch],
        [1280 px], [12], [24 px], [71 ch],
      ),
      caption: [Grid parameters per breakpoint.],
    )
  ],
)

= Introduction

The grid systems of the Swiss Style were designed for paper: fixed formats,
fixed margins, fixed columns @mueller-brockmann1981. A modern #abbr("UI")
has none of these certainties.#footnote[Footnotes appear as sidenotes in
the margin column, next to the line they belong to.] This thesis asks
whether the principles still hold when the format is fluid.

#lorem(90)

== Research question

How can a #abbr("UI") keep a consistent typographic order across
breakpoints?#sidenote[A sidenote shares its numbering with footnotes.]
#lorem(60)

== Method and structure

#lorem(70)#margin-note[An unnumbered margin note, e.g. for a definition or
a cross-reference.] #lorem(40)

= Background

== The grid as a system

Müller-Brockmann describes the grid as a means of objective, rational
design @mueller-brockmann1981. Ruder adds that typography must serve
legibility above all @ruder1967. #lorem(80)

#figure(
  rect(width: 100%, height: 55mm, fill: luma(232), stroke: none,
    align(center + horizon, text(fill: luma(140))[Figure (placeholder)])),
  caption: [A 12-column grid with a 4 mm base unit.],
) <fig:grid>

As @fig:grid shows, #lorem(60)

== Grids on the web

#abbr("CSS") Grid finally made column systems native to the web
@example2025. Later mentions only use the short form: #abbr("CSS").
#lorem(100)

#wide(figure(
  rect(width: 100%, height: 45mm, fill: luma(215), stroke: none,
    align(center + horizon, text(fill: luma(120))[Wide figure across the margin column])),
  caption: [Three breakpoints side by side. Wide figures use the full width
    of the grid, including the margin column.],
))

#lorem(120)

= Results

#figure(
  table(
    columns: (1fr, 1fr, 1fr),
    table.header[Breakpoint][Reading time (s)][Errors],
    [Mobile], [212], [5],
    [Tablet], [188], [3],
    [Desktop], [171], [2],
  ),
  caption: [Mean reading time per breakpoint.],
) <tab:results>

@tab:results summarises the measurements. Line length $n$ explains most of
the variance:

$ t(n) = alpha + beta n + epsilon, quad epsilon tilde cal(N)(0, sigma^2) $

#lorem(140)

= Conclusion

#lorem(100) Accessibility guidelines such as #abbr("WCAG") support this
result. #lorem(60)
