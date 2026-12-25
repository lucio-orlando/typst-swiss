// Minutes in German: an agenda given as a list, more rows in the head,
// action items without a date or a person, and the table at the end.
#import "../../lib.typ": *
#show: minutes.with(
  title: "Vorstandssitzung",
  date: datetime(year: 2027, month: 3, day: 2),
  time: "18:30",
  place: "Bern",
  attendees: "A. Meier",
  absent: ("B. Rossi", "C. Favre"),
  meta: (Leitung: "A. Meier", Protokoll: "D. Keller"),
  agenda: ("Begrüssung", "Jahresrechnung", "Varia"),
  numbering: "1.1",
  tokens: (lang: "de"),
)
= Begrüssung
#lorem(12)
#decision[Die Traktandenliste wird genehmigt.]
= Jahresrechnung
== Bericht der Revision
#lorem(20)
#action(person: ("A. Meier", "D. Keller"))[Den Bericht an alle Mitglieder senden.]
#action(due: "Ende März")[Die Rechnung im Archiv ablegen.]
= Varia
#action(person: "B. Rossi", due: datetime(year: 2027, month: 4, day: 30))[Den Raum für die Generalversammlung reservieren.]
