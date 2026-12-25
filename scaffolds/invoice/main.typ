// swiss:invoice — invoice for a Swiss window envelope: items, VAT, totals
#import "@local/swiss:0.10.0": *

#show: invoice.with(
  sender: (
    name: "First Last",
    address: ("Street 1", "8000 Town"),
    contact: (Phone: "+41 00 000 00 00", Email: "first@example.ch"),
    // vat-number: "CHE-000.000.000 MWST",
  ),
  recipient: ("Company", "First Last", "Street 1", "8000 Town"),
  number: "2027-001",
  date: auto,
  due: 30,                          // days after the date
  items: (
    (description: "Work", quantity: 8, unit: "h", price: 120),
    (description: "Material", price: 45.50),
  ),
  // vat-rate: none,                // no VAT charged
  // discount: 5%,
  // prices: "gross",               // prices include the VAT
  // qr-bill: (iban: "CH.."),       // a Swiss QR-bill; test it with your banking app
  // tokens: (lang: "de", region: "ch"),
)

Thank you for your order.
