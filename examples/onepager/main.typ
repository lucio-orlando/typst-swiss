// screenshots: 1
// Example: one-pager. In your own projects use
//   #import "@local/swiss:0.1.0": *
#import "../../lib.typ": *

#show: onepager.with(
  kicker: "Research project · 2026",
  title: "Typographic Grids in Responsive Interfaces",
  lead: "How a fixed 12-column system with a 4 mm base unit keeps its order on fluid screens, from phone to desktop.",
  date: datetime(year: 2026, month: 3, day: 14),
  aside: [
    #stat("48", [participants in the reading study])
    #stat("−13 %", [reading time with a consistent grid])
    #stat("3", [grid variants compared])

    #v(4mm)
    *Team* \
    Max Muster \
    Erika Beispiel

    #v(2mm)
    *Duration* \
    January – June 2026

    #v(2mm)
    *Funding* \
    Example Foundation
  ],
  footer: grid(
    columns: (1fr, 1fr, auto),
    [Muster University of Applied Sciences · School of Design],
    [max.muster\@example.ch],
    [example.ch/grids],
  ),
)

= Background

Grid systems of the Swiss Style were designed for paper: fixed formats, fixed
margins, fixed columns. Screens have none of these certainties. The project
asks whether a modular grid can keep its order when the format is fluid.
#lorem(40)

= Approach

We built three layouts of the same article and measured reading time and
errors on phone, tablet and desktop.

- *A:* 6 columns, no base unit
- *B:* 12 columns, 4 mm base unit
- *C:* 12 columns, base unit and margin column

#lorem(20)

= Findings

#figure(
  table(
    columns: (1fr, 1fr, 1fr),
    table.header[Variant][Time (s)][Errors],
    [A], [182], [4],
    [B], [164], [2],
    [C], [158], [1],
  ),
  caption: [Mean reading time and errors per variant.],
)

#lorem(25)
