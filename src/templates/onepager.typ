// One-pager: fact sheet, project summary, flyer. A4, one page.
//
// Head (kicker, title, lead), then either a sidebar + main column or the
// main text in grid-aligned columns, and a footer row.

#import "../tokens.typ": resolve, u, leading
#import "../grid.typ": span-row-with, check-columns
#import "../components.typ": old-name, fill-of, one-of, base, content-rules, hrule-with, type-size-with, md
#import "../band.typ": slots, page-band, logo-image
#import "../i18n.typ": format-date

/// One-page fact sheet: head, sidebar with key figures, text.
///
/// - kicker: small accent line above the title (category, project number)
/// - title, lead: content or markup string
/// - date: auto | datetime | content | none (shown top right)
/// - logo: none | path(..) | image(..). Top right; also `logo` in a header or
///   footer slot
/// - sidebar: content beside the text (key figures, facts, contact); none
///   (default) for no sidebar
/// - sidebar-side: "left" (default) | "right"
/// - sidebar-columns: grid columns of the sidebar (default 4)
/// - columns: text columns for the main part when there is no sidebar
/// - footer: none (default) | content for the bottom row | (left:, middle:,
///   right:) slots, e.g. (left: [Acme AG], right: page-number)
/// - header: none (default) | slots | content, above the head
/// - head-fill: none (default) | "accent" | "ink": the head on a full-bleed
///   colour field, with white text
/// - meta: ((label, value), ..) or (label: value, ..): facts row under the
///   head (client, duration, team, …), three grid columns per fact
/// - sidebar-fill: none (default) | "tint": a grey field behind the sidebar
/// - tokens, accent: design overrides
/// - equation-numbering: "all" (default) | "labelled" | none.
///   Which equations get a number: all, only those with a label, or none
/// - aside, aside-side, aside-span, aside-fill, band: (old name) stops the build with the new name
#let onepager(
  kicker: none,
  title: none,
  lead: none,
  date: none,
  logo: none,
  sidebar: none,
  sidebar-side: "left",
  sidebar-columns: 4,
  columns: 1,
  footer: none,
  header: none,
  head-fill: none,
  meta: (),
  sidebar-fill: none,
  equation-numbering: "all",
  tokens: (:),
  accent: auto,
  aside: auto,
  aside-side: auto,
  aside-span: auto,
  aside-fill: auto,
  band: auto,
  body,
) = {
  old-name("onepager", "aside", aside, "`sidebar`")
  old-name("onepager", "aside-side", aside-side, "`sidebar-side`")
  old-name("onepager", "aside-span", aside-span, "`sidebar-columns`")
  old-name("onepager", "aside-fill", aside-fill, "`sidebar-fill: \"tint\"` (or `none`)")
  old-name("onepager", "band", band, "`head-fill: \"accent\"` (or `\"ink\"`, `none`)")
  one-of("onepager", "sidebar-side", sidebar-side, ("left", "right"))
  one-of("onepager", "sidebar-fill", sidebar-fill, (none, "none", "tint"))
  one-of("onepager", "head-fill", head-fill, (none, "none", "accent", "ink"))
  if type(sidebar-columns) != int or sidebar-columns < 2 or sidebar-columns > 6 {
    panic("onepager: sidebar-columns must be 2–6, got " + repr(sidebar-columns))
  }
  check-columns("onepager", columns)
  let filled = head-fill in ("accent", "ink")
  let t = resolve(tokens, accent: accent, logo: logo)
  one-of("onepager", "equation-numbering", equation-numbering, ("all", "labelled", none))
  let logo = t.logo
  set document(title: if type(title) == str { title } else { none })
  show: base.with(t)
  show: content-rules.with(t, equations: equation-numbering)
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

  // ---- Head
  let fg = if filled { white } else { t.ink }
  let head = {
    set text(fill: fg)
    span-row-with(t,
      (8, if kicker != none { text(weight: "bold", fill: if filled { white } else { t.accent }, md(kicker)) }),
      (4, align(end, {
        if logo != none {
          logo-image(logo, u(t, 2), who: "onepager")
        } else if date != none {
          text(fill: if filled { white } else { t.gray }, format-date(t, date))
        }
      })),
    )
    if filled { v(u(t, 4)) } else {
      // the accent rule that opens every document (none on a colour field)
      v(u(t, 2))
      hrule-with(t, strength: "heavy", color: t.accent, below: u(t, 2))
    }
    block({
      set text(hyphenate: false)
      span-row-with(t, (11, type-size-with(t, "display", weight: "bold", fill: fg, md(title))))
    })
    if lead != none {
      v(u(t, 1.5))
      span-row-with(t, (9, type-size-with(t, "large", fill: if filled { white } else { t.gray }, md(lead))))
    }
  }
  if filled {
    // Bleed the field to the page edges, the text stays on the grid.
    pad(left: -t.margin.left, right: -t.margin.right, top: -t.margin.top, block(
      fill: fill-of(t, head-fill),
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
  if sidebar != none {
    let tinted = sidebar-fill == "tint"
    let a = block(width: 100%, fill: fill-of(t, sidebar-fill), inset: if tinted { u(t, 1) } else { 0pt }, {
      set text(size: t.size.small)
      set par(leading: leading(t, "small"))  // small text on its own pitch
      sidebar
    })
    let rest = t.columns - sidebar-columns
    if sidebar-side == "right" {
      span-row-with(t, (rest, body), (sidebar-columns, a))
    } else {
      span-row-with(t, (sidebar-columns, a), (rest, body))
    }
  } else if columns > 1 {
    std.columns(columns, gutter: t.gutter, body)
  } else {
    body
  }
}
