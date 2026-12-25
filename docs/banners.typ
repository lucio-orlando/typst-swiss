// Banners for the README and the start page of the site, in the language
// of docs/hero.png: the pitch flush left on white, real pages of the
// example documents on a field of the accent colour, whose gaps draw the
// grid in red. Built by `swiss examples` after the example PDFs:
//   typst compile --input banner=how docs/banners.typ docs/banner-how.png
// banner: how (three steps), cv (CV and application), long (reports and
// theses), business (letter, invoice, minutes).
#import "/lib.typ": make-tokens

#let t = make-tokens()
#let W = 256mm
#let H = 128mm
#let edge = 4 * t.unit      // outer margin of the text, 16 mm
#let field = 88mm           // where the accent field starts
#let pw = 40mm              // a page in the mosaic
#let ph = pw * 297 / 210
#let col(n) = 92mm + (n - 1) * (pw + t.gutter)

#let which = sys.inputs.at("banner", default: "how")
#if which not in ("how", "cv", "long", "business") {
  panic("banner: how, cv, long or business, not " + repr(which))
}

#set page(width: W, height: H, margin: 0pt, fill: white,
  background: place(top + left, dx: field, rect(width: W - field, height: H, fill: t.accent)))
#set text(font: t.font, fill: t.ink, size: 12pt, hyphenate: false)
#set par(justify: false, leading: 0.5em, spacing: 0pt)

#let pdf(name) = "/examples/" + name + "/" + name + ".pdf"
// PDF pages are transparent: each lies on a white sheet.
#let sheet(name, x, y, page: 1, width: pw) = place(top + left, dx: x, dy: y,
  box(fill: white, image(pdf(name), page: page, width: width)))
#let below(y, h: ph) = y + h + t.gutter
#let above(y, h: ph) = y - t.gutter - h

// The pitch: the kicker and headline at the top, the details at the foot.
#let pitch(kicker, headline, lead, small) = {
  place(top + left, dx: edge, dy: edge, block(width: 64mm, {
    text(size: 9pt, weight: "bold", fill: t.accent, kicker)
    v(2 * t.unit)
    set par(leading: 0.3em)
    text(size: 25pt, weight: "bold", tracking: -0.01em, headline)
  }))
  place(bottom + left, dx: edge, dy: -edge, block(width: 64mm, {
    line(length: 100%, stroke: t.stroke.heavy + t.accent)
    v(2 * t.unit)
    set text(size: 11pt)
    set par(leading: 0.55em)
    text(weight: "bold", lead)
    v(t.unit)
    text(size: 9pt, fill: t.gray, small)
  }))
}

// A card of text on the field: a terminal or a file, in mono on white.
#let card(x, y, w, h, title, body) = place(top + left, dx: x, dy: y,
  block(width: w, height: h, fill: white, inset: (x: 3mm, y: 3mm), clip: true, {
    text(size: 7pt, weight: "bold", fill: t.gray, title)
    v(2mm)
    set text(font: t.mono, size: 7.5pt)
    set par(leading: 0.62em)
    body
  }))
// A step's number and name, white on the field, over its card.
#let step(x, y, n, name) = place(top + left, dx: x, dy: y, {
  text(size: 25pt, weight: "bold", fill: white, str(n))
  h(2mm)
  text(size: 11pt, weight: "bold", fill: white, name)
})
#let prompt(cmd) = [#text(fill: t.gray)[\$] #text(weight: "bold", cmd)]
#let key(k) = text(fill: t.accent, k)

