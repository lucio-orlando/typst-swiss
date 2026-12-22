// dossier: documents with explicit pages (plain typst gets no page counts),
// sender from the CV data, CV options passed on.
#import "../../lib.typ": *
#let data = (
  name: "Test Person",
  role: "Role",
  contact: (Address: "Street 1, 8000 Zurich", Phone: "+41 00 000 00 00", Email: "test@example.ch", Web: "https://example.ch"),
  sections: ((title: "Experience", entries: ((date: "2024", title: "Job"),)),),
)
#show: dossier.with(
  data: data,
  company: "Firm AG",
  position: "Developer",
  recipient: ("Firm AG", "Street 2", "8001 Zurich"),
  documents: (
    (title: "Reference", file: path("../../examples/dossier/documents/reference.pdf"), pages: 1),
    (title: "Diploma", file: path("../../examples/dossier/documents/diploma.pdf"), pages: (1,)),
  ),
  cv-options: (dates: "inline"),
  tokens: (lang: "de"),
)
Text of the letter.
