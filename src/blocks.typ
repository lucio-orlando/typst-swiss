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
