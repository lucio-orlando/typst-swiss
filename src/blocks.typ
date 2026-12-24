// Content blocks for technical and editorial documents: code, terminals,
// file trees, diffs, quotes, timelines, checklists. Every block is built
// from the tokens and the existing components: mono on tint for anything
// typed into a computer, label rows for anything in sequence, the accent
// colour and bold for emphasis, grey for what is secondary.

#import "tokens.typ": theme, u, pitch, leading, line-gap
#import "grid.typ": span-width
#import "components.typ": one-of, md
#import "i18n.typ": str-for

// ---- Code -----------------------------------------------------------------

// Line numbers as a list: an int, an array of ints, or ranges inside it.
#let _lines(value) = {
  if value == none { return () }
  if type(value) == int { return (value,) }
  if type(value) != array { panic("code: highlight must be a line number or a list of them, got " + repr(value)) }
  value.map(v => if type(v) == array { v } else { (v,) }).flatten()
}

/// Code as a block: `code(```py ... ```)` with the extras a raw block lacks.
/// - line-numbers: false (default) | true. Small and grey, flush right
/// - highlight: line numbers to mark, e.g. (3, 4) or range(3, 6), with a
///   heavy accent bar at the left edge
/// - filename: a small grey label on top of the block
/// - caption: a numbered "Listing" figure with this caption
#let code(body, line-numbers: false, highlight: (), filename: none, caption: none) = {
  if type(body) != content or body.func() != raw {
    panic("code: pass the code as a raw block, code(```py ... ```), got " + repr(type(body)))
  }
  one-of("code", "line-numbers", line-numbers, (false, true))
  let marked = _lines(highlight)
  let inner = context {
    let t = theme.get()
    let size = t.size.small * 1.05
    show raw.line: it => {
      let digits = str(it.count).len()
      let num = if line-numbers {
        box(width: digits * 0.6em, align(end, text(fill: t.gray, str(it.number))))
        h(1.2em)
      }
      let line = [#num#it.body]
      if it.number in marked {
        // A bar at the edge of the tint, the height of the line plus the
        // leading, so marked lines next to each other form one bar.
        // the leading content-rules gives code blocks
        let lead = u(t, 0.875) - t.cap * t.size.small
        box(width: 100%, stroke: (left: t.stroke.heavy + t.accent),
          outset: (left: u(t, 1) - t.stroke.heavy / 2, y: lead / 2 + 0.25pt), line)
      } else { line }
    }
    let label = if filename != none {
      block(width: 100%, fill: t.tint, inset: (x: u(t, 1), top: u(t, 1), bottom: 0pt), below: 0pt,
        // to the descender, so the code block below does not cover it
        text(font: t.font, size: t.size.small, fill: t.gray, bottom-edge: "descender", md(filename)))
    }
    if label != none { stack(spacing: 0pt, label, body) } else { body }
  }
  if caption != none { figure(inner, kind: raw, caption: caption) } else { inner }
}

// ---- Figures --------------------------------------------------------------

/// A source line under a figure or a table, small and grey:
///   #figure(caption: [..])[#image("a.png") #source[Federal Statistical Office]]
#let source(body) = context {
  let t = theme.get()
  block(above: u(t, 0.75), below: 0pt,
    text(size: t.size.small, fill: t.gray, hyphenate: false)[#str-for(t, "source") #body])
}

/// One picture of a group of subfigures, numbered (a), (b), …; give it a
/// label to refer to it ("Figure 2a"):
///   subfigure(image("a.png"), caption: [Before], label: <fig-before>)
#let subfigure(body, caption: none, label: none) = {
  let f = figure(body, kind: "subfigure", supplement: none, numbering: "a", caption: caption, outlined: false)
  if label == none { f } else [#f#label]
}

/// Subfigures side by side on the grid columns, under one numbered figure:
///   #subfigures(caption: [Two views.], subfigure(..), subfigure(..)) <fig-views>
/// - columns: auto (default: the columns split evenly) | grid columns per
///   subfigure, e.g. (5, 3)
#let subfigures(caption: none, columns: auto, ..cells) = {
  let cells = cells.pos()
  if cells.len() == 0 { panic("subfigures: give at least one subfigure(..)") }
  if columns != auto and (type(columns) != array or columns.len() != cells.len() or columns.any(c => type(c) != int or c < 1)) {
    panic("subfigures: columns must be auto or one whole number of grid columns per subfigure, got " + repr(columns))
  }
  let body = {
    counter(figure.where(kind: "subfigure")).update(0)
    context layout(size => {
      let t = theme.get()
      // the page grid: how many of its columns the text area holds
      let col = span-width(t, 1, page.width - t.margin.left - t.margin.right)
      let k = calc.floor((size.width + t.gutter) / (col + t.gutter) + 0.001)
      let spans = if columns == auto { cells.map(_ => calc.max(1, calc.floor(k / cells.len()))) } else { columns }
      let need = spans.sum() 
      if need > k {
        panic("subfigures: the subfigures need " + str(need) + " grid columns, the text area has " + str(k))
      }
      grid(
        columns: spans.map(n => n * col + (n - 1) * t.gutter),
        column-gutter: t.gutter,
        align: start + top,
        ..cells,
      )
    })
  }
  figure(body, kind: image, caption: caption)
}

