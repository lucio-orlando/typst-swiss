// Poster: A3–A0, the A4 design scaled up with the paper.
//
// All length tokens are multiplied by (short side of the paper / 210mm), so
// an A1 poster has the proportions of an A4 page, only 2.83× larger.

#import "../tokens.typ": resolve, merge, scale-tokens, theme, u, line-gap
#import "../grid.typ": span-row-with
#import "../components.typ": base, content-rules, hrule-with, type-size-with, md
#import "../band.typ": slots, page-band, logo-image
#import "../i18n.typ": format-date

// Short side of the ISO papers a poster is usually printed on.
#let _short-side = (a4: 210mm, a3: 297mm, a2: 420mm, a1: 594mm, a0: 841mm)

// Poster defaults at A4 scale (before scaling).
#let _poster = (
  margin: (left: 20mm, right: 12mm, top: 16mm, bottom: 20mm),
  size: (small: 7.5pt, body: 9.5pt, large: 14pt, display: 34pt),
  pitch: (small: 0.875, body: 1, large: 1.5, display: 3.5),
)

/// Scientific or exhibition poster.
///
/// - title, subtitle: content or markup string
/// - authors: str | content | array of str (joined with commas)
/// - affiliation: institution, department
/// - event, date: shown top right
/// - logo: none | path(..) | image(..). Top left; also `logo` in a header or
///   footer slot
/// - paper: "a3" | "a2" | "a1" (default) | "a0"
/// - landscape: rotate the paper
/// - columns: text columns of the body (default 3; must divide 12 for grid alignment)
/// - footer: none (default) | content for the bottom row (contact, URL, QR
///   code, …) | (left:, middle:, right:) slots
/// - header: none (default) | slots | content, above the head
/// - band: fill the head with the accent colour, white text
/// - numbering: "01" (default) | "1" | none; section numbers, none for plain headings
/// - tokens, accent: design overrides, applied before scaling
#let poster(
  title: none,
  subtitle: none,
  authors: none,
  affiliation: none,
  event: none,
  date: none,
  logo: none,
  paper: "a1",
  landscape: false,
  columns: 3,
  footer: none,
  header: none,
  band: false,
  numbering: "01",
  tokens: (:),
  accent: auto,
  body,
) = {
  assert(paper in _short-side, message: "poster: paper must be one of " + _short-side.keys().join(", "))
  let k = _short-side.at(paper) / 210mm
  let t = scale-tokens(resolve(merge(merge(_poster, tokens), (paper: paper)), accent: accent, logo: logo), k)
  let logo = t.logo
  set document(title: if type(title) == str { title } else { none })
  show: base.with(t)
  show: content-rules.with(t)
  set page(flipped: landscape)

  if type(columns) != int or columns < 1 or calc.rem(t.columns, columns) != 0 {
    panic("poster: columns must divide " + str(t.columns) + " (1, 2, 3, 4 or 6), got " + repr(columns))
  }
  let span = calc.div-euclid(t.columns, columns)
  // The head's right block: one text column, at most 4 grid columns wide,
  // so a one- or two-column poster keeps event and date beside the title.
  let side = calc.min(span, 4)
  set page(
    header: page-band(t, kind: "header", spans: (left: 6, right: 2), slots(header, (first: true), who: "poster", kind: "header")),
    footer: page-band(t, rule: "regular", gap: u(t, 1), fill: t.ink, spans: (left: 6, right: 2), slots(footer, (:), who: "poster")),
    footer-descent: u(t, 1.5),
  )

  // Section headings: accent number and title, hair rule above.
  set heading(numbering: numbering)
  show heading.where(level: 1): it => block(above: u(t, 3), below: u(t, 1.25), sticky: true, {
    hrule-with(t, strength: "hair", below: u(t, 1))
    type-size-with(t, "large", weight: "bold", {
      if it.numbering != none {
        text(fill: t.accent, number-type: "lining", number-width: "tabular", counter(heading).display(it.numbering))
        h(u(t, 1))
      }
      it.body
    })
  })
  show heading.where(level: 2): it => block(above: u(t, 1.5), below: u(t, 0.75), sticky: true, text(weight: "bold", it.body))
  show figure: set align(start)
  show figure.caption: it => block(above: u(t, 0.75), text(size: t.size.small, fill: t.gray, {
    text(weight: "bold", fill: t.ink, it.supplement + " " + it.counter.display(it.numbering))
    [ ]
    it.body
  }))

  // ---- Head
  let fg = if band { white } else { t.ink }
  let soft = if band { white } else { t.gray }
  let head = {
  set text(fill: fg)
  span-row-with(t,
    (calc.min(2 * span, t.columns - side), {
      if logo != none {
        logo-image(logo, u(t, 3), who: "poster")
        v(u(t, 1))
      }
      if affiliation != none { text(weight: "bold", md(affiliation)) }
    }),
    (x: t.columns - side + 1, span: side, body: {
      (
        if event != none { text(weight: "bold", md(event)) },
        if date != none { text(fill: soft, format-date(t, date)) },
      ).filter(x => x != none).join(linebreak())
    }),
  )
  v(u(t, 3))
  if not band { hrule-with(t, strength: "heavy", color: t.accent, below: u(t, 2)) }
  block({
    set text(hyphenate: false)
    type-size-with(t, "display", weight: "bold", fill: fg, md(title))
  })
  if subtitle != none {
    v(u(t, 1))
    span-row-with(t, (t.columns - side, type-size-with(t, "large", fill: soft, md(subtitle))))
  }
  if authors != none {
    v(u(t, 2))
    let a = if type(authors) == array { authors.join(", ") } else { authors }
    span-row-with(t, (t.columns - side, type-size-with(t, "large", fill: fg, md(a))))
  }
  }
  if band {
    // Bleed the band to the page edges, the text stays on the grid.
    pad(left: -t.margin.left, right: -t.margin.right, top: -t.margin.top, block(
      fill: t.accent,
      width: 100%,
      inset: (left: t.margin.left, right: t.margin.right, top: t.margin.top, bottom: u(t, 3)),
      below: u(t, 3),
      head,
    ))
  } else {
    head
    v(u(t, 3))
  }

  // ---- Body
  std.columns(columns, gutter: t.gutter, body)
}
