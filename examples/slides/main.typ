// screenshots: 1,4,6,7
// Example: slides. In your own projects use
//   #import "@local/swiss:0.2.0": *
#import "../../lib.typ": *

#show: slides.with(
  title: "Grids and Legibility",
  subtitle: "Findings from a reading study",
  author: "Max Muster · Erika Beispiel",
  event: "Design Research Colloquium, Muster University",
  date: datetime(year: 2026, month: 3, day: 14),
)

= Question

== Why grids?

- A grid turns layout decisions into a *system*
- Readers find information faster when positions repeat
- The Swiss Style made this explicit in the 1950s

== What we measured

#split(6)[
  We compared three grid variants across 48 participants and measured
  reading time and errors.

  - 6 columns
  - 12 columns
  - 12 columns + margin column
][
  #stat("48", [participants, aged 19–64])
  #stat("3", [grid variants])
]

= Results

== Reading time

#figure(
  table(
    columns: (1fr, 1fr, 1fr, 1fr),
    table.header[Variant][Columns][Time (s)][Errors],
    [A], [6], [182], [4],
    [B], [12], [164], [2],
    [C], [12 + margin], [158], [1],
  ),
  caption: [Mean reading time per variant.],
)

#statement[A consistent grid made reading 13 % faster.]

== Model

Line length $n$ explains most of the variance:

$ t(n) = alpha + beta n + gamma n^2 $

#focus[Order is not decoration.]

== Thank you

#split(6)[
  Max Muster \
  #text(fill: gray)[max.muster\@example.ch]
][
  Slides made with typst-swiss.
]
