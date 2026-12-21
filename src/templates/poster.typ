// Poster: A3–A0, the A4 design scaled up with the paper.
//
// All length tokens are multiplied by (short side of the paper / 210mm), so
// an A1 poster has the proportions of an A4 page, only 2.83× larger.

#import "../tokens.typ": resolve, merge, scale-tokens, theme, u, line-gap
#import "../grid.typ": span-row-with
#import "../components.typ": base, content-rules, hrule-with, type-size-with, md
#import "../i18n.typ": format-date

// Short side of the ISO papers a poster is usually printed on.
#let _short-side = (a4: 210mm, a3: 297mm, a2: 420mm, a1: 594mm, a0: 841mm)

// Poster defaults at A4 scale (before scaling).
#let _poster = (
  margin: (left: 16mm, right: 16mm, top: 16mm, bottom: 20mm),
  size: (small: 7.5pt, body: 9.5pt, large: 14pt, display: 34pt),
  pitch: (small: 0.875, body: 1, large: 1.5, display: 3.5),
)

/// Scientific or exhibition poster.
///
/// - title, subtitle: content or markup string
/// - authors: str | content | array of str (joined with commas)
/// - affiliation: institution, department
/// - event, date: shown top right
/// - logo: path(..) | image(..), top left
/// - paper: "a3" | "a2" | "a1" (default) | "a0"
/// - landscape: rotate the paper
/// - columns: text columns of the body (default 3; must divide 12 for grid alignment)
/// - footer: content for the bottom row (contact, URL, QR code, …)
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
  tokens: (:),
  accent: auto,
  body,
) = {
  assert(paper in _short-side, message: "poster: paper must be one of " + _short-side.keys().join(", "))
  let k = _short-side.at(paper) / 210mm
  let t = scale-tokens(resolve(merge(merge(_poster, tokens), (paper: paper)), accent: accent), k)
  set document(title: if type(title) == str { title } else { none })
  show: base.with(t)
  show: content-rules.with(t)
  set page(flipped: landscape)

  let span = calc.div-euclid(t.columns, columns)
  let footer-row = {
    hrule-with(t, below: u(t, 1))
    set text(size: t.size.small)
    footer
  }
  set page(footer: if footer != none { footer-row }, footer-descent: u(t, 1.5))

  // Section headings: accent number and title, hair rule above.
  set heading(numbering: "01")
  show heading.where(level: 1): it => block(above: u(t, 3), below: u(t, 1.25), sticky: true, {
    hrule-with(t, strength: "hair", below: u(t, 1))
    type-size-with(t, "large", weight: "bold", {
      if it.numbering != none {
        text(fill: t.accent, counter(heading).display(it.numbering))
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
  span-row-with(t,
    (2 * span, {
      if logo != none {
        if type(logo) == content { logo } else { image(logo, height: u(t, 3), alt: "Logo") }
        v(u(t, 1))
      }
      if affiliation != none { text(weight: "bold", md(affiliation)) }
    }),
    (x: t.columns - span + 1, span: span, body: {
      if event != none { text(weight: "bold", md(event)) }
      if date != none { linebreak(); text(fill: t.gray, format-date(t, date)) }
    }),
  )
  v(u(t, 3))
  hrule-with(t, strength: "heavy", color: t.accent, below: u(t, 2))
  block({
    set text(hyphenate: false)
    type-size-with(t, "display", weight: "bold", md(title))
  })
  if subtitle != none {
    v(u(t, 1))
    span-row-with(t, (t.columns - span, type-size-with(t, "large", fill: t.gray, md(subtitle))))
  }
  if authors != none {
    v(u(t, 2))
    let a = if type(authors) == array { authors.join(", ") } else { authors }
    span-row-with(t, (t.columns - span, type-size-with(t, "large", md(a))))
  }
  v(u(t, 3))

  // ---- Body
  std.columns(columns, gutter: t.gutter, body)
}
