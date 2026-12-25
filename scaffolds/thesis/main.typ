// swiss:thesis — Bachelor / Master / Matura thesis
#import "@local/swiss:0.10.0": *

#show: thesis.with(
  kind: "Bachelor Thesis",
  title: "Title of the thesis",
  subtitle: "Subtitle",
  // short-title: "Short title for running heads",
  authors: ((name: "First Last", id: "00-000-000", email: "name@example.com"),),
  programme: "Programme",
  institution: "University",
  department: "Department",
  supervisors: ("Prof. Dr. First Last",),
  examiners: ("First Last",),
  place: "City",
  date: auto,
  // logo: path("logo.svg"),
  // header: (right: logo),              // the logo in the running head
  // footer: (middle: [University · Department]),
  abstract: [Abstract in the language of the thesis.],
  // abstracts: (de: [Zusammenfassung auf Deutsch.]),
  // keywords: ("Keyword", "Keyword"),
  acknowledgements: [Thanks to …],
  abbreviations: (UI: "User Interface"),
  bibliography: path("refs.bib"),
  citation-style: "apa",
  appendix: include "chapters/appendix.typ",
  // two-sided: true,   // mirrored margins for printing
  // draft: true,       // line numbers + visible todos
  // chapter-style: "compact",   // new page per chapter, smaller heading
  // tokens: (lang: "de", region: "ch"),
)

#include "chapters/introduction.typ"
#include "chapters/conclusion.typ"
