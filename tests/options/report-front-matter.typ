#import "../../lib.typ": *
// Front matter: the revision history (the last version on the title
// page), preface and management summary, each under its own heading;
// the status on the title page (report "review", with the draft aids;
// thesis "final").
// modes: one-sided two-sided hang-0
#let mode = sys.inputs.at("swiss-mode", default: "one-sided")
#let mode-args = (two-sided: mode == "two-sided", hang: if mode == "hang-0" { 0 } else { 4 })
#show: report.with(..mode-args, status: "review", title: "Front matter", authors: "Max Muster", toc: true,
  revision-history: (
    (version: "0.9", date: datetime(year: 2026, month: 11, day: 2), author: "Max Muster", change: [First draft for the review]),
    (version: "1.0", date: datetime(year: 2026, month: 12, day: 1), author: ("Max Muster", "Erika Beispiel"), change: [Comments from the review, final figures]),
  ),
  preface: [Why this document exists and who it is for. #lorem(30)],
  management-summary: [The findings in short. #lorem(40)],
)
= Introduction
#lorem(40)
