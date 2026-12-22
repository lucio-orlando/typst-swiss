// screenshots: 1,3
// Example: report. In your own projects use
//   #import "@local/swiss:0.2.0": *
#import "../../lib.typ": *

#show: report.with(
  title: "Grids and Legibility",
  subtitle: "A study of grid systems in information design",
  authors: (
    (name: "Max Muster", affiliation: "Visual Communication"),
    (name: "Erika Beispiel", affiliation: "Interaction Design"),
  ),
  institution: "Muster University, Department of Design",
  date: datetime(year: 2026, month: 3, day: 14),
  logo: path("logo.svg"),
  header: (right: logo),    // the logo in the running header, from page 2
  abstract: [
    Lorem ipsum dolor sit amet, consectetur adipiscing elit. This paper
    examines how a consistent 12-column grid improves orientation in long
    documents. Sed do eiusmod tempor incididunt ut labore et dolore magna
    aliqua.
  ],
  figures-list: true,
  tables-list: true,
  bibliography: path("refs.bib"),
  citation-style: "chicago-author-date",
  appendix: [
    = Test protocol
    #lorem(60)

    == Raw data
    #lorem(40)
  ],
)

= Introduction

The grid is the central ordering principle of the Swiss Style
@mueller-brockmann1981. Lorem ipsum dolor sit amet, consectetur adipiscing
elit, sed do eiusmod tempor incididunt ut labore et dolore magna
aliqua.#footnote[Ut enim ad minim veniam, quis nostrud exercitation ullamco
laboris nisi ut aliquip ex ea commodo consequat.] Ut enim ad minim veniam,
quis nostrud exercitation ullamco laboris.

#lorem(70)

== Research question

How does reading speed change when all spacing is set as multiples of a
base unit @muster2024? #lorem(50)

== Structure

#lorem(60) According to #cite(<ruder1967>, form: "prose"), typography is
above all a matter of order.

= Method

== Setup

#lorem(40) The relation between line length $n$ and reading time $t$ is
approximated by

$ t(n) = alpha + beta n + gamma n^2, quad n in [40, 90] $ <eq:model>

where the parameters are estimated from @tab:results. @eq:model only holds
for running text.

#figure(
  rect(width: 100%, height: 45mm, fill: luma(235), stroke: none,
    align(center + horizon, text(fill: luma(140))[Figure (placeholder)])),
  caption: [Test setup with two grid variants. Lorem ipsum dolor sit amet.],
) <fig:setup>

As @fig:setup shows, #lorem(30)

=== Sample

#lorem(45)

== Analysis

The analysis used a short script:

#figure(
  ```python
  import statistics as st

  def mean_time(rows):
      """Mean reading time in seconds."""
      return st.mean(r["time"] for r in rows if r["valid"])
  ```,
  caption: [Computing the mean reading time.],
)

The function `mean_time` ignores invalid runs.

= Results

#figure(
  table(
    columns: (1fr, 1fr, 1fr, 1fr),
    table.header[Variant][Columns][Time (s)][Errors],
    [A], [6], [182], [4],
    [B], [12], [164], [2],
    [C], [12 + margin], [158], [1],
  ),
  caption: [Mean reading time per grid variant.],
) <tab:results>

#lorem(80)

= Discussion

#lorem(120)

#lorem(90)
