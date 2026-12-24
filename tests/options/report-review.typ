// Review aids in draft mode: the status as watermark, comments in the
// margin column, added and removed text, a placeholder and the todo list.
#import "../../lib.typ": *
#show: report.with(title: "Review", authors: "Max Muster", title-page: false,
  status: "review", watermark: auto, todos-list: true)
= Introduction
#lorem(20) #comment(author: "MM")[Is this still true?] #lorem(10)
The grid has #removed[ten] #added[twelve] columns. #todo[Check the figure.]
#lorem(30)
#figure(placeholder(width: 60%, height: 30mm)[Floor plan of the lab], caption: [The lab])
#lorem(40) #todo[A paragraph on the method.]
