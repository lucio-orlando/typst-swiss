// Minutes with a long title: the running head from page 2 shows the
// short title on one line.
#import "../../lib.typ": *
#show: minutes.with(
  title: "Wayfinding project, steering committee 4, with the building management",
  short-title: "Steering committee 4",
  date: datetime(year: 2027, month: 1, day: 14),
  attendees: ("A. Meier", "L. Rossi"),
)
= Signage
#lorem(300)
= Budget
#lorem(300)
