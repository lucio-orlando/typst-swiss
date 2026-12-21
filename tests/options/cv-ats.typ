// cv: dates inline (one column) for text extraction, no hyphenation.
#import "../../lib.typ": *
#let data = (
  name: "Test Person",
  role: "Role",
  contact: (Email: "test@example.ch"),
  sections: (
    (title: "Experience", entries: (
      (date: "08/2023 – 07/2025", title: "First title", org: "First Company",
        bullets: ("Responsible for internationalisation and telecommunications infrastructure across departments",)),
      (date: "01/2020 – 07/2023", title: "Second title", org: "Second Company"),
    )),
    (title: "Skills", entries: ((label: "Expert", text: "Typesetting, typography, grids"),)),
  ),
)
#show: cv.with(data: data, dates: "inline")
#cv-section("By hand")[
  #cv-entry(date: "2024", title: "Third title")
]
