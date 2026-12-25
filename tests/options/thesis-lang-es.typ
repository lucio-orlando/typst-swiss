// lang: "es": every label, the date and the numbers in Spanish, here on a
// thesis with contents, abstract, a note and the declaration. Every
// language has every label: a label added without its translation stops
// the build.
#import "../../lib.typ": *
#import "../../src/i18n.typ": strings
#for (lang, table) in strings {
  let missing = strings.en.keys().filter(k => k not in table)
  assert(missing == (), message: lang + " lacks the labels " + repr(missing))
}
#show: thesis.with(
  kind: "Trabajo de fin de grado", title: "La retícula", subtitle: "Lectura y orden",
  authors: "Ana Muster", institution: "Universidad", place: "Zúrich",
  date: datetime(year: 2027, month: 6, day: 14),
  abstract: [Un resumen breve del trabajo.],
  tokens: (lang: "es"),
)
= Introducción
La retícula ordena la página: #format-number(1234.5, decimals: 2, unit: "CHF").
#callout[Cada medida sale de la unidad.]
