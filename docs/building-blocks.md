[typst-swiss](../README.md) › [Docs](README.md)

# Building blocks

Small pieces for your own layouts (with `swiss new blank`) or for additions
inside any template. They all follow the design of the surrounding
document: colours, sizes and grid.

The most important one is `span-row`: it puts content side by side on the
12-column grid. `span-row((8, [Text]), (4, [Note]))` gives the text 8
columns and the note the remaining 4.

The numbers count twelfths of the width the row has. Where that width is
the text column of a report or thesis (8 of the 12 page columns), every
cell edge moves to the nearest page column: `(3, ..), (9, ..)` takes 2 and
6 of them, so the row still lines up with the page grid. Inside a box
with its own inset, such as a callout, the row divides the box's width.

| Function | |
|---|---|
| `span-row((3, a), (9, b))` | one grid row; cells as `(columns, content)` or `(x: 4, span: 9, body: ..)` |
| `columns-from(4, to: 12)[..]` | restrict content to columns 4–12 |
| `label-row[Label][Content]` | label in 1–3, content in 4–12 (`split`, `label-style: "bold" \| "muted" \| "accent" \| "plain"`) |
| `meta-list(("City", [Zurich]), ..)` | several compact label rows |
| `hrule(strength: "hair" \| "regular" \| "heavy")` | full-width rule; `color: "accent"` and the other [colour names](look.md#colours-by-name) |
| `callout(title: .., type: ..)[..]` | box with an accent bar; `type: "note" \| "tip" \| "example"` (regular bar) or `"important" \| "warning"` (heavy bar) adds a bold label in the document language; `fill: none` drops the tint |
| `stat("48", [label])` | key figure: large accent number with a label; `fill: "ink"` for a black one |
| `split(6)[a][b]` | two columns: 6 grid columns, then the rest |
| `sidenote[..]`, `margin-note[..]`, `todo[..]`, `wide[..]`, `abbr("KEY")`, `term("Term")`, `index("Term")`, `part[..]`, `landscape-page[..]` | long-form helpers (`report`, `thesis`), [below](#long-form-helpers) |
| `exercise`, `solution`, `blank`, `choice`, `lines(n)`, `squares(h)`, `points-overview()`, `per-variant(a: .., b: ..)` | [worksheet helpers](templates/worksheet.md#exercises-and-answers) |
| `decision[..]`, `action(person: .., due: ..)[..]` | [decisions and action items](templates/minutes.md#decisions-and-action-items) of the minutes, in any template |
| `statement[..]`, `focus[..]`, `full-image(..)` | [slides of their own](templates/slides.md#slides-of-their-own) in the `slides` |
| `theorem`, `definition`, `lemma`, `example`, `proof` | [below](#theorems-definitions-and-proofs) |
| `code`, `quote-block`, `timeline`, `terminal`, `diff`, … | [below](#content-blocks) |
| `type-size("large")[..]` | text in one of the four token sizes; `fill: "gray"` sets its colour |
| `muted[..]`, `accent[..]`, `marker()`, `tag-line(("a", "b"))` | small highlights |
| `vu(2)` | vertical space of 2u |
| `cv-section`, `cv-entry` | CV sections by hand |
| `appendix` | `#show: appendix` |
| `logo`, `page-number`, `page-count`, `chapter`, `doc-title`, `today` | values for a [header or footer](header-footer.md#what-you-can-put-in-a-slot), or anywhere in the text |
| `grid-overlay()` | column and baseline grid overlay: the lines are where body text sits |
| `make-tokens(..)`, `merge(a, b)`, `scale-tokens(t, k)`, `check-tokens(t)`, `defaults`, `theme` | tokens; `check-tokens` stops with a message when a token set breaks the rules |
| `span-width`, `line-gap`, `pitch`, `leading`, `tracks`, `hang-width` | measures from the grid, [below](#measures-from-the-grid) |
| `context format-date(theme.get(), datetime(..))` | a date in the document language |

## Long-form helpers

For the [`report`](templates/report.md) and the
[`thesis`](templates/thesis.md); how-tos in
[Reports and theses](how-to.md#reports-and-theses).

| Function | |
|---|---|
| `sidenote[..]` | numbered note in the margin column, next to its line; a footnote without a margin column |
| `margin-note[..]` | unnumbered note in the margin column |
| `todo[..]` | a to-do in the margin, shown in a draft or in review; counted otherwise |
| `comment(author: "MM")[..]` | a review comment in the margin column, the author in bold; only in draft mode |
| `added[..]`, `removed[..]` | changes: in draft mode added text underlined in the accent colour, removed text grey and struck through; outside the draft only the added text is left |
| `wide[..]` | content across the margin column too |
| `abbr("UI")` | an abbreviation from `abbreviations:`, written out the first time, linked to the list |
| `term("Grid")`, `term("Grid")[grids]` | a glossary term from `glossary:`, linked to its definition |
| `index("Grid")`, `index("Grid", "Unit")` | invisible index entries at this place, for `index: true` |
| `part[Foundations]` | a part with its own opening page, "Part I" above the title |
| `landscape-page[..]` | one page turned to landscape, for a wide table or figure |
| `#show: appendix` | headings from here on numbered A, A.1, … |

## Theorems, definitions and proofs
<!-- search: theorem, lemma, definition, proof, example, satz, beweis, maths, mathematics, qed -->

For notes in maths and the sciences, in every template with content rules
(the [`summary`](templates/summary.md) above all):

```typst
#definition(title: "Basis")[A family is a basis if …] <basis>
#theorem(title: "Rank–nullity")[$dim V = dim ker f + dim im f$.] <rank>
#proof[Extend a basis of $ker f$ …]
#lemma[…]
#example[The unit vectors are a basis of $K^n$ (@basis).]
By @rank, …
```

| Function | |
|---|---|
| `theorem(title: ..)[..]`, `definition`, `lemma`, `example` | numbered: the label in bold, then the number and the title in brackets; the text stays upright |
| `proof[..]` | the bold label, the text, a small square in ink at the end |

- **Numbers:** one counter for all four kinds (1, 2, 3), or one each with
  the template's `theorem-counter: "separate"`. Where the page has a
  margin column (report, thesis), the number hangs in it, as the heading
  numbers do.
- **References:** a label after the block, `<rank>`, and `@rank` gives
  "Theorem 2", in the document language (Satz, Théorème, Teorema).
- **Spacing:** a block is spaced like a paragraph, so a two- or
  three-column summary stays compact; a long proof breaks across
  columns and pages.

## Content blocks

Blocks for technical and editorial content. Anything typed into a computer
is set in mono on the tint, anything in sequence on label rows; emphasis is
bold or the accent colour, secondary text grey. They work in every
template with content rules (all but the CV, the letter and the dossier).

| Function | |
|---|---|
| `code(```py …```, line-numbers: true, highlight: (2, 3), filename: "a.py", caption: [..])` | a code block: grey line numbers, marked lines with an accent bar at the edge, a file name on top, a numbered "Listing" caption |
| `placeholder(width: 60%, height: 40mm)[..]` | a stand-in for a missing picture: a tint field with a hair rule and its size ("96 × 40 mm"); the height is rounded up to whole units |
| `source[..]` | a source line under a figure or a table, small and grey: `figure(caption: [..])[#image(..) #source[..]]` |
| `subfigures(caption: [..], subfigure(.., caption: [..], label: <a>), ..)` | subfigures (a), (b) side by side on the grid columns, under one numbered figure; `columns: (5, 3)` for uneven widths; `@a` gives "Figure 2a" |
| `format-number(1234.5, decimals: 2, unit: "CHF")` | a number with the separators of the region and language: 1’234.50 with `region: "ch"`, 1.234,50 in German, 1 234,50 in French, 1,234.50 in English; a real minus sign, a narrow space before the unit |
| `quote-block(source: [..])[..]` | a quotation indented by whole grid columns (`indent: 1`), large or bold (`style: "large" \| "bold"`), the source small and grey; never italic |
| `timeline(("2024", [..]), ..)` | events on label rows, the dates bold in the accent colour |
| `steps([..], ([title], [..]), ..)` | numbered steps on label rows, the numbers bold in the accent colour |
| `checklist([open], ([done], true), ..)` | square boxes: open ones drawn in ink, done ones filled with the accent |
| `terminal("$ command\noutput", prompt: "$")` | a terminal session in mono on the tint: the prompt grey, the commands bold |
| `file-tree("dir/\n  file")` | a file tree from indented lines (two spaces a level); folders end in `/` and are set bold, the tree lines grey |
| `diff("- old\n+ new")` | added lines bold, removed lines grey with a real minus sign; no red and green |
| `api-endpoint("GET", "/v1/users/{id}", [..], params: (("id", [..]),))` | an endpoint on the tint: the method bold, the path and parameter names in mono |
| `qr-code("https://..", width: 2)` | a QR code in ink, as wide as whole grid columns; needs the [tiaoma](https://typst.app/universe/package/tiaoma) package, which Typst downloads on the first build that uses it |

All of them in one document: [examples/blocks](../examples/blocks/main.typ).

[![the blocks example: timeline, steps, terminal and file tree](blocks-1.png)](../examples/blocks/blocks.pdf) [![code, equations, diff and API endpoints](blocks-2.png)](../examples/blocks/blocks.pdf) [![a table with a source, subfigures, a checklist and a QR code](blocks-3.png)](../examples/blocks/blocks.pdf)

## Measures from the grid
<!-- search: unit, baseline, column width, gutter, layout, measure, exact size -->

For your own layouts when `span-row` is not enough: lengths that keep a
box on the columns and the text on the baseline grid. They take the
tokens, which `theme.get()` gives inside `context`.

```typst
#context {
  let t = theme.get()
  let text-width = page.width - t.margin.left - t.margin.right
  block(width: span-width(t, 4, text-width))[Four columns wide.]
}
```

| Function | |
|---|---|
| `span-width(t, n, total)` | the width of `n` columns and the gutters between them, in a row `total` wide |
| `tracks(t)` | the column list of a 12-column `grid(columns: ..)`, for `grid(columns: tracks(t), gutter: t.gutter)` |
| `hang-width(t, n, width)` | columns 1 to `n` and the gutter after them, on a page `width` wide: the indent of text that starts in column `n + 1` |
| `line-gap(t, n)` | the space between two blocks of body text so that the next line is `n + 1` units further down: `0` for the next line, `1` for one empty line |
| `pitch(t, "body")` | the distance from one baseline to the next in a size: `"small"`, `"body"`, `"large"` or `"display"` |
| `leading(t, "body")` | the `par.leading` that gives this distance |

`vu(n)` is the short form for vertical space in whole units: `#vu(2)`.
