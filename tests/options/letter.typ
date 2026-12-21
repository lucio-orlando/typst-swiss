#import "../../lib.typ": *
#show: letter.with(sender: (name: "Muster AG", address: ("Musterstrasse 1", "8000 Zurich")),
  recipient: ("Beispiel AG", "3000 Bern"), place: "Zurich",
  references: (Yours: "EB/114", Ours: "MM"), subject: "Offer", closing: "Kind regards",
  signer: ("Max Muster", "Erika Muster"), cc: ("Finance",), logo: rect(width: 10mm, height: 5mm))
#lorem(40)
