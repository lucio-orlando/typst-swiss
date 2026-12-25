// Example: invoice. In your own projects use
//   #import "@local/swiss:0.10.0": *
#import "../../lib.typ": *

#show: invoice.with(
  sender: (
    name: "Studio Raster GmbH",
    address: ("Hardturmstrasse 120", "8005 Zurich"),
    contact: (
      Phone: "+41 44 000 00 00",
      Email: "hello@studio-raster.example",
    ),
    vat-number: "CHE-123.456.789 MWST",
  ),
  recipient: ("Beispiel AG", "Ms Erika Beispiel", "Bahnhofstrasse 99", "3000 Bern"),
  number: "2027-014",
  date: datetime(year: 2027, month: 2, day: 12),
  due: 30,
  references: (Project: "Wayfinding, first floor"),
  items: (
    (description: "Concept and design of the signage", quantity: 18, unit: "h", price: 140),
    (description: "Pictograms, 24 pieces", price: "1680.00"),
    (description: "Reference book on wayfinding", price: 48.50, vat: 2.6),
  ),
  // the account is the sample QR-IBAN of the SIX guidelines
  qr-bill: (iban: "CH44 3199 9123 0008 8901 2"),
  tokens: (region: "ch"),
)
