#import "../../lib.typ": *
// format-number: Swiss separators with region "ch", a minus sign, units.
#show: swiss.with(title: "Numbers", tokens: (lang: "de", region: "ch"))
#label-row[Umsatz][#format-number(1234567.891, decimals: 2, unit: "CHF")]
#label-row[Veränderung][#format-number(-4.5, decimals: 1, unit: "%")]
#label-row[Gewicht][#format-number(12500, unit: "kg")]
