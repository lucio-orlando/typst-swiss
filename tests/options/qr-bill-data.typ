// Swiss QR-bill data: the check digits of IBAN, QR reference and Creditor
// Reference against the samples of the SIX guidelines (IG QR-bill 2.4),
// and the code's content of the guidelines' example 1, line by line.
#import "../../lib.typ": *
#import "../../src/qr-bill.typ": bill, qr-data, check-iban, check-qrr, check-scor, is-qr-iban, mod10-check, make-qrr

#assert.eq(mod10-check("21000000000313947143000901"), 7)                 // IG Annex B
#assert.eq(check-qrr("t", "21 00000 00003 13947 14300 09017"), "210000000003139471430009017")
#assert.eq(make-qrr("t", "2027-014"), "000000000000000000020270142")
#assert.eq(check-scor("t", "RF18 5390 0754 7034"), "RF18539007547034")
#assert.eq(check-iban("t", "ch58 0079 1123 0008 8901 2"), "CH5800791123000889012")
#assert(is-qr-iban("CH4431999123000889012"))
#assert(not is-qr-iban("CH5800791123000889012"))

#let example1 = bill("t",
  iban: "CH64 3196 1000 0044 2155 7",
  creditor: (name: "Max Muster & Söhne", street: "Musterstrasse", building: "123", postcode: "8000", town: "Seldwyla", country: "CH"),
  amount: decimal("50"),
  debtor: (name: "Simon Muster", street: "Musterstrasse", building: "1", postcode: "8000", town: "Seldwyla", country: "CH"),
  reference: "00 00082 07791 22585 74212 86694",
  message: "Payment of travel")
#assert.eq(qr-data(example1), (
  "SPC", "0200", "1", "CH6431961000004421557",
  "S", "Max Muster & Söhne", "Musterstrasse", "123", "8000", "Seldwyla", "CH",
  "", "", "", "", "", "", "",
  "50.00", "CHF",
  "S", "Simon Muster", "Musterstrasse", "1", "8000", "Seldwyla", "CH",
  "QRR", "000008207791225857421286694", "Payment of travel", "EPD",
).join("\n"))

// An IBAN without reference, no amount, no debtor, address lines read.
#let open = bill("t", iban: "CH5800791123000889012", creditor: ("Max Muster", "Musterstrasse 12a", "LI-9490 Vaduz"), currency: "EUR")
#assert.eq(qr-data(open).split("\n").slice(4, 11), ("S", "Max Muster", "Musterstrasse", "12a", "9490", "Vaduz", "LI"))
#assert.eq(qr-data(open).split("\n").slice(18), ("", "EUR", "", "", "", "", "", "", "", "NON", "", "", "EPD"))

#show: swiss.with(title: "QR-bill data")
All QR-bill data are right.
