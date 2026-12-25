// swiss:dossier — job application: cover letter, contents, CV and documents in one PDF
#import "@local/swiss:0.10.0": *

// The CV data, the same file as for the cv template.
#let data = yaml("data.yaml")

#show: dossier.with(
  data: data,
  // photo: path(data.photo),
  company: "Company Ltd",
  position: "Job title",
  recipient: ("Company Ltd", "Ms First Last", "Street 2", "0000 City"),
  // place: "Zurich",                 // default: the town in your address
  date: auto,
  // References, diplomas, …: put the PDFs into documents/ and list them in
  // the order they should appear. swiss build counts their pages.
  documents: (
    // (title: "Reference Company Ltd", file: path("documents/reference.pdf")),
    // (title: "Diploma", file: path("documents/diploma.pdf")),
  ),
  // cv-options: (dates: "inline"),   // one column for job portals (ATS)
  // signature: image("signature.png", height: 12mm),
  // contents: false,                 // no contents page
  tokens: (lang: "en"),
)

Dear Ms Last

Why this position and this company, in two or three short paragraphs.

What you bring: one or two concrete results from your experience.

I look forward to hearing from you.
