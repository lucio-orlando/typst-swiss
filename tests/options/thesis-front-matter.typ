#import "../../lib.typ": *
// Front matter: preface and management summary, each under its own
// heading before the contents.
// modes: one-sided two-sided hang-0
#let mode = sys.inputs.at("swiss-mode", default: "one-sided")
#let mode-args = (two-sided: mode == "two-sided", hang: if mode == "hang-0" { 0 } else { 4 })
#show: thesis.with(..mode-args, title: "Front matter", authors: "Max Muster", declaration: none,
  preface: [Why this document exists and who it is for. #lorem(30)],
  management-summary: [The findings in short. #lorem(40)],
)
= Introduction
#lorem(40)
