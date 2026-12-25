// Invoice with a QR-bill in German: an IBAN with a Creditor Reference, no
// amount and no debtor (fields to fill in by hand, with corner marks).
#import "../../lib.typ": *
#show: invoice.with(
  sender: (name: "Verein Beispiel", address: ("Postfach", "3000 Bern")),
  recipient: [Alle Mitglieder],
  number: "B-2027",
  date: datetime(year: 2027, month: 1, day: 10),
  due: none,
  items: ((description: "Jahresbeitrag", price: 60),),
  vat-rate: none,
  qr-bill: (iban: "CH58 0079 1123 0008 8901 2", reference: "RF18 5390 0754 7034",
    amount: none, debtor: none, message: "Jahresbeitrag 2027"),
  tokens: (lang: "de", region: "ch"),
)

Der Beitrag kann auch in bar an der Versammlung bezahlt werden.
