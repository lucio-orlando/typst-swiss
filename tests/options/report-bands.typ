#import "../../lib.typ": *
#show: report.with(
  title: "Header and footer",
  logo: path("../../examples/poster/logo.svg"),
  title-page: false,
  header: (left: logo, middle: chapter, right: [Muster AG · Internal]),
  footer: (left: [Muster AG · Bahnhofstrasse 1 · 8001 Zürich], right: [Page #page-number of #page-count]),
)
= Chapter
#lorem(300)
= Second chapter
#lorem(200)
