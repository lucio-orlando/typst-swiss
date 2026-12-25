// swiss:poster — A3–A0 poster, scaled from the A4 design
#import "@local/swiss:0.10.0": *

#show: poster.with(
  title: "Poster title",
  subtitle: "One sentence that states the main finding.",
  authors: ("First Last", "First Last"),
  institution: "University \\ Department",
  event: "Conference name",
  date: auto,
  // logo: path("logo.svg"),
  paper: "a1",          // a3 | a2 | a1 | a0
  // landscape: true,
  // head-fill: "accent", // the head on an accent field
  // numbering: none,     // headings without 01, 02, …
  columns: 3,           // 2, 3, 4 or 6 stay on the 12-column grid
  footer: grid(
    columns: (1fr, 1fr, 1fr),
    [*Contact* \ name\@example.com],
    [*Project* \ example.com],
    [*References* \ Author 2024],
  ),
)

= Question

#lorem(40)

#stat("42 %", [a key figure with a short label])

= Method

#lorem(60)

= Results

#lorem(60)

= Conclusion

#lorem(40)
