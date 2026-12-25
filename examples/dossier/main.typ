// Example: job application dossier, with the CV data of the cv example.
// In your own projects use
//   #import "@local/swiss:0.10.0": *
// screenshots: 1-3
#import "../../lib.typ": *

#let data = yaml("../cv/data.yaml")

#show: dossier.with(
  data: data,
  photo: path("../cv/photo.svg"),
  company: "Beispiel AG",
  position: "Interaction Designer",
  recipient: ("Beispiel AG", "Ms Erika Beispiel", "Bahnhofstrasse 99", "3000 Bern"),
  date: datetime(year: 2026, month: 3, day: 14),
  // The two sample documents are built from documents/*.typ.
  documents: (
    (title: "Reference Muster AG", file: path("documents/reference.pdf")),
    (title: "Bachelor diploma", file: path("documents/diploma.pdf")),
  ),
)

Dear Ms Beispiel

Your posting for an Interaction Designer describes the work I enjoy most:
turning complex products into interfaces that are easy to learn. Lorem ipsum
dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor
incididunt ut labore et dolore magna aliqua.

At Muster AG I lead the design system for three product lines and built a
component library with more than 40 building blocks. Ut enim ad minim veniam,
quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo.

I look forward to hearing from you.
