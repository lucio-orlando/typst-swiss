// cv anonymous: no photo, no name and no contact; the role takes the
// name's place. Skill levels as squares, one page enforced.
#import "../../lib.typ": *
#show: cv.with(
  data: (
    name: "Max Muster",
    role: "Visual designer",
    contact: (Email: "max@example.ch", Phone: "+41 79 000 00 00"),
    profile: "Designer with ten years in editorial and information design.",
    sections: (
      (title: "Experience", entries: (
        (date: "2019–2026", title: "Senior designer", org: "Studio Beispiel", location: "Zurich"),
      )),
      (title: "Skills", entries: (
        (label: "Typography", text: "Grids, type systems", level: 5),
        (label: "Figma", level: 4),
        (label: "Code", text: "HTML, CSS, Typst", level: 2),
      )),
    ),
    sidebar: (
      (title: "Languages", entries: ((label: "German", text: "Native", level: 5), (label: "French", level: 3))),
    ),
  ),
  photo: image("../../examples/cv/photo.svg"),
  anonymous: true,
  skills-style: "squares",
  one-page: true,
)
