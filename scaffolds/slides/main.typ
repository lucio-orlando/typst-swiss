// swiss:slides — 16:9 presentation (= section, == slide)
#import "@local/swiss:0.10.0": *

#show: slides.with(
  title: "Presentation title",
  subtitle: "Subtitle",
  authors: "First Last",
  event: "Event or course",
  date: auto,
  // logo: path("logo.svg"),
  // header: (right: logo),  // the logo on every slide
  // section-fill: "accent",
  // aspect: "4-3",
  // agenda: true,        // list of sections after the title slide
  // page-numbers: none,
  // footer: none,        // or your own content
  // accent: rgb("#0057b8"),
)

= First section

== A slide

- One point per line
- Keep it short

== Two columns

#split(6)[
  Text on the left.
][
  #stat("42 %", [a key figure])
]

#statement[One sentence worth a slide.]

#focus[Questions?]
