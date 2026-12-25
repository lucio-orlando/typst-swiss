// screenshots: 1
// Example: poster (A1). In your own projects use
//   #import "@local/swiss:0.10.0": *
#import "../../lib.typ": *

#show: poster.with(
  title: "Typographic Grids in Responsive Interfaces",
  subtitle: "A 12-column system with a 4 mm base unit adapts to fluid widths without losing its order.",
  authors: ("Max Muster", "Erika Beispiel"),
  institution: "Muster University of Applied Sciences \\ School of Design",
  event: "Design Research Conference",
  date: datetime(year: 2026, month: 6, day: 12),
  logo: path("logo.svg"),
  paper: "a1",
  // one footer cell per text column, on the grid
  footer: span-row(
    (4, [*Contact* \ max.muster\@example.ch]),
    (4, [*Project* \ example.ch/grids]),
    (4, [*References* \ Müller-Brockmann 1981 · Ruder 1967]),
  ),
)

= Question

Grid systems of the Swiss Style were designed for paper: fixed formats,
fixed margins, fixed columns. Can a modular grid keep its order when the
format is fluid? #lorem(25)

#stat("48", [participants read three layouts on phone, tablet and desktop])

= Method

#lorem(20)

#figure(
  rect(width: 100%, height: 100mm, fill: rgb("#f2f2f2"), stroke: none),
  caption: [The three grid variants on a 1280 px viewport.],
)

= Results

#figure(
  table(
    columns: (1fr, auto, auto),
    table.header[Variant][Seconds][Errors],
    [6 columns], [182], [4],
    [12 columns], [164], [2],
    [12 + margin], [158], [1],
  ),
  caption: [Mean reading time and errors per variant.],
)

#stat("−13 %", [reading time with a consistent 12-column grid])

#lorem(20)

= Conclusion

- A fixed base unit survives fluid widths
- Columns should collapse in pairs: 12 → 6 → 4
- The margin column goes first

#lorem(20)