// ---- Numbers --------------------------------------------------------------

/// The chapter numbering for figures (`figure-numbering: "chapter"`):
/// "2.1", or "A.1" in the appendix. Typst counts on through the document;
/// the chapter and the number in it come from the figure's own place, so
/// references and lists show the same number.
#let chapter-number(kind) = n => {
  let numbered = query(figure.where(kind: kind)).filter(f => f.numbering != none)
  if n < 1 or n > numbered.len() { return str(n) }
  let chapter(f) = {
    let hs = query(heading.where(level: 1).before(f.location()))
    if hs.len() == 0 or hs.last().numbering == none { return none }
    numbering(hs.last().numbering, counter(heading).at(f.location()).first())
  }
  let here = chapter(numbered.at(n - 1))
  let local = numbered.slice(0, n).filter(f => chapter(f) == here).len()
  if here == none { str(local) } else { here + "." + str(local) }
}

// Separators by region and language: Switzerland 1’000.50, German and
// Italian 1.000,50, French 1 000,50 (narrow spaces), English 1,000.50.
#let _separators(t) = {
  let region = if t.region == none { none } else { lower(t.region) }
  if region == "ch" { ("\u{2019}", ".") }
  else if t.lang == "fr" { ("\u{202F}", ",") }
  else if t.lang in ("de", "it") { (".", ",") }
  else { (",", ".") }
}

/// A number with the separators of the document's region and language:
/// 1’000.50 in Switzerland (`tokens: (region: "ch")`), 1.000,50 in German,
/// 1 000,50 in French, 1,000.50 in English; a real minus sign, a narrow
/// space before the unit.
///   #format-number(1234.5, decimals: 2, unit: "CHF")
/// - decimals: auto (default: as given) | a whole number of decimal places
/// - unit: none (default) | a unit after the number, e.g. "kg" or "%"
#let format-number(value, decimals: auto, unit: none) = context {
  let t = theme.get()
  if type(value) not in (int, float, decimal) {
    panic("format-number: the value must be a number, got " + repr(value))
  }
  if decimals != auto and (type(decimals) != int or decimals < 0) {
    panic("format-number: decimals must be auto or a whole number from 0, got " + repr(decimals))
  }
  let (group, point) = _separators(t)
  let v = if decimals == auto { value } else { calc.round(value, digits: decimals) }
  let negative = v < 0
  let s = str(calc.abs(v))
  let (whole, frac) = if s.contains(".") { s.split(".") } else { (s, "") }
  if decimals != auto {
    frac = (frac + "0" * decimals).slice(0, decimals)
  }
  let digits = whole.clusters()
  let parts = ()
  while digits.len() > 3 {
    parts.insert(0, digits.slice(-3).join())
    digits = digits.slice(0, -3)
  }
  parts.insert(0, digits.join())
  let out = (if negative { "\u{2212}" } else { "" }) + parts.join(group) + (if frac != "" { point + frac } else { "" })
  if unit == none { out }
  else if unit == "%" and t.lang == "en" { out + "%" }
  else [#out#"\u{202F}"#unit]
}
