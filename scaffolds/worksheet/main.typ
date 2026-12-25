// swiss:worksheet — exercises with points; solutions via --input solutions=true
#import "@local/swiss:0.10.0": *

// Student version:  swiss build
// Solution sheet:   swiss build main.typ solutions.pdf --input solutions=true

#show: worksheet.with(
  subject: "Subject",
  course: "Class",
  title: "Worksheet 1: Topic",
  // logo: path("logo.svg"),
  // header: (left: logo, right: [School name]), // from page 2
  date: auto,
  duration: "45 min",
  instructions: "Allowed aids: …",
  // grade: true,
  // numbering: "A",          // exercises A, B, C
  // answer-style: "squares", // squared paper instead of lines
  // tokens: (lang: "de"),
)

#exercise(points: 2, title: [Fill in])[
  The answer is #blank[42].
]

#exercise(points: 2, title: [Multiple choice])[
  #choice(correct: 1,
    [Wrong answer],
    [Right answer],
    [Wrong answer],
  )
]

#exercise(points: 4, title: [Explain])[
  Question text.

  #solution(lines: 4)[Model answer.]
]

#exercise(points: 4, title: [Calculate])[
  Question text.

  #solution(space: squares(40mm))[Calculation.]
]
