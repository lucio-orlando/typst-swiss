// Invoice arithmetic: every line to the cent, half away from zero; the VAT
// per rate; a discount as a share or an amount; net and gross prices; the
// total to 5 Rappen or the cent. The page only says the checks passed.
#import "../../lib.typ": *
#import "../../src/templates/invoice.typ": invoice-items, invoice-totals

#let d(s) = decimal(s)
#let items(..args) = invoice-items(args.pos(), ..args.named())

// Lines: quantity × price to the cent, half away from zero, also below 0.
#let lines = items(
  (description: "a", quantity: 1.5, price: 2.35),
  (description: "b", quantity: 0.5, price: "0.05"),
  (description: "c", quantity: 1.5, price: -2.35),
  (description: "d", quantity: 3, price: 0.1),
  (description: "e", price: 7),
)
#assert.eq(lines.map(i => i.amount), (d("3.53"), d("0.03"), d("-3.53"), d("0.3"), d("7")))
#assert.eq(lines.map(i => i.vat), (d("8.1"),) * 5)

// One rate, net: VAT to the cent, the total to 5 Rappen (up and down).
#let up = invoice-totals(items((description: "x", price: "10.02")))
#assert.eq((up.vat, up.net, up.rounding, up.total), (d("0.81"), d("10.02"), d("0.02"), d("10.85")))
#let down = invoice-totals(items((description: "x", price: "10.02"), vat-rate: d("7.8")))
#assert.eq((down.vat, down.rounding, down.total), (d("0.78"), d("0"), d("10.80")))
#let down2 = invoice-totals(items((description: "x", price: "10.75")))
// 10.75 + 0.87075 → 0.87 = 11.62 → 11.60
#assert.eq((down2.vat, down2.rounding, down2.total), (d("0.87"), d("-0.02"), d("11.60")))
#let cent = invoice-totals(items((description: "x", price: "10.02")), rounding: 0.01)
#assert.eq((cent.rounding, cent.total), (d("0"), d("10.83")))

// Two rates and an amount discount: split in proportion, the last rate
// takes what rounding leaves (6.67 + 3.33 = 10).
#let two = items((description: "a", price: 100), (description: "b", price: 50, vat: 2.6))
#let split = invoice-totals(two, discount: 10)
#assert.eq(split.subtotal, d("150"))
#assert.eq(split.discount, d("10"))
#assert.eq(split.groups.map(g => (g.rate, g.base, g.vat)),
  ((d("8.1"), d("93.33"), d("7.56")), (d("2.6"), d("46.67"), d("1.21"))))
#assert.eq((split.vat, split.net, split.rounding, split.total), (d("8.77"), d("140"), d("-0.02"), d("148.75")))
#let euro = invoice-totals(two, discount: 10, rounding: 0.01)
#assert.eq(euro.total, d("148.77"))

// A share as discount, half away from zero: 10% of 33.35 = 3.335 → 3.34.
#let share = invoice-totals(items((description: "a", price: "33.35")), discount: 10%)
#assert.eq((share.discount, share.groups.first().base, share.vat, share.total),
  (d("3.34"), d("30.01"), d("2.43"), d("32.45")))
#let all = invoice-totals(items((description: "a", price: "33.35")), discount: 100%)
#assert.eq((all.vat, all.total), (d("0"), d("0")))

// Gross prices: the VAT is included, r / (100 + r) of the amount.
#let exact = invoice-totals(items((description: "a", price: "108.10")), prices: "gross")
#assert.eq((exact.vat, exact.net, exact.total), (d("8.1"), d("100"), d("108.10")))
#let gross = invoice-totals(items((description: "a", price: 50)), prices: "gross")
#assert.eq((gross.vat, gross.net, gross.rounding, gross.total), (d("3.75"), d("46.25"), d("0"), d("50")))

// No VAT, and a rate of 0.
#let none-vat = invoice-totals(items((description: "a", price: "19.99"), vat-rate: none))
#assert.eq(none-vat.groups.map(g => g.rate), (none,))
#assert.eq((none-vat.vat, none-vat.total, none-vat.rounding), (d("0"), d("20"), d("0.01")))
#let zero = invoice-totals(items((description: "a", price: 20, vat: 0), (description: "b", price: 10)))
#assert.eq(zero.groups.map(g => g.vat), (d("0"), d("0.81")))

// An amount discount with a rate whose items are free: the largest rate
// takes the remainder, no rate goes below 0.
#let free = invoice-totals(items(
  (description: "a", price: 10, vat: 2.6), (description: "b", price: 10, vat: 3.8),
  (description: "c", price: 10, vat: 0), (description: "d", price: 0)), discount: 10)
#assert(free.groups.all(g => g.base >= d("0")))
#assert.eq(free.groups.map(g => g.base).sum(), d("20"))
#assert.eq(free.discount, d("10"))

// The step as a decimal, as the rates are.
#assert.eq(invoice-totals(items((description: "x", price: "10.02")), rounding: d("0.05")).total, d("10.85"))

#show: swiss.with(title: "Invoice sums")
All invoice sums are right.
