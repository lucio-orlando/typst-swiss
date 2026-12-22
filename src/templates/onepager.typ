// One-pager: fact sheet, project summary, flyer. A4, one page.
//
// Head (kicker, title, lead), then either a sidebar + main column or the
// main text in grid-aligned columns, and a footer row.

#import "../tokens.typ": resolve, theme, u, line-gap, leading
#import "../grid.typ": span-row-with
#import "../components.typ": one-of, base, content-rules, hrule-with, type-size-with, md
#import "../band.typ": slots, page-band, logo-image
#import "../i18n.typ": format-date

/// One-page fact sheet: head, sidebar with key figures, text.
///
/// - kicker: small accent line above the title (category, project number)
/// - title, lead: content or markup string
/// - date: auto | datetime | content | none (shown top right)
/// - logo: none | path(..) | image(..). Top right; also `logo` in a header or
///   footer slot
/// - aside: sidebar content (key figures, facts, contact); none = no sidebar
/// - aside-span: sidebar width in grid columns (default 4)
/// - aside-side: "left" (default) | "right"
/// - columns: text columns for the main part when there is no sidebar
/// - footer: none (default) | content for the bottom row | (left:, middle:,
///   right:) slots, e.g. (left: [Acme AG], right: page-number)
/// - header: none (default) | slots | content, above the head
/// - band: fill the head with the accent colour, white text
/// - meta: ((label, value), ..) or (label: value, ..): facts row under the
///   head (client, duration, team, …), three grid columns per fact
/// - aside-fill: grey tint behind the sidebar
/// - tokens, accent: design overrides
#let onepager(
  kicker: none,
  title: none,
  lead: none,
  date: none,
  logo: none,
  aside: none,
  aside-span: 4,
  aside-side: "left",
  columns: 1,
  footer: none,
  header: none,
  band: false,
  meta: (),
  aside-fill: false,
  tokens: (:),
  accent: auto,
  body,
) = {
  let t = resolve(tokens, accent: accent, logo: logo)
  let logo = t.logo
  one-of("onepager", "aside-side", aside-side, ("left", "right"))
  set document(title: if type(title) == str { title } else { none })
  show: base.with(t)
  show: content-rules.with(t)
  set page(
    header: page-band(t, kind: "header", spans: (left: 6, right: 2), slots(header, (first: true), who: "onepager", kind: "header")),
    footer: page-band(t, gap: u(t, 1), spans: (left: 6, right: 2), slots(footer, (:), who: "onepager")),
    footer-descent: u(t, 2),
  )

  // Headings: bold, accent rule above; level 2 bold only.
  show heading.where(level: 1): it => block(above: u(t, 3), below: u(t, 1), sticky: true, {
    hrule-with(t, strength: "regular", color: t.accent, below: u(t, 1))
    text(weight: "bold", it.body)
  })
  show heading.where(level: 2): it => block(above: u(t, 2), below: u(t, 0.5), sticky: true, text(weight: "bold", it.body))
  show figure: set align(start)
  show figure.caption: set text(size: t.size.small, fill: t.gray)

  // ---- Head
  let fg = if band { white } else { t.ink }
  let head = {
    set text(fill: fg)
    span-row-with(t,
      (8, if kicker != none { text(weight: "bold", fill: if band { white } else { t.accent }, md(kicker)) }),
      (4, align(end, {
        if logo != none {
          logo-image(logo, u(t, 2), who: "onepager")
        } else if date != none {
          text(fill: if band { white } else { t.gray }, format-date(t, date))
        }
      })),
    )
    v(u(t, 4))
    block({
      set text(hyphenate: false)
      span-row-with(t, (11, type-size-with(t, "display", weight: "bold", fill: fg, md(title))))
    })
    if lead != none {
      v(u(t, 1.5))
      span-row-with(t, (9, type-size-with(t, "large", fill: if band { white } else { t.gray }, md(lead))))
    }
  }
  if band {
    // Bleed the band to the page edges, the text stays on the grid.
    pad(left: -t.margin.left, right: -t.margin.right, top: -t.margin.top, block(
      fill: t.accent,
      width: 100%,
      inset: (left: t.margin.left, right: t.margin.right, top: t.margin.top, bottom: u(t, 3)),
      below: u(t, 4),
      head,
    ))
  } else {
    head
    v(u(t, 2))
    hrule-with(t, strength: "heavy", below: u(t, if meta.len() > 0 { 1 } else { 3 }))
  }

  // ---- Facts row
  let facts = if type(meta) == dictionary { meta.pairs() } else { meta }
  if facts.len() > 0 {
    span-row-with(t, row-gutter: u(t, 1), ..facts.map(((k, v)) => (3, {
      set par(leading: leading(t, "small"))
      text(size: t.size.small, fill: t.gray, k)
      linebreak()
      text(weight: "bold", md(v))
    })))
    v(u(t, 1))
    hrule-with(t, strength: "regular", below: u(t, 3))
  }

  // ---- Body
  if aside != none {
    let a = block(width: 100%, fill: if aside-fill { t.tint }, inset: if aside-fill { u(t, 1) } else { 0pt }, {
      set text(size: t.size.small)
      aside
    })
    let rest = t.columns - aside-span
    if aside-side == "right" {
      span-row-with(t, (rest, body), (aside-span, a))
    } else {
      span-row-with(t, (aside-span, a), (rest, body))
    }
  } else if columns > 1 {
    std.columns(columns, gutter: t.gutter, body)
  } else {
    body
  }
}
