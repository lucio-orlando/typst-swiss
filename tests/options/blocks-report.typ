#import "../../lib.typ": *
// The content blocks in the report's text area: the quotation indented by
// page-grid columns, the QR code as wide as two, bold quotation style,
// steps with plain entries, a terminal with another prompt.
#show: report.with(title: "Blocks", title-page: false, toc: false)
= Blocks
#quote-block(style: "bold", indent: 2, source: "Josef Müller-Brockmann")[
  The grid system is an aid, not a guarantee.
]
Text after the quotation.
#steps([Open the file.], [Change the colour.], [Build again.])
#terminal(prompt: ">", "> swiss build\nreport.pdf")
#checklist(([Done], true), [Open])
#qr-code("https://typst.app", width: 2)
