// swiss:slides — 16:9 presentation (= section, == slide)
#import "@local/swiss:0.1.0": *

#show: slides.with(
  title: "Presentation title",
  subtitle: "Subtitle",
  author: "First Last",
  event: "Event or course",
  date: auto,
  // logo: path("logo.svg"),
  // section-fill: "accent",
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
