// Letter, Swiss format (SN 010 130) for C5/C6 window envelopes.
//
// The recipient block snaps to the grid column that lies inside the
// envelope window: column 7 for a right window, column 1 for a left one.

#import "../tokens.typ": resolve, theme, u, pitch, leading, line-gap
#import "../grid.typ": span-row-with, span-width
#import "../components.typ": base, hrule-with, type-size-with, md, auto-link, footer-with
#import "../i18n.typ": str-for, format-date

// Window geometry measured from the top-left paper corner (KOMA-Script
// SN.lco / SNleft.lco). `top` is the top edge of the window area,
// `ref` the position of the place/date line.
#let windows = (
  right: (top: 45mm, left: 112mm, width: 90mm, height: 45mm, ref: 98.5mm, column: 7),
  left: (top: 35.5mm, left: 20mm, width: 100mm, height: 45mm, ref: 89mm, column: 1),
)

#let _lines(value) = {
  if value == none { () }
  else if type(value) == array { value.map(md) }
  else if type(value) == str { value.split("\n").map(md) }
  else { (value,) }
}

#let _contact-pairs(contact) = {
  if contact == none { () }
  else if type(contact) == dictionary { contact.pairs() }
  else { contact.map(c => (c.label, c.value)) }
}

// Letterhead: name | address | contact, in small type on one grid row.
#let _letterhead(t, sender) = {
  set text(size: t.size.small, hyphenate: false)
  set par(leading: leading(t, "small"), spacing: leading(t, "small"))
  let name = sender.at("name", default: none)
  let addr = _lines(sender.at("address", default: none))
  let contact = _contact-pairs(sender.at("contact", default: none))
  let column(pairs) = grid(
    columns: (auto, 1fr),
    column-gutter: 0.75em,
    row-gutter: leading(t, "small"),
    ..pairs.map(((k, v)) => (text(fill: t.gray, k), auto-link(v))).flatten(),
  )
  hrule-with(t, strength: "heavy", color: t.accent, below: u(t, 1))
  span-row-with(t,
    (3, text(size: t.size.large, weight: "bold", md(name))),
    (x: 7, span: 3, body: addr.join(linebreak())),
    (x: 10, span: 3, body: column(contact)),
  )
}

#let _address(t, win, recipient, return-address) = {
  set text(hyphenate: false)
  if return-address != none {
    block(below: u(t, 1), text(size: t.size.small, fill: t.gray, return-address))
  }
  _lines(recipient).join(linebreak())
}

/// Letter for Swiss C5/C6 window envelopes.
///
/// - sender: (name:, address: lines, contact: dict | list of {label, value})
/// - recipient: lines (array or string with newlines) or content
/// - place, date: "Zurich", auto (today) | datetime | content
/// - subject: bold subject line
/// - closing: e.g. "Kind regards"
/// - signature: none | image(..) | content (space above the name)
/// - signer: name under the closing (defaults to sender.name)
/// - enclosures: array of strings
/// - window: "right" | "left"
/// - window-geometry: dictionary overriding entries of `windows.at(window)`
/// - return-address: auto (built from sender) | none | content
/// - fold-marks: bool
/// - tokens, accent: design overrides
#let letter(
  sender: (:),
  recipient: (),
  place: none,
  date: auto,
  subject: none,
  closing: none,
  signature: none,
  signer: auto,
  enclosures: (),
  window: "right",
  window-geometry: (:),
  return-address: auto,
  fold-marks: true,
  tokens: (:),
  accent: auto,
  body,
) = {
  let t = resolve(tokens, accent: accent)
  assert(window in windows, message: "letter: window must be \"right\" or \"left\"")
  let win = windows.at(window) + window-geometry
  let name = sender.at("name", default: none)

  set document(title: if type(subject) == str { subject } else { none })
  show: base.with(t)
  set page(
    footer: footer-with(t, left: md(name), right: if type(subject) == str { subject }, hide-single: true),
    background: if fold-marks {
      context if counter(page).get().first() == 1 {
        for y in (105mm, 210mm) {
          std.place(dx: 4mm, dy: y, line(length: 4mm, stroke: 0.5pt + t.rule))
        }
      }
    },
  )

  let ret = if return-address == auto {
    let addr = _lines(sender.at("address", default: none))
    if name != none { (md(name),) + addr } else { addr }.join(", ")
  } else { return-address }

  // ---- First page: absolutely positioned parts
  context {
    let m = t.margin
    let total = page.width - m.left - m.right
    let col-x(c) = span-width(t, c - 1, total) + if c > 1 { t.gutter } else { 0pt }

    std.place(top + left, _letterhead(t, sender))
    std.place(top + left,
      dx: col-x(win.column),
      dy: win.top - m.top + u(t, 1),
      block(width: span-width(t, 6, total), _address(t, win, recipient, ret)),
    )
    // Move the flow to the reference line.
    v(win.ref - m.top)
  }

  // ---- Place, date, subject
  let when = (
    if place != none { md(place) },
    format-date(t, date),
  ).filter(x => x != none)
  if when.len() > 0 { par(when.join(", ")) }
  if subject != none {
    v(u(t, 2), weak: true)
    block(below: line-gap(t, 1), type-size-with(t, "body", weight: "bold", md(subject)))
  } else {
    v(u(t, 2))
  }

  // ---- Body in columns 1–9 for a comfortable line length
  context {
    let total = page.width - t.margin.left - t.margin.right
    block(width: span-width(t, 9, total), {
      body
      if closing != none {
        block(above: line-gap(t, 1), sticky: true, md(closing))
      }
      if signature != none {
        block(above: u(t, 1), below: u(t, 1), sticky: true, signature)
      } else if closing != none {
        v(u(t, 3))
      }
      let who = if signer == auto { name } else { signer }
      if who != none and closing != none { par(md(who)) }
      if enclosures.len() > 0 {
        block(above: line-gap(t, 2), {
          text(weight: "bold", str-for(t, "enclosures"))
          linebreak()
          enclosures.map(md).join(linebreak())
        })
      }
    })
  }
}
