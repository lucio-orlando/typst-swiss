// modes: one-sided two-sided
// The draft of a thesis: watermark on mirrored pages, comments in the
// margin column on the outside, the todo list in the front matter.
#import "../../lib.typ": *
#show: thesis.with(title: "Review", authors: "Max Muster", status: "draft", watermark: auto,
  todos-list: true, two-sided: sys.inputs.at("swiss-mode", default: "") == "two-sided")
= Introduction
#lorem(60) #comment[A comment without an author.] #lorem(40) #todo[Sources for this.]
#pagebreak()
#lorem(50) #added[A new sentence.] #removed[An old sentence.] #lorem(30)
