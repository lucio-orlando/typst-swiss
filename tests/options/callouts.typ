#import "../../lib.typ": *
// callout(type: ..): a label in the document language and the weight of
// the bar; no icons, no colour per type. Without a type as before.
#show: swiss.with(title: "Callouts", tokens: (lang: "de"))
#callout(title: "Ohne Typ")[Wie bisher: der Titel fett, der schwere Balken.]
#callout(type: "note")[Ein Hinweis mit dem regulären Balken.]
#callout(type: "tip", title: "Kürzer schreiben")[Ein Tipp mit Titel.]
#callout(type: "example")[Ein Beispiel.]
#callout(type: "important")[Wichtig: der schwere Balken.]
#callout(type: "warning", title: "Zuerst sichern")[Eine Warnung mit Titel.]
