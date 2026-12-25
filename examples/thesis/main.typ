// screenshots: 1,11,14
// Example: thesis. In your own projects use
//   #import "@local/swiss:0.10.0": *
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
  status: "final",
  revision-history: (
    (version: "0.9", date: datetime(year: 2026, month: 5, day: 15), author: "Max Muster", change: [Draft for the supervisor]),
    (version: "1.0", date: datetime(year: 2026, month: 6, day: 12), author: "Max Muster", change: [Final version, submitted]),
  ),
  logo: path("logo.svg"),
  abstract: [
    Responsive interfaces seem to contradict the fixed grids of the Swiss
    Style. This thesis shows that a 12-column system with a base unit can
    adapt to fluid widths without losing its order. #lorem(60)
  ],
  abstracts: (de: [#lorem(70)]),
  preface: [
    This thesis grew out of a studio project on responsive editorial
    layouts. #lorem(40)
  ],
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
  symbols: (
    (symbol: $n$, unit: [ch], meaning: [Line length in characters]),
    (symbol: $t$, unit: [s], meaning: [Reading time]),
    (symbol: $alpha, beta$, meaning: [Coefficients of the model]),
    (symbol: $sigma$, unit: [s], meaning: [Standard deviation of the error]),
  ),
  glossary: (
    "Baseline grid": [Lines one unit apart on which the body text sits, so lines line up across columns and pages.],
    "Breakpoint": [A screen width at which a responsive layout changes its number of columns.],
    "Gutter": [The space between two columns of the grid.],
  ),
  index: true,
  mini-toc: true,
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

#part[Foundations]

= Introduction

The grid systems of the Swiss Style were designed for paper: fixed formats,
fixed margins, fixed columns @mueller-brockmann1981. A modern #abbr("UI")
has none of these certainties.#footnote[Footnotes appear as sidenotes in
the margin column, next to the line they belong to.] This thesis asks
whether the principles still hold when the format is fluid.
#index("Grid", "Swiss Style")

#lorem(90)

== Research question

How can a #abbr("UI") keep a consistent typographic order across
#term("Breakpoint")[breakpoints]?#index("Breakpoint")#sidenote[A sidenote shares its numbering with footnotes.]
#lorem(60)

== Method and structure

#lorem(70)#margin-note[An unnumbered margin note, e.g. for a definition or
a cross-reference.] #lorem(40)

= Background

== The grid as a system

Müller-Brockmann describes the grid as a means of objective, rational
design @mueller-brockmann1981.#index("Grid", "Müller-Brockmann, Josef") Ruder adds that typography must serve
legibility above all @ruder1967.#index("Ruder, Emil", "Legibility") Text sits on
a #term("Baseline grid"), columns are separated by a #term("Gutter").#index("Baseline grid", "Gutter") #lorem(80)

#figure(
  block(width: 100%, height: 55mm, fill: rgb("#f2f2f2"), inset: 4mm, muted[Figure (placeholder)]),
  caption: [A 12-column grid with a 4 mm base unit.],
) <fig:grid>

As @fig:grid shows, #lorem(60)

== Grids on the web

#abbr("CSS") Grid finally made column systems native to the web
@example2025.#index("CSS Grid", "Grid") Later mentions only use the short form: #abbr("CSS").
#lorem(100)

#wide(figure(
  block(width: 100%, height: 45mm, fill: rgb("#f2f2f2"), inset: 4mm, muted[Wide figure across the margin column]),
  caption: [Three breakpoints side by side. Wide figures use the full width
    of the grid, including the margin column.],
))

#lorem(120)

#part[Study]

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

@tab:results summarises the measurements.#index("Reading time", "Breakpoint") Line length $n$ explains most of
the variance:#index("Line length")

$ t(n) = alpha + beta n + epsilon, quad epsilon tilde cal(N)(0, sigma^2) $

#lorem(80) The full measurements per participant need the long edge of
the page (@tab:participants).#index("Reading time")

#landscape-page[
  #figure(
    table(
      columns: 9,
      table.header[Participant][360 px][480 px][600 px][768 px][1024 px][1280 px][1440 px][Mean],
      ..range(1, 9).map(p => ([P#p], ..range(7).map(b => [#(230 - b * 9 - p * 2)]), [#(203 - p * 2)])).flatten(),
    ),
    caption: [Reading time in seconds per participant and screen width.],
  ) <tab:participants>
]

#lorem(60)

= Conclusion

#lorem(100) Accessibility guidelines such as #abbr("WCAG") support this
result.#index("Legibility", "Swiss Style") #lorem(60)
