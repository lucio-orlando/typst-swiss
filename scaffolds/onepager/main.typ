// swiss:onepager — one-page fact sheet with key figures
#import "@local/swiss:0.10.0": *

#show: onepager.with(
  kicker: "Category · 2026",
  title: "Title of the one-pager",
  lead: "One or two sentences that say what this page is about.",
  date: auto,
  // head-fill: "accent", // the head on an accent field
  // meta: (Client: "Name", Duration: "6 months", Team: "4 people"),  // facts row
  // sidebar-fill: "tint", // grey field behind the sidebar
  // logo: path("logo.svg"),
  sidebar: [
    #stat("42", [a key figure])
    #stat("7 %", [another key figure])

    *Contact* \
    First Last
  ],
  // sidebar: none, columns: 2,   // no sidebar, two text columns instead
  footer: [Organisation · name\@example.com · example.com],
)

= Background

#lorem(60)

= Approach

#lorem(60)

= Results

#lorem(50)
