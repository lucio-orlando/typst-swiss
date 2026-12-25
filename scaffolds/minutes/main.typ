// swiss:minutes — meeting minutes: agenda, decisions, action items
#import "@local/swiss:0.10.0": *

#show: minutes.with(
  title: "Team meeting",
  date: auto,
  time: "10:00–11:00",
  place: "Room 1",
  attendees: ("First Last (chair)", "First Last"),
  absent: ("First Last",),
  // meta: (Minutes: "First Last"),
  // agenda: ("Welcome", "Budget"),   // instead of the = headings
  // actions-list: false,             // no table of action items at the end
  // tokens: (lang: "de"),
)

= First item

What was said.

#decision[What was decided.]

#action(person: "First Last", due: datetime(year: 2027, month: 1, day: 31))[
  What has to be done.
]

= Any other business
