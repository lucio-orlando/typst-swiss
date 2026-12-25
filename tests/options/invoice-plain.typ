// Invoice without VAT (vat-rate: none) in EUR, to the cent: no VAT column,
// no VAT lines, no rounding line; no due date, no text below.
#import "../../lib.typ": *
#show: invoice.with(
  sender: (name: "Jana Beispiel", address: ("Hauptstrasse 1", "79539 Lörrach", "Germany")),
  recipient: ("Example Ltd", "1 Example Road", "London"),
  number: 7,
  date: datetime(year: 2027, month: 5, day: 3),
  due: none,
  items: ((description: "Translation, 12 pages", quantity: 12, price: "45.10"),),
  currency: "EUR",
  vat-rate: none,
)