#if which == "how" {
  pitch([How it works],
    [Write text. Get a finished PDF.],
    [Three commands, one plain text file, and the design is done.],
    [The PDF updates every time you save. Or fill in forms in the browser
      with `swiss ui`.])
  // Three columns of 52 mm on the field: terminal, file, page.
  let cw = 52mm
  let cx(n) = 92mm + (n - 1) * (cw + t.gutter)
  let top = edge + 9mm
  let ch = cw * 297 / 210  // as tall as the page beside them
  step(cx(1), edge - 3mm, 1, [Start])
  card(cx(1), top, cw, ch, [Terminal], {
    prompt[swiss new cv \ #h(1.6em)~/Documents/cv]
    v(4mm)
    text(fill: t.gray)[created ~/Documents/cv \ main.typ, data.yaml]
    v(4mm)
    prompt[cd ~/Documents/cv]
    v(4mm)
    prompt[swiss watch --open]
    v(4mm)
    text(fill: t.gray)[main.pdf, updated \ on every save]
  })
  step(cx(2), edge - 3mm, 2, [Write])
  card(cx(2), top, cw, ch, [data.yaml], {
    [#key[name:] Max Muster \
     #key[role:] Interaction Designer \
     #key[photo:] photo.svg]
    v(3mm)
    [#key[contact:] \
     #h(1em)#key[Email:] max\@example.ch \
     #h(1em)#key[City:] 8000 Zurich]
    v(3mm)
    [#key[sections:] \
     #h(1em)- #key[title:] Experience \
     #h(2em)#key[entries:] \
     #h(2em)- #key[date:] 2021–present \
     #h(3em)#key[title:] Senior Designer \
     #h(3em)#key[org:] Muster AG \
     #h(2em)- #key[date:] 2018–2021 \
     #h(3em)#key[title:] Designer]
  })
  step(cx(3), edge - 3mm, 3, [Read])
  sheet("cv", cx(3), top, width: cw)
} else if which == "cv" {
  pitch([CV and job application],
    [Your CV from one data file.],
    [A photo, one or two columns, as many pages as you need.],
    [The same data makes the application: letter, contents, CV and
      references in one PDF, with `swiss apply "Company"`.])
  let y1 = 22mm
  sheet("cv", col(1), y1)
  sheet("dossier", col(1), above(y1), page: 5)
  sheet("dossier", col(1), below(y1), page: 2)
  let y2 = 8mm
  sheet("cv-sidebar", col(2), y2)
  sheet("dossier", col(2), below(y2), page: 4)
  let y3 = 36mm
  sheet("dossier", col(3), above(y3), page: 3)
  sheet("dossier", col(3), y3, page: 1)
  sheet("letter", col(3), below(y3))
  let y4 = 18mm
  sheet("dossier", col(4), y4, page: 3)
  sheet("dossier", col(4), below(y4), page: 5)
  sheet("cv-sidebar", col(4), above(y4))
} else if which == "long" {
  pitch([Reports and theses],
    [Long documents, done properly.],
    [Title page, contents, chapters, figures, sources and appendix.],
    [Glossary, abbreviations, symbols and index, parts, landscape pages,
      two-sided printing and a PDF/A to hand in.])
  let y1 = 14mm
  sheet("thesis", col(1), y1)
  sheet("thesis", col(1), below(y1), page: 11)
  sheet("thesis", col(1), above(y1), page: 21)
  let y2 = 34mm
  sheet("thesis", col(2), above(y2), page: 7)
  sheet("thesis", col(2), y2, page: 13)
  sheet("thesis", col(2), below(y2), page: 14)
  let y3 = 6mm
  sheet("report", col(3), y3)
  sheet("report", col(3), below(y3), page: 3)
  let y4 = 26mm
  sheet("report", col(4), above(y4), page: 4)
  sheet("thesis", col(4), y4, page: 23)
  sheet("thesis", col(4), below(y4), page: 8)
} else {
  pitch([Letters, invoices, meetings],
    [Swiss formats, ready to send.],
    [Letters and invoices for window envelopes, minutes with action items.],
    [VAT per rate, totals exact to the cent, and the Swiss QR-bill as the
      payment part.])
  let y1 = 18mm
  sheet("letter", col(1), y1)
  sheet("letter", col(1), below(y1), page: 2)
  sheet("minutes", col(1), above(y1), page: 2)
  let y2 = 6mm
  // The invoice large: its QR-bill is the point.
  sheet("invoice", col(2), y2, width: 2 * pw + t.gutter)
  let y4 = 30mm
  sheet("minutes", col(4), above(y4))
  sheet("minutes", col(4), y4)
  sheet("letter", col(4), below(y4), page: 2)
}
