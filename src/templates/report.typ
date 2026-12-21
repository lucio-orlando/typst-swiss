// Report / thesis / project paper.
//
// Body text runs in columns (hang+1)..12. Heading numbers, figure captions
// and running heads hang out into columns 1..hang — the classic Swiss
// margin column.

#import "../tokens.typ": resolve, theme, u, pitch, leading, line-gap
#import "../grid.typ": span-row-with, hang-relative, hang-width, hang-row
#import "../components.typ": base, hrule-with, type-size-with, md, footer-with
#import "../i18n.typ": str-for, format-date

// ---- Pieces that need the page width (always used in context) -------------

#let _hang(t, n, side, body) = context hang-row(t, n, side, body, page.width)

#let _full(t, n, body) = context pad(left: -hang-width(t, n, page.width), body)

// ---- Title page -----------------------------------------------------------

#let _authors(t, authors) = {
  if authors == none { return none }
  if type(authors) != array { authors = (authors,) }
  authors
    .map(a => if type(a) == dictionary {
      let extra = a.at("affiliation", default: a.at("email", default: none))
      if extra != none { [#a.name \ #text(fill: t.gray, extra)] } else { a.name }
    } else { a })
    .join(parbreak())
}

#let _logo(logo, height) = {
  if logo == none { none }
  else if type(logo) == content { logo }
  else if type(logo) == str { panic("report: pass the logo as path(\"" + logo + "\") or image(..)") }
  else { image(logo, height: height) }
}

#let _title-page(t, title, subtitle, authors, institution, date, logo, abstract) = {
  page(margin: t.margin, header: none, footer: none, {
    set text(hyphenate: false)
    // Top band: logo left, institution right.
    span-row-with(t,
      (3, _logo(logo, u(t, 3))),
      (x: 4, span: 9, body: if institution != none {
        type-size-with(t, "small", weight: "bold", md(institution))
      }),
    )
    v(u(t, 14))
    hrule-with(t, strength: "heavy", color: t.accent, below: u(t, 2))
    span-row-with(t, (12, {
      type-size-with(t, "display", weight: "bold", par(md(title)))
      if subtitle != none {
        v(u(t, 1))
        type-size-with(t, "large", fill: t.gray, par(md(subtitle)))
      }
    }))
    if abstract != none {
      v(u(t, 4))
      span-row-with(t,
        (3, text(weight: "bold", str-for(t, "abstract"))),
        (8, md(abstract)),
      )
    }
    v(1fr)
    hrule-with(t, strength: "regular", below: u(t, 1))
    let meta = ()
    let names = {
      set par(spacing: line-gap(t, 0.5))
      _authors(t, authors)
    }
    if authors != none and authors != () {
      meta.push((str-for(t, "authors"), names))
    }
    if institution != none { meta.push((str-for(t, "institution"), md(institution))) }
    if date != none { meta.push((str-for(t, "date"), format-date(t, date))) }
    span-row-with(t, ..meta.map(((key, value)) => (3, {
      text(size: t.size.small, fill: t.gray, key)
      linebreak()
      value
    })))
  })
}

// ---- Styling of model elements --------------------------------------------

#let _heading(t, hang, it) = {
  let num = if it.numbering != none { counter(heading).display(it.numbering) }
  if it.level == 1 {
    block(above: u(t, 4), below: line-gap(t, 1), sticky: true, {
      _full(t, hang, hrule-with(t, strength: "regular", below: u(t, 1)))
      set text(hyphenate: false)
      _hang(t, hang,
        type-size-with(t, "large", weight: "bold", fill: t.accent, num),
        type-size-with(t, "large", weight: "bold", it.body),
      )
    })
  } else {
    block(above: u(t, 2.5), below: line-gap(t, 0.5), sticky: true, {
      set text(hyphenate: false)
      _hang(t, hang,
        text(weight: "bold", fill: if it.level == 2 { t.ink } else { t.gray }, num),
        text(weight: "bold", it.body),
      )
    })
  }
}

#let _caption(t, it) = {
  set text(size: t.size.small, hyphenate: false)
  set par(leading: leading(t, "small"))
  if it.caption != none {
    text(weight: "bold", [#it.supplement #context it.counter.display(it.numbering)])
    linebreak()
    it.caption.body
  }
}

#let _figure(t, hang, it) = {
  block(above: line-gap(t, 1), below: line-gap(t, 1), breakable: it.kind == table, {
    set align(start)
    _hang(t, hang, _caption(t, it), it.body)
  })
}

#let _outline-entry(t, it) = {
  let is-heading = it.element.func() == heading
  let top = is-heading and it.level == 1
  let num-col = if is-heading { 3em } else { 6em }
  block(above: if top { u(t, 1.5) } else { line-gap(t, 0) }, below: 0pt,
    link(it.element.location(), grid(
      columns: (num-col, 1fr, 3em),
      column-gutter: 0pt,
      text(weight: if top { "bold" } else { "regular" }, fill: if top { t.accent } else { t.gray }, it.prefix()),
      text(weight: if top { "bold" } else { "regular" }, it.body()),
      align(end, text(number-width: "tabular", it.page())),
    )),
  )
}

// ---- Appendix ---------------------------------------------------------------

/// Switch to appendix numbering: `#show: appendix` (or use the template's
/// `appendix:` argument). Headings become "A", "A.1", …
#let _appendix(body, title: auto, pagebreak: true) = context {
  let t = theme.get()
  if pagebreak { std.pagebreak(weak: true) }
  counter(heading).update(0)
  set heading(numbering: "A.1", supplement: str-for(t, "appendix"))
  let tl = if title == auto { str-for(t, "appendix") } else { title }
  if tl != none {
    heading(numbering: none, outlined: true, tl)
  }
  body
}

