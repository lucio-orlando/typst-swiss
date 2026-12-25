// worksheet variant with a long head: subject, course, a long date and a
// duration leave no room for the variant on the same line, so it stands on
// a line of its own under the date, whole ("Variant B", never "Vari-ant").
#import "../../lib.typ": *
#show: worksheet.with(
  title: "Grids", subject: "Typography", course: "Class 3b", variant: "B",
  date: datetime(year: 2027, month: 9, day: 30), duration: "45 min",
)

#exercise(points: 1, title: [Columns])[How many columns has the grid?]
