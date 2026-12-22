#import "../../lib.typ": *
// A house style: the logo in the tokens shows in the letterhead.
#let house = make-tokens(logo: path("../../examples/poster/logo.svg"))
#show: letter.with(
  sender: (name: "Muster AG", address: ("Bahnhofstrasse 1", "8001 Zürich")),
  recipient: ("Max Muster", "Gasse 2", "3000 Bern"),
  subject: "Offer",
  tokens: house,
  header: (left: logo, middle: doc-title, right: today),
  footer: (left: [Muster AG · Bahnhofstrasse 1 · 8001 Zürich · muster.ch]),
)
#lorem(900)
