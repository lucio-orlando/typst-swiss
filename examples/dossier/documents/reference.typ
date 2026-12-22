// Sample document for the dossier example: a reference letter.
#import "../../../lib.typ": *

#show: letter.with(
  sender: (
    name: "Muster AG",
    address: ("Industriestrasse 5", "8005 Zurich"),
    contact: (Phone: "+41 44 000 00 00", Web: "muster.example"),
  ),
  recipient: (),
  return-address: none,
  fold-marks: false,
  place: "Zurich",
  date: datetime(year: 2026, month: 1, day: 30),
  subject: "Reference",
  closing: "Muster AG",
  signer: ("Anna Muster, CEO", "Peter Beispiel, Head of Design"),
)

Max Muster, born 1 April 1994, has worked for us as Senior Interaction
Designer since March 2021. Lorem ipsum dolor sit amet, consectetur
adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna
aliqua.

He led the design system for our three product lines and built a component
library with more than 40 building blocks. Ut enim ad minim veniam, quis
nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.

His work was always to our full satisfaction. Duis aute irure dolor in
reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur.
We thank him for his commitment and wish him all the best.
