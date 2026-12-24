// Banner for the top of the README: real pages of the example documents,
// set on a grid next to a short pitch. Built by `swiss examples` after the
// example PDFs, as docs/hero.png.
#import "/lib.typ": make-tokens

#let t = make-tokens()
#let W = 256mm
#let H = 128mm
#let edge = 4 * t.unit // outer margin of the text, 16 mm

// The pages lie on a field of the accent colour, so their gutters draw the
// grid in red; the text sits on white.
#set page(width: W, height: H, margin: 0pt, fill: white,
  background: place(top + left, dx: 88mm, rect(width: W - 88mm, height: H, fill: t.accent)))
#set text(font: t.font, fill: t.ink, size: 12pt, hyphenate: false)
#set par(justify: false, leading: 0.5em, spacing: 0pt)

// Pages: four columns of 40 mm with a 4 mm gutter, starting at x = 92 mm.
#let pw = 40mm
#let ph = pw * 297 / 210
#let col(n) = 92mm + (n - 1) * (pw + t.gutter)
#let pdf(name, page: 1) = "/examples/" + name + "/" + name + ".pdf"
#let sheet(name, n, y, page: 1, width: pw) = place(top + left, dx: col(n), dy: y,
  // PDF pages are transparent: lay each on a white sheet.
  box(fill: white, image(pdf(name), page: page, width: width)))
#let below(y, h: ph) = y + h + t.gutter
#let above(y) = y - t.gutter - ph

// Column 1: a report, framed by thesis pages.
#let y1 = edge
#sheet("thesis", 1, above(y1), page: 14)
#sheet("report", 1, y1)
#sheet("thesis", 1, below(y1), page: 11)

// Column 2: the CV, a summary above, a free layout below.
#let y2 = 40mm
#sheet("summary", 2, above(y2))
#sheet("cv", 2, y2)
#sheet("blank", 2, below(y2))

// Columns 3–4: a slide across both, letter and poster above it.
#let sh = (2 * pw + t.gutter) * 9 / 16
#let ys = H - edge - sh
#let y3 = ys - t.gutter - ph
#sheet("letter", 3, y3)
#sheet("poster", 4, y3)
#sheet("slides", 3, ys, width: 2 * pw + t.gutter)
#sheet("worksheet", 3, below(ys, h: sh))
#sheet("onepager", 4, below(ys, h: sh))

// The pitch, flush left in the first 64 mm.
#place(top + left, dx: edge, dy: edge, block(width: 64mm, {
  text(size: 9pt, weight: "bold", fill: t.accent)[typst-swiss]
  v(2 * t.unit)
  set par(leading: 0.3em)
  text(size: 25pt, weight: "bold", tracking: -0.01em)[
    Swiss Style documents from plain text.
  ]
}))

#place(bottom + left, dx: edge, dy: -edge, block(width: 64mm, {
  line(length: 100%, stroke: t.stroke.heavy + t.accent)
  v(2 * t.unit)
  set text(size: 11pt)
  set par(leading: 0.55em)
  text(weight: "bold")[CV, job application, letter, report, thesis, slides,
    poster, one-pager, worksheet, summary, or your own layout.]
  v(t.unit)
  text(size: 9pt, fill: t.gray)[One grid, one typeface, one accent colour.
    In English, German, French and Italian. Free, made with Typst.]
}))
