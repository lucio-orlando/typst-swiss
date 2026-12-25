// swiss:letter — letter for C5/C6 window envelopes
#import "@local/swiss:0.10.0": *

#show: letter.with(
  sender: (
    name: "First Last",
    address: ("Street 1", "0000 City"),
    contact: (Phone: "+41 00 000 00 00", Email: "name@example.com"),
  ),
  recipient: ("Company Ltd", "Ms First Last", "Street 2", "0000 City"),
  place: "City",
  date: auto,
  subject: "Subject",
  closing: "Kind regards",
  // signature: image("signature.png", height: 12mm),
  // enclosures: ("CV",),
  // cc: ("First Last",),
  // references: ("Your reference": "AB 12", "Our reference": "XY"),
  // signer: ("First Last", "First Last"),   // two signers side by side
  // logo: path("logo.svg"),
  // header: (left: logo),  // pages 2+: your logo, then date and page number
  // footer: (left: [Company · Street 1 · 8000 Zurich · example.com]),
  window: "right", // or "left"
)

Dear Ms Last

Letter text.
