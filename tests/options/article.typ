// Article in one column, in German: the margin column holds the heading
// numbers, captions and the footnotes as sidenotes; authors as names, no
// subtitle, a short title for the running head, a theorem.
#import "../../lib.typ": *
#show: article.with(
  title: "Raster und Lesbarkeit in langen Dokumenten",
  short-title: "Raster und Lesbarkeit",
  authors: ("Erika Beispiel", "Max Muster", "Anna Meier"),
  date: datetime(year: 2027, month: 2, day: 8),
  abstract: [#lorem(40)],
  keywords: "Raster",
  footnotes: "margin",
  equation-numbering: "labelled",
  tokens: (lang: "de"),
)
= Einleitung
#lorem(60)#footnote[Eine Anmerkung in der Randspalte.] #lorem(30)
#figure(placeholder(height: 24mm)[Abbildung], caption: [Die Legende steht in der Randspalte.])
#theorem(title: "Zeilenlänge")[Eine Zeile fasst etwa zwei Alphabete.]
= Methode
== Material
#lorem(80)
$ v = n / t $ <speed>
Nach @speed ist die Geschwindigkeit … #lorem(120)
