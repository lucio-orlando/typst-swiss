// The same review marks outside the draft: added text stays, removed text,
// comments and the todo list are gone; a watermark of its own.
#import "../../lib.typ": *
#show: report.with(title: "Clean", authors: "Max Muster", title-page: false,
  watermark: "Confidential", todos-list: true)
= Introduction
#lorem(20) #comment(author: "MM")[Is this still true?] #lorem(10)
The grid has #removed[ten] #added[twelve] columns.
#lorem(30)
#figure(placeholder()[Floor plan], caption: [The lab])
