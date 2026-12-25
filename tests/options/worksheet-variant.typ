// worksheet variant B with solutions: the exercises and the options of a
// choice in the fixed order of B, the right answers still ticked, numbers
// that differ per variant, "Variant B" in the head and the footer.
#import "../../lib.typ": *
#show: worksheet.with(title: "Grids", variant: "B", solutions: true, date: datetime(year: 2027, month: 3, day: 1))

Read every exercise first.

#exercise(points: 1, title: [Columns])[
  How many columns has the grid? #solution[12]
]
#exercise(points: 2, title: [Unit])[
  A line is #per-variant(a: [3], b: [5]) units high. How many millimetres?
  #solution[#per-variant(a: [12 mm], b: [20 mm])]
]
#exercise(points: 1, title: [Typeface])[
  Which typeface? #choice(correct: 1, [Garamond], [Inter], [Comic Sans], [Times])
]
#exercise(points: 3, title: [Margins])[
  Why are the margins asymmetric? #solution(lines: 2)[For the binding and the eye.]
]
