// Invoice in German, window left, gross prices (VAT included, shown grey
// under the total), an amount as discount, two rates, a due date.
#import "../../lib.typ": *
#show: invoice.with(
  sender: (name: "Atelier Nord", address: ("Seestrasse 4", "6004 Luzern"),
    contact: (Telefon: "041 000 00 00"), vat-number: "CHE-987.654.321 MWST"),
  recipient: ("Muster GmbH", "Industriestrasse 7", "6300 Zug"),
  number: "R-88",
  date: datetime(year: 2027, month: 3, day: 1),
  due: datetime(year: 2027, month: 3, day: 31),
  place: "Luzern",
  references: (Kunde: "K-204"),
  items: (
    (description: "Workshop, halber Tag", price: 950),
    (description: "Fachbuch", quantity: 2, unit: "Stk.", price: "39.90", vat: 2.6),
    (description: "Reisekosten", quantity: 84, unit: "km", price: 0.7),
  ),
  prices: "gross",
  discount: 50,
  window: "left",
  tokens: (lang: "de", region: "ch"),
)

Besten Dank für den Auftrag.
