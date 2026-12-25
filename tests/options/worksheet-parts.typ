// worksheet in parts, variant B: the exercises change places only within
// their part; the headings and the closing text stay where they are, and
// each heading has more space above it than between two exercises.
#import "../../lib.typ": *
#show: worksheet.with(title: "Parts", variant: "B", date: datetime(year: 2027, month: 3, day: 1))
= Part 1
#exercise(points: 1, title: [One])[First.]
#exercise(points: 1, title: [Two])[Second.]
#exercise(points: 1, title: [Three])[Third.]
= Part 2
#exercise(points: 2, title: [Four])[Fourth.]
#exercise(points: 2, title: [Five])[Fifth.]
*End of the exam.*