// ---- Template -------------------------------------------------------------

/// Report, thesis, project paper.
///
/// - title, subtitle: content or markup string
/// - authors: string | array of strings | array of (name:, affiliation:)
/// - institution: content
/// - date: auto (today) | datetime | content | none
/// - logo: none | path("logo.svg") | image(..)
/// - abstract: content shown on the title page
/// - title-page: bool
/// - toc: bool; toc-depth: int
/// - figures-list, tables-list: bool (list of figures / tables)
/// - numbering: heading numbering pattern, default "1.1"
/// - bibliography: none | path("refs.bib") | bibliography(..)
/// - citation-style: any Typst/CSL style name, default "ieee"
/// - appendix: content placed after the bibliography with A.1 numbering
/// - hang: number of columns for the hanging margin (default 4)
/// - chapter-pagebreak: start every level-1 heading on a new page
/// - tokens, accent: design overrides
#let report(
  title: none,
  subtitle: none,
  authors: (),
  institution: none,
  date: auto,
  logo: none,
  abstract: none,
  title-page: true,
  toc: true,
  toc-depth: 2,
  figures-list: false,
  tables-list: false,
  numbering: "1.1",
  bibliography: none,
  citation-style: "ieee",
  appendix: none,
  hang: 4,
  chapter-pagebreak: false,
  tokens: (:),
  accent: auto,
  body,
) = {
  let t = resolve(tokens, accent: accent)
  let authors-plain = if type(authors) == array {
    authors.map(a => if type(a) == dictionary { a.name } else { a })
  } else { (authors,) }
  set document(
    title: if type(title) == str { title } else { none },
    author: authors-plain.filter(a => type(a) == str),
  )
  show: base.with(t)

  // Body in columns hang+1..12.
  let margin = t.margin + (left: t.margin.left + hang-relative(t, hang))
  set page(
    margin: margin,
    header: context {
      if counter(page).get().first() <= 1 { return }
      // Chapter starting on this page, else the last one before it.
      let all = query(heading.where(level: 1)).filter(h => h.outlined)
      let pg = here().page()
      let on-page = all.filter(h => h.location().page() == pg)
      let before = all.filter(h => h.location().page() < pg)
      let current = if on-page.len() > 0 { on-page.first().body }
        else if before.len() > 0 { before.last().body }
      set text(size: t.size.small, fill: t.gray)
      _full(t, hang, {
        span-row-with(t,
          (hang, text(weight: "bold", fill: t.ink, md(title))),
          (12 - hang, current),
        )
        hrule-with(t, strength: "hair", above: u(t, 0.5))
      })
    },
    footer: _full(t, hang, footer-with(t, left: none, right: none, numbering: "1")),
  )

  // Headings
  set heading(numbering: numbering)
  show heading: it => _heading(t, hang, it)
  show heading.where(level: 1): it => {
    if chapter-pagebreak { pagebreak(weak: true) }
    it
  }

  // Figures, tables, code
  set figure(gap: 0pt)
  show figure: it => _figure(t, hang, it)
  show figure.where(kind: table): set figure.caption(position: top)
  set table(
    inset: (left: 0pt, right: t.gutter, y: u(t, 0.5)),
    stroke: (x, y) => (
      top: if y == 0 { 0.75pt + t.ink } else if y == 1 { 0.75pt + t.ink } else { 0.5pt + t.rule },
      bottom: 0.75pt + t.ink,
    ),
    align: start,
  )
  show table.cell.where(y: 0): set text(weight: "bold")
  show raw.where(block: true): it => block(
    width: 100%,
    fill: t.tint,
    inset: (x: u(t, 1), y: u(t, 1)),
    {
      set par(leading: u(t, 0.875) - t.cap * t.size.small)
      it
    },
  )
  show raw.where(block: false): box.with(fill: t.tint, inset: (x: 2pt), outset: (y: 2pt))

  // Equations: left-aligned, numbered at the right edge.
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set align(start)
  show math.equation: set text(font: t.math)

  // Footnotes
  set footnote.entry(
    separator: line(length: 25%, stroke: 0.5pt + t.rule),
    clearance: u(t, 1),
    gap: u(t, 0.5),
    indent: 0pt,
  )
  show footnote.entry: set text(size: t.size.small)
  show footnote.entry: set par(leading: leading(t, "small"))

  // Outlines
  set outline(indent: 0pt)
  show outline.entry: it => _outline-entry(t, it)

  // Bibliography
  set std.bibliography(style: citation-style, title: str-for(t, "bibliography"))
  show std.bibliography: set text(size: t.size.small)
  show std.bibliography: set par(leading: leading(t, "small"))
  // Citation styles rely on italics for titles; keep them there.
  show std.bibliography: it => {
    show emph: e => text(style: "italic", e.body)
    it
  }

  // ---- Front matter
  if title-page {
    _title-page(t, title, subtitle, authors, institution, date, logo, abstract)
    counter(page).update(1)
  }
  if toc {
    outline(title: str-for(t, "contents"), depth: toc-depth)
  }
  if figures-list {
    outline(title: str-for(t, "figures"), target: figure.where(kind: image))
  }
  if tables-list {
    outline(title: str-for(t, "tables"), target: figure.where(kind: table))
  }
  if toc or figures-list or tables-list { pagebreak(weak: true) }

  // ---- Main matter
  body

  // ---- Back matter
  if bibliography != none {
    if type(bibliography) == content { bibliography } else { std.bibliography(bibliography) }
  }
  if appendix != none {
    // `appendix` is the argument here; the function is `_appendix`.
    _appendix(appendix)
  }
}

/// Public name of the appendix switch: `#show: appendix`.
#let appendix = _appendix
