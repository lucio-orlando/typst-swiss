// screenshots: 1
// Example: free document (swiss), built only from building blocks. In your
// own projects use
//   #import "@local/swiss:0.10.0": *
#import "../../lib.typ": *

#show: swiss.with(
  title: "Grid Days 2026",
  subtitle: "Two days of talks and workshops on typographic systems",
  authors: "Muster School of Design",
  date: datetime(year: 2026, month: 3, day: 12),
  heading-style: "accent",
)

#span-row(
  (4, stat("14", [talks and workshops])),
  (4, stat("2", [days, Thursday and Friday])),
  (4, stat("120", [places, free entry])),
)

= Thursday

#label-row(label-style: "muted")[09:00][*Opening* \ Max Muster, Muster School of Design]
#label-row(label-style: "muted")[09:30][*The grid as a working tool* \ Why twelve columns divide so well, and when they do not.]
#label-row(label-style: "muted")[11:00][*Workshop: baseline grids* \ Bring a laptop. Room 2.14, 20 places.]
#label-row(label-style: "muted")[14:00][*Type on screens* \ Erika Muster on fluid layouts that keep their order.]
#label-row(label-style: "muted")[16:00][*Panel* \ Four studios on their house styles.]

= Friday

#label-row(label-style: "muted")[09:30][*Posters in the age of the feed* \ A short history of the Swiss poster.]
#label-row(label-style: "muted")[11:00][*Workshop: one accent colour* \ Room 2.14, 20 places.]
#label-row(label-style: "muted")[14:00][*Closing talk* \ What stays when the style becomes a template.]

= Venue

#span-row(
  (6, [
    Muster School of Design \
    Musterstrasse 1, 8000 Zurich \
    Auditorium, ground floor
  ]),
  (6, callout(title: "Registration")[Workshops need a place: write to grid\@example.ch by 5 March.]),
)
