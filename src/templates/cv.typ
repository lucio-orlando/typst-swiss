// CV.
//
// Data-driven (YAML) or written by hand with `cv-section` / `cv-entry`.
// Layout: labels in columns 1–3, content in columns 4–12.

#import "../tokens.typ": resolve, theme, u, pitch, leading, line-gap
#import "../grid.typ": span-row-with
#import "../components.typ": base, hrule-with, label-row-with, type-size-with, md, auto-link, footer-with

#let _strings = (
  de: (profile: "Profil", page: "Seite"),
  en: (profile: "Profile", page: "Page"),
  fr: (profile: "Profil", page: "Page"),
)
#let _str(t, key) = _strings.at(t.lang, default: _strings.en).at(key)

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
  layout(size => image(p, width: size.width, height: size.width * 1.25, fit: "cover"))
}

// ---- Entries --------------------------------------------------------------

/// One CV entry. All fields are optional.
///   date:     left column (e.g. "2021–heute"); alias: label
///   title:    bold first line
///   org, location: second line, grey
///   text:     paragraph (markup string or content)
///   bullets:  array of markup strings / content
///   tags:     array, rendered as "A · B · C"
#let cv-entry-with(t, e) = {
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
    gap: line-gap(t, if rich { 1 } else { 0.5 }),
  )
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
#let _section(t, s) = {
  let content = {
    if "text" in s {
      label-row-with(t, none, md(s.text), label-style: "plain", gap: line-gap(t, 1))
    }
    for e in s.at("entries", default: ()) { cv-entry-with(t, e) }
  }
  cv-section-with(t, s.at("title", default: ""), content)
}

// ---- Header ---------------------------------------------------------------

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

// ---- Template -------------------------------------------------------------

/// Curriculum vitae.
///
/// - data: dictionary, usually `yaml("data.yaml")`. Keys: name, role,
///   contact (dict or list of {label, value}), profile, sections
///   (list of {title, text?, entries?}).
/// - photo: none | path("photo.jpg") | image(..) | bytes
/// - tokens: partial token dictionary, merged over the defaults
/// - accent: shortcut for tokens.accent
/// - footer: auto (name + page x/y, only when multi-page) | none | content
/// - ..body: extra content appended after the generated sections
#let cv(
  data: (:),
  photo: none,
  tokens: (:),
  accent: auto,
  footer: auto,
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

  _header(t, data, photo)
  v(u(t, 2))

  let profile = data.at("profile", default: none)
  if profile != none {
    hrule-with(t, strength: "heavy", below: u(t, 1))
    label-row-with(
      t,
      text(fill: t.accent, data.at("profile-title", default: _str(t, "profile"))),
      type-size-with(t, "large", text(hyphenate: false, md(profile))),
      label-style: "bold",
      gap: u(t, 1),
    )
  }

  for s in data.at("sections", default: ()) { _section(t, s) }

  body.pos().join()
}
