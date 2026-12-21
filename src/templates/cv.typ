// CV.
//
// Data-driven (YAML) or written by hand with `cv-section` / `cv-entry`.
// Layout: labels in columns 1–3, content in columns 4–12. With a `sidebar`
// list in the data, the page splits into a narrow column (photo, contact,
// sidebar sections) and a wide one (name, profile, sections).

#import "../tokens.typ": resolve, theme, u, pitch, leading, line-gap
#import "../grid.typ": span-row-with
#import "../components.typ": base, hrule-with, label-row-with, type-size-with, md, auto-link, footer-with

#import "../i18n.typ": str-for

// ---- Photo ----------------------------------------------------------------

#let _photo(p) = {
  if p == none or p == auto { return none }
  if type(p) == str {
    panic(
      "cv: pass the photo as path(\"" + p + "\") or image(\"" + p + "\"), "
        + "a plain string would be resolved inside the package.",
    )
  }
  if type(p) == content { return p }
  layout(size => image(p, width: size.width, height: size.width * 1.25, fit: "cover", alt: "Portrait photo"))
}

// ---- Entries --------------------------------------------------------------

/// One CV entry. All fields are optional.
///   date:     left column (e.g. "2021–heute"); alias: label
///   title:    bold first line
///   org, location: second line, grey
///   text:     paragraph (markup string or content)
///   bullets:  array of markup strings / content
///   tags:     array, rendered as "A · B · C"
#let cv-entry-with(t, e, split: 3) = {
  let left = e.at("date", default: e.at("label", default: none))
  let title = e.at("title", default: none)
  let sub = (e.at("org", default: none), e.at("location", default: none))
    .filter(x => x != none)
  let body = e.at("text", default: none)
  let bullets = e.at("bullets", default: ())
  let tags = e.at("tags", default: ())

  let right = {
    set par(spacing: line-gap(t, 0.5))
    // Title and sub line form one paragraph so they share the baseline pitch.
    if title != none or sub.len() > 0 {
      par({
        if title != none { strong(md(title)) }
        if title != none and sub.len() > 0 { linebreak() }
        if sub.len() > 0 { text(fill: t.gray, sub.map(md).join(", ")) }
      })
    }
    if body != none { par(md(body)) }
    if bullets.len() > 0 { list(..bullets.map(md)) }
    if tags.len() > 0 {
      par(text(fill: t.gray, tags.map(md).join([ · ])))
    }
  }
  // Rich entries (with a title) get one empty line, simple rows half a line.
  let rich = title != none or bullets.len() > 0
  label-row-with(
    t,
    text(number-width: "tabular", if left != none { md(left) }),
    right,
    label-style: "plain",
    split: split,
    gap: line-gap(t, if rich { 1 } else { 0.5 }),
  )
}

// Entry in the narrow sidebar: everything stacked, the label as a small
// grey line above.
#let _side-entry(t, e) = {
  let left = e.at("date", default: e.at("label", default: none))
  let title = e.at("title", default: none)
  let sub = (e.at("org", default: none), e.at("location", default: none)).filter(x => x != none)
  let body = e.at("text", default: none)
  let bullets = e.at("bullets", default: ())
  let tags = e.at("tags", default: ())
  block(above: 0pt, below: line-gap(t, 0.5), {
    set par(spacing: line-gap(t, 0), leading: leading(t, "body"))
    set text(hyphenate: false)
    if left != none { par(text(fill: t.gray, number-width: "tabular", md(left))) }
    if title != none { par(strong(md(title))) }
    if sub.len() > 0 { par(text(fill: t.gray, sub.map(md).join(", "))) }
    if body != none { par(md(body)) }
    if bullets.len() > 0 { list(..bullets.map(md)) }
    if tags.len() > 0 { par(tags.map(md).join(linebreak())) }
  })
}

#let cv-entry(..e) = context cv-entry-with(theme.get(), e.named())

/// Section: rule, title in columns 1–3, entries below.
#let cv-section-with(t, title, body) = {
  block(above: u(t, 1), below: line-gap(t, 0.5), sticky: true, {
    hrule-with(t, strength: "regular", below: u(t, 1))
    text(weight: "bold", fill: t.accent, md(title))
  })
  body
}

#let cv-section(title, body) = context cv-section-with(theme.get(), title, body)

// Render one section given as YAML dictionary.
#let _section(t, s, split: 3, side: false) = {
  let content = {
    if "text" in s {
      if side { block(below: line-gap(t, 0.5), md(s.text)) }
      else { label-row-with(t, none, md(s.text), label-style: "plain", split: split, gap: line-gap(t, 1)) }
    }
    for e in s.at("entries", default: ()) {
      if side { _side-entry(t, e) } else { cv-entry-with(t, e, split: split) }
    }
  }
  cv-section-with(t, s.at("title", default: ""), content)
}

// ---- Header ---------------------------------------------------------------

// Contact as a stacked list (sidebar layout).
#let _contact-stack(t, contact) = {
  if contact == none or contact.len() == 0 { return none }
  let pairs = if type(contact) == dictionary { contact.pairs() } else { contact.map(c => (c.label, c.value)) }
  set text(hyphenate: false)
  for (k, v) in pairs {
    block(above: 0pt, below: line-gap(t, 0.5), {
      set par(leading: leading(t, "small"))
      text(size: t.size.small, fill: t.gray, k)
      linebreak()
      auto-link(v)
    })
  }
}

#let _contact(t, contact) = {
  if contact == none or contact.len() == 0 { return none }
  let pairs = if type(contact) == dictionary {
    contact.pairs()
  } else {
    contact.map(c => (c.label, c.value))
  }
  grid(
    columns: (1fr,) * 3,
    column-gutter: t.gutter,
    row-gutter: u(t, 1),
    ..pairs.map(((k, v)) => {
      set text(hyphenate: false)
      set par(leading: leading(t, "small"))
      text(size: t.size.small, fill: t.gray, k)
      linebreak()
      auto-link(v)
    })
  )
}

