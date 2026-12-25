// screenshots: 1,2
// Example: letter. In your own projects use
//   #import "@local/swiss:0.10.0": *
#import "../../lib.typ": *

#show: letter.with(
  sender: (
    name: "Max Muster",
    address: ("Musterstrasse 1", "8000 Zurich"),
    contact: (
      Phone: "+41 79 000 00 00",
      Email: "max.muster@example.ch",
    ),
  ),
  recipient: (
    "Beispiel AG",
    "Ms Erika Beispiel",
    "Bahnhofstrasse 99",
    "3000 Bern",
  ),
  place: "Zurich",
  date: datetime(year: 2026, month: 3, day: 14),
  subject: "Application for the position of Interaction Designer",
  closing: "Kind regards",
  enclosures: ("CV", "References", "Diploma"),
  window: "right", // or "left"
)

Dear Ms Beispiel

Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod
tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam,
quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo
consequat.

#lorem(60)

#lorem(120)

A longer letter goes on to a second page, which gets a follow-up header:
the recipient, the date and the page number. #lorem(90)

#lorem(80)

#lorem(140)
