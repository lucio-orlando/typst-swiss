// screenshots: 1
// variant: solutions --input solutions=true
// Example: worksheet. Build the solution sheet with
//   typst compile main.typ --input solutions=true
// In your own projects use
//   #import "@local/swiss:0.10.0": *
#import "../../lib.typ": *

#show: worksheet.with(
  subject: "Typography",
  course: "Class 3b",
  title: "Worksheet 4: Grid systems",
  date: datetime(year: 2026, month: 3, day: 14),
  duration: "45 min",
  instructions: "Allowed aids: ruler, pencil. Answer in full sentences where lines are given.",
  grade: true,
)

#exercise(points: 2, title: [Terms])[
  Complete the sentences.

  + A grid with twelve columns can be divided into #blank[two], three, four
    and #blank[six] equal parts.
  + The space between two columns is called the #blank(width: 30mm)[gutter].
]

#exercise(points: 3, title: [Multiple choice])[
  Which statements about the Swiss Style are true? Tick all that apply.

  #choice(correct: (0, 2), columns: 2,
    [Text is set flush left, ragged right.],
    [Headings are always centred.],
    [Sans-serif typefaces are preferred.],
    [Every page uses a different grid.],
  )
]

#exercise(points: 4, title: [Explain])[
  Explain in your own words why a baseline grid helps when text runs in
  several columns side by side.

  #solution(lines: 4)[
    Lines in neighbouring columns sit on the same baselines, so the page
    reads as one calm surface and the eye can jump between columns without
    losing the line.
  ]
]

#exercise(points: 5, title: [Calculate])[
  A page is 210 mm wide with margins of 24 mm (left) and 12 mm (right). The
  type area has 12 columns and 11 gutters of 4 mm.

  + How wide is the type area?
  + How wide is one column?

  #solution(space: squares(40mm))[
    + 210 − 24 − 12 = 174 mm
    + (174 − 11 · 4) / 12 = 130 / 12 ≈ 10.83 mm
  ]
]
