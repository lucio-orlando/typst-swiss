// Enclosures and copies given as one text, a contact as (label, value)
// pairs, and closing: auto (the usual closing of the language).
#import "../../lib.typ": *
#show: letter.with(
  sender: (name: "Max Muster", address: ("Musterstrasse 1", "8000 Zurich"),
    contact: (("Phone", "+41 79 000 00 00"),)),
  recipient: ("Firma AG", "Bahnhofstrasse 1", "8001 Zurich"),
  subject: "Lists as text",
  closing: auto,
  enclosures: "CV",
  cc: "Erika Muster",
)
Text.