#let _header(t, data, photo) = {
  let name = data.at("name", default: "")
  let role = data.at("role", default: none)
  let main = {
    set text(hyphenate: false)
    stack(
      type-size-with(t, "display", weight: "bold", md(name)),
      v(u(t, 1)),
      if role != none { type-size-with(t, "large", fill: t.accent, md(role)) },
      v(u(t, 2)),
      _contact(t, data.at("contact", default: none)),
    )
  }
  span-row-with(t, (3, _photo(photo)), (9, main))
}

// Single-column layout: header across, labels in columns 1–3.
#let _single(t, data, photo, side-sections, split, profile-size) = {
  _header(t, data, photo)
  v(u(t, 2))

  let profile = data.at("profile", default: none)
  if profile != none {
    hrule-with(t, strength: "heavy", below: u(t, 1))
    label-row-with(
      t,
      text(fill: t.accent, data.at("profile-title", default: str-for(t, "profile"))),
      type-size-with(t, profile-size, text(hyphenate: false, md(profile))),
      label-style: "bold",
      split: split,
      gap: u(t, 1),
    )
  }

  for s in data.at("sections", default: ()) { _section(t, s, split: split) }
  for s in side-sections { _section(t, s, split: split) }
}

// ---- Template -------------------------------------------------------------

/// Curriculum vitae from a data dictionary, usually yaml("data.yaml").
///
/// - data: dictionary, usually `yaml("data.yaml")`. Keys: name, role,
///   contact (dict or list of {label, value}), profile, sections
///   (list of {title, text?, entries?}).
/// - photo: none | path("photo.jpg") | image(..) | bytes
/// - tokens: partial token dictionary, merged over the defaults
/// - accent: shortcut for tokens.accent
/// - footer: auto (name + page x/y, only when multi-page) | none | content
/// - sidebar: "left" (default) | "right" | none. Where the data's `sidebar`
///   sections go (photo and contact move there too); none puts them after
///   the other sections in a single column.
/// - sidebar-columns: width of the sidebar in grid columns (3–5)
/// - label-columns: auto | int. Grid columns for dates and labels
///   (auto: 3, or 2 next to a sidebar); 2 suits short dates like "2021–2024".
/// - profile-size: "large" (default) | "body". "body" for a longer profile.
/// - ..body: extra content appended after the generated sections
#let cv(
  data: (:),
  photo: none,
  tokens: (:),
  accent: auto,
  footer: auto,
  sidebar: "left",
  sidebar-columns: 4,
  label-columns: auto,
  profile-size: "large",
  ..body,
) = {
  let t = resolve(tokens, accent: accent)
  set document(
    title: data.at("name", default: "CV"),
    author: data.at("name", default: ""),
  )
  set page(footer: if footer == auto {
    footer-with(t, left: data.at("name", default: none), right: data.at("role", default: none), hide-single: true)
  } else { footer })
  show: base.with(t)

  let side-sections = data.at("sidebar", default: ())
  if side-sections == none { side-sections = () }
  if sidebar not in ("left", "right", none) {
    panic("cv: sidebar must be \"left\", \"right\" or none, got " + repr(sidebar))
  }
  if sidebar-columns < 2 or sidebar-columns > t.columns - 4 {
    panic("cv: sidebar-columns must be between 2 and " + str(t.columns - 4))
  }
  if profile-size not in ("large", "body") {
    panic("cv: profile-size must be \"large\" or \"body\", got " + repr(profile-size))
  }
  let has-side = sidebar != none and side-sections.len() > 0
  let split = if label-columns == auto { if has-side { 2 } else { 3 } } else { label-columns }
  if type(split) != int or split < 1 or split > 4 {
    panic("cv: label-columns must be auto or 1–4, got " + repr(label-columns))
  }

  if has-side {
    // Two columns, both aligned to the page grid: the inner tokens get the
    // column count of their part, so every inner column is a page column.
    let n = sidebar-columns
    let tm = (..t, columns: t.columns - n)
    let ts = (..t, columns: n)
    let side = {
      let p = _photo(photo)
      if p != none {
        span-row-with(ts, (n - 1, p))
        v(u(t, 2))
      }
      _contact-stack(t, data.at("contact", default: none))
      for s in side-sections { _section(ts, s, side: true) }
    }
    let main = {
      set text(hyphenate: false)
      type-size-with(t, "display", weight: "bold", md(data.at("name", default: "")))
      let role = data.at("role", default: none)
      if role != none {
        v(u(t, 1), weak: true)
        type-size-with(t, "large", fill: t.accent, md(role))
      }
      v(u(t, 3))
      set text(hyphenate: auto)
      let profile = data.at("profile", default: none)
      if profile != none {
        hrule-with(t, strength: "heavy", below: u(t, 1))
        text(weight: "bold", fill: t.accent, data.at("profile-title", default: str-for(t, "profile")))
        v(u(t, 1), weak: true)
        block(below: u(t, 1), type-size-with(t, profile-size, text(hyphenate: false, md(profile))))
      }
      for s in data.at("sections", default: ()) { _section(tm, s, split: split) }
    }
    let cells = if sidebar == "left" {
      ((x: 1, span: n, body: side), (x: n + 1, span: t.columns - n, body: main))
    } else {
      ((x: 1, span: t.columns - n, body: main), (x: t.columns - n + 1, span: n, body: side))
    }
    span-row-with(t, ..cells)
  } else {
    _single(t, data, photo, side-sections, split, profile-size)
  }

  body.pos().join()
}
