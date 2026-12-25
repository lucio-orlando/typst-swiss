// Example: minutes of a meeting. In your own projects use
//   #import "@local/swiss:0.10.0": *
#import "../../lib.typ": *

#show: minutes.with(
  title: "Wayfinding project, steering committee 4",
  date: datetime(year: 2027, month: 1, day: 14),
  time: "14:00–15:30",
  place: "Zurich, Hardturmstrasse 120, room 3.14",
  attendees: ("Anna Meier (chair)", "Luca Rossi", "Sophie Favre", "Jonas Keller", "Mira Brunner (minutes)"),
  absent: ("Peter Huber",),
)

= Minutes of the last meeting

The minutes of 10 December 2026 were sent round on 12 December. There
were no comments.

#decision[The minutes of 10 December 2026 are approved.]

= Signage, first floor

Sophie Favre showed the sample signs for the first floor. The pictograms
read well from ten metres; the room numbers are too small at the lifts.
The committee asked for a second sample with the numbers one size larger.

#action(person: "Sophie Favre", due: datetime(year: 2027, month: 1, day: 28))[
  A second sample with larger room numbers at the lifts.
]

#decision[The pictograms and the typeface are approved for every floor.]

= Budget 2027

Luca Rossi presented the budget: CHF 184 000, of which CHF 52 000 for
the production of the signs. The offer for the printing is still open.

#decision[The budget of CHF 184 000 is approved.]

#action(person: "Luca Rossi", due: datetime(year: 2027, month: 2, day: 4))[
  Ask two more printers for an offer.
]
#action(person: ("Anna Meier", "Jonas Keller"), due: "Next meeting")[
  Agree the timetable for the installation with the building management.
]

= Any other business

Jonas Keller will be away from 1 to 12 February; Mira Brunner stands in
for him.

The next meeting is on 11 February 2027, 14:00, in room 3.14.
