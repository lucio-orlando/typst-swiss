// swiss:cv — CV from data.yaml
#import "@local/swiss:0.1.0": *

#let data = yaml("data.yaml")

#show: cv.with(
  data: data,
  // Photo: set the path in data.yaml and enable this line. path(..) must be
  // called in this file so the path resolves relative to it.
  // photo: path(data.photo),
  // sidebar: "right",        // with a `sidebar:` list in data.yaml (default "left")
  // sidebar-columns: 4,       // its width in grid columns
  // label-columns: 2,         // narrower date column for short dates
  // profile-size: "body",     // for a longer profile
  // accent: rgb("#0055a4"),
  // tokens: (size: (body: 9.5pt), lang: "de", region: "ch"),
)

// Additional sections can follow directly in Typst:
// #cv-section("Interests")[
//   #cv-entry(label: "Sports", text: "Running, climbing")
// ]
