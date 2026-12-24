#import "../../lib.typ": *
// Hidden todos (draft: false) leave no trace on the page: the same
// pages as without them.
#show: report.with(title: "Todos", authors: "Max Muster", toc: false, title-page: false)
= Introduction
#lorem(30) #todo[Check this number.] #lorem(30)
#todo[A whole paragraph to write.]
#lorem(40)
