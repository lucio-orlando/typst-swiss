// Summary: compact exam notes.
//
// Two (or more) columns that follow the 12-column grid, small type,
// no title page — just a one-line header strip.

#import "../tokens.typ": resolve, merge, theme, u, pitch, leading, line-gap
#import "../grid.typ": span-row-with
#import "../components.typ": base, content-rules, hrule-with, md, footer-with
#import "../i18n.typ": format-date

// Denser defaults; anything passed in `tokens` still wins.
#let compact = (
  margin: (left: 16mm, right: 10mm, top: 12mm, bottom: 16mm),
  size: (small: 6.5pt, body: 7.5pt, large: 9pt, display: 16pt),
  pitch: (small: 0.75, body: 0.8125, large: 1, display: 1.75),
)

#let _heading(t, it) = {
  let num = if it.numbering != none { counter(heading).display(it.numbering) + h(0.6em) }
  set text(hyphenate: false)
  if it.level == 1 {
    block(above: u(t, 2), below: u(t, 1), sticky: true, {
      hrule-with(t, strength: "regular", below: u(t, 0.75))
      text(size: t.size.large, weight: "bold", fill: t.accent, [#num#it.body])
    })
  } else if it.level == 2 {
    block(above: u(t, 1.25), below: u(t, 0.5), sticky: true, text(weight: "bold", [#num#it.body]))
  } else {
    block(above: u(t, 1), below: u(t, 0.5), sticky: true, text(weight: "bold", fill: t.gray, [#num#it.body]))
  }
}

/// Two-column exam summary.
///
/// - title: content
/// - subtitle: e.g. course / module name
/// - author: content
/// - date: auto (today) | datetime | content | none
/// - columns: number of text columns (2 = two columns of 6 grid columns)
/// - flipped: landscape page
/// - numbering: heading numbering, default none (e.g. "1.1")
/// - tokens, accent: design overrides (merged over the compact defaults)
#let summary(
  title: none,
  subtitle: none,
  author: none,
  date: auto,
  columns: 2,
  flipped: false,
  numbering: none,
  tokens: (:),
  accent: auto,
  body,
) = {
  let t = resolve(merge(compact, tokens), accent: accent)
  set document(
    title: if type(title) == str { title } else { none },
    author: if type(author) == str { author } else { () },
  )
  show: base.with(t)
  show: content-rules.with(t)
  set page(
    flipped: flipped,
    columns: columns,
    footer: footer-with(t, left: md(title), right: md(subtitle)),
  )
  set std.columns(gutter: t.gutter)
  set heading(numbering: numbering)
  show heading: it => _heading(t, it)
  show figure: set align(start)
  show figure.caption: set text(size: t.size.small)
  set par(spacing: line-gap(t, 0.5))
  set list(spacing: leading(t, "body"))

  // Header strip across all columns.
  place(top + left, scope: "parent", float: true, clearance: u(t, 2), {
    set text(hyphenate: false)
    hrule-with(t, strength: "heavy", color: t.accent, below: u(t, 1))
    span-row-with(t,
      (6, text(size: t.size.display, weight: "bold", md(title))),
      (3, if subtitle != none { text(weight: "bold", md(subtitle)) }),
      (3, {
        if author != none { md(author) }
        let d = format-date(t, date)
        if author != none and d != none { linebreak() }
        if d != none { text(fill: t.gray, d) }
      }),
    )
  })

  body
}
