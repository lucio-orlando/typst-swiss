// swiss:report — report / project paper
#import "@local/swiss:0.10.0": *

#show: report.with(
  title: "Title of the paper",
  subtitle: "Subtitle",
  authors: ("First Last",),
  institution: "Institution",
  date: auto, // today; or datetime(year: 2026, month: 1, day: 31)
  // logo: path("logo.svg"),
  // header: (left: logo, right: [Company · Internal]), // from page 2
  // footer: (left: [Company · Street 1 · 8000 Zurich]),  // the page number stays
  // keywords: ("Keyword", "Keyword"),
  // version: "1.0",
  // meta: (("Client", "Name"), ("Project", "P-001")),
  // confidential: true,
  toc: true,
  figures-list: false,
  tables-list: false,
  bibliography: path("refs.bib"),
  citation-style: "apa", // "ieee", "chicago-author-date", "mla", ...
  // appendix: include "appendix.typ",
)

= Introduction

Text with a citation @example2024 and a footnote.#footnote[Footnote text.]

== Subsection

#figure(
  table(
    columns: 3,
    table.header[A][B][C],
    [1], [2], [3],
  ),
  caption: [A table.],
) <tab:example>

See @tab:example.
