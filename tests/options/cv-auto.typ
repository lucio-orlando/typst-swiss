// cv: label-columns auto with long dates, notes without a date, and a
// hand-written section.
#import "../../lib.typ": *
#let data = (
  name: "Test Person",
  role: "Role",
  contact: (Email: "test@example.ch"),
  sections: (
    (title: "Experience", entries: (
      (date: "08/2023 – 07/2025", title: "Long date", text: "Needs three columns."),
    )),
    (title: "Hobbies", entries: ((text: "A note without a date."),)),
  ),
)
#show: cv.with(data: data)
#cv-section("By hand")[
  #cv-entry(date: "2024", title: "Entry", bullets: ("One", "Two"))
]
