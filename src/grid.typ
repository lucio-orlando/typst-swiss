// The 12-column grid.
//
// Placement is always expressed in grid columns, never in lengths:
//   #span-row((3, [Label]), (9, [Content]))
//   #span-row((x: 4, span: 9, body: [Indented]))
// Columns are counted from 1, like on a layout sheet.

#import "tokens.typ": theme

/// Column track list for a grid with `t.columns` equal columns.
#let tracks(t) = (1fr,) * t.columns

/// Width of `n` columns (including the gutters between them) for a given
/// total width. Use inside `layout(size => ...)` for exact boxes.
#let span-width(t, n, total) = {
  let col = (total - (t.columns - 1) * t.gutter) / t.columns
  col * n + t.gutter * (n - 1)
}

// Turn a cell spec into a grid.cell.
//   (n, body)                 -> next n columns
//   (x: 4, span: 9, body: ..) -> columns 4..12
#let _cell(spec) = {
  if type(spec) == dictionary {
    grid.cell(
      x: spec.at("x", default: 1) - 1,
      colspan: spec.at("span", default: 1),
      spec.at("body", default: none),
    )
  } else {
    let (n, body) = spec
    grid.cell(colspan: n, body)
  }
}

/// Grid row with explicit tokens. See `span-row` for the themed version.
#let span-row-with(t, ..cells, row-gutter: 0pt, breakable: true) = {
  block(breakable: breakable, width: 100%, grid(
    columns: tracks(t),
    column-gutter: t.gutter,
    row-gutter: row-gutter,
    ..cells.pos().map(_cell),
  ))
}

/// One row of the 12-column grid using the active document tokens.
#let span-row(..cells, row-gutter: 0pt, breakable: true) = context {
  span-row-with(theme.get(), ..cells, row-gutter: row-gutter, breakable: breakable)
}

/// Content restricted to columns `from`..`to` (inclusive).
#let columns-from(from, to: auto, body) = context {
  let t = theme.get()
  let end = if to == auto { t.columns } else { to }
  span-row-with(t, (x: from, span: end - from + 1, body: body))
}

/// Debug overlay: draws the column grid and the baseline grid on every
/// page. Use as `#set page(background: grid-overlay())` after the template.
/// The columns and lines are drawn in the accent colour, faint.
#let grid-overlay(t: auto, color: auto) = context {
  let t = if t == auto { theme.get() } else { t }
  let color = if color == auto { t.accent.transparentize(88%) } else { color }
  let m = t.margin
  // page.width/height are the unflipped paper size.
  let (pw, ph) = if page.flipped { (page.height, page.width) } else { (page.width, page.height) }
  let w = pw - m.left - m.right
  let col = (w - (t.columns - 1) * t.gutter) / t.columns
  for i in range(t.columns) {
    place(dx: m.left + i * (col + t.gutter), dy: 0pt,
      rect(width: col, height: ph, fill: color, stroke: none))
  }
  // The baseline grid: where body text sits, one line apart.
  let y = m.top + t.cap * t.size.body
  while y < ph {
    place(dx: 0pt, dy: y, line(length: pw, stroke: 0.2pt + color.opacify(60%)))
    y += t.unit
  }
}

/// The grid overlay when the document is built with
/// `--input swiss-grid=true` (the "Grid" switch of swiss ui), else none.
#let preview-grid(t) = {
  if sys.inputs.at("swiss-grid", default: "") == "true" { grid-overlay(t: t) }
}

// ---- Hanging column -------------------------------------------------------
// Templates with a "hang" (report) set body text in columns n+1..12 and
// push numbers, captions and running heads out into columns 1..n.

/// Width of columns 1..n plus the gutter after them, as a relative length
/// (percent of the page width), usable in `page.margin`.
#let hang-relative(t, n) = {
  let k = n / t.columns
  100% * k + (n * t.gutter - k * (t.margin.left + t.margin.right + (t.columns - 1) * t.gutter))
}

/// Same as `hang-relative`, resolved for a concrete page width.
#let hang-width(t, n, page-width) = {
  span-width(t, n, page-width - t.margin.left - t.margin.right) + t.gutter
}

/// Extend `body` to the left by n columns (use inside a hanging layout).
#let hang-out(t, n, body) = context {
  pad(left: -hang-width(t, n, page.width), body)
}

/// Grid with the hanging part (columns 1..n) and the body part.
#let hang-row(t, n, side, body, page-width) = {
  let h = hang-width(t, n, page-width)
  pad(left: -h, grid(
    columns: (h - t.gutter, 1fr),
    column-gutter: t.gutter,
    side, body,
  ))
}
