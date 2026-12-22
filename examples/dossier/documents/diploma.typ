// Sample document for the dossier example: a diploma.
#import "../../../lib.typ": *

#show: swiss.with(title: none)

#v(1fr)
#type-size("display", weight: "bold")[Diploma]
#v(4mm)
#type-size("large")[Bachelor of Arts in Visual Communication]

#v(12mm)
#meta-list(
  ("Awarded to", "Max Muster, born 1 April 1994"),
  ("Institution", "Muster University of Applied Sciences, Lucerne"),
  ("Date", "30 June 2016"),
)
#v(2fr)
