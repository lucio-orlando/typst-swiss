[typst-swiss](../README.md) › [Docs](README.md)

# The design

The **Swiss Style** (also International Typographic Style) comes from
Swiss graphic design of the 1950s and 60s: posters, signage and books
built on a strict grid, with one sans-serif typeface, flush-left text and
very few colours. It is calm, readable and easy to scan, which is exactly
what CVs, reports and slides need.

The library turns these ideas into rules every template follows:

- **Grid:** the page has 12 columns. Everything is placed in whole
  columns, never at arbitrary positions
  (`span-row((3, [Label]), (9, [Content]))`).
- **Baseline grid:** all vertical spacing is a multiple of one unit
  (4 mm), so lines of text sit at the same heights across the page. In the
  CV every baseline sits on this grid (or half-way, 2 mm, between entries):
  the large name and profile, the small contact labels and the photo are
  fitted to it, and a test checks every line.
- **Type:** one typeface ([Inter](https://rsms.me/inter/)), Regular and
  Bold only, four sizes. Emphasis uses the accent colour (or bold)
  instead of italics, also in bibliographies. Code and equations are the
  only exceptions: they need a monospace and a maths font.
- **Setting:** flush left, ragged right, never centred, never justified.
- **Colour:** black and grey, plus a single accent colour (red by default).
- **Margins:** deliberately asymmetric, wider on the left.
- **Lines:** three weights only, hair (grey), regular and heavy.

Every template checks its tokens against these rules: five sizes, sizes
that do not grow, equal left and right margins, a grid other than 12
columns or an unknown option stop the build with a message that says what
to change. To break a rule on purpose, add `strict: false` to the tokens.

## Tokens

All of these values live in one place, [`src/tokens.typ`](../src/tokens.typ),
as *tokens*. Change a token and every element that uses it follows.

| Token | Default | Meaning |
|---|---|---|
| `unit` | `4mm` | base unit u; all vertical spacing is a multiple of it |
| `paper` | `"a4"` | paper size |
| `margin` | `(left: 24mm, right: 12mm, top: 16mm, bottom: 24mm)` | asymmetric margins (6u / 3u / 4u / 6u) |
| `columns` | `12` | grid columns |
| `gutter` | `4mm` | column gutter |
| `font` | `("Inter",)` | the one typeface (ships in `fonts/`) |
| `mono` | `("DejaVu Sans Mono",)` | code (built into Typst) |
| `math` | `("New Computer Modern Math",)` | equations (built into Typst) |
| `cap` | `0.727` | cap height of the font in em (for the baseline grid) |
| `size` | `(small: 7.5pt, body: 9pt, large: 13pt, display: 28pt)` | the four type sizes |
| `pitch` | `(small: 0.875, body: 1, large: 1.5, display: 2.75)` | line pitch per size, in u |
| `ink` / `gray` / `rule` / `tint` | `#111111` / `#6e6e6e` / `#c4c4c4` / `#f2f2f2` | text, secondary text, rules, fills |
| `accent` | `#e2001a` (red) | the one accent colour |
| `lang` / `region` | `"en"` / `none` | language: hyphenation, quotes, generated labels (`en`, `de`, `fr`, `it`) |
| `hyphenate` | `true` | hyphenation in ragged-right text |
| `stroke` | `(hair: 0.5pt, regular: 0.75pt, heavy: 2pt)` | the three line weights; every rule and table line uses one |
| `figures` | `"proportional"` | `"tabular"`: all digits the same width, so numbers line up |
| `emphasis` | `"accent"` | how `_text_` is set: `"accent"` (colour) or `"bold"` |
| `links` | `"plain"` | how links look: `"plain"`, `"accent"` or `"underline"` |
| `marker` | `"–"` | bullet of `-` lists, in the accent colour |
| `strict` | `true` | check the tokens against the rules above; `false` turns it off |

## Overriding tokens per document

Every template accepts `tokens:` (deep-merged over the defaults, so you
only list what changes) and `accent:` as a shortcut:

```typst
#show: report.with(
  title: "…",
  accent: rgb("#0055a4"),
  tokens: (
    size: (body: 9.5pt),            // the other sizes stay
    font: ("Helvetica Neue",), cap: 0.717,  // another face, with its cap height
    margin: (left: 30mm),           // top/right/bottom stay
    lang: "de", region: "ch",       // Swiss German labels and «quotes»
    figures: "tabular",             // numbers line up in tables
    links: "underline",
  ),
)
```

To share one look across several documents, define your own token set:

```typst
// house-style.typ
#import "@local/swiss:0.1.0": make-tokens
#let house = make-tokens(accent: rgb("#007a5e"), unit: 3.5mm)

// main.typ
#import "@local/swiss:0.1.0": *
#import "house-style.typ": house
#show: letter.with(tokens: house, …)
```

## Showing the grid

```typst
#set page(background: grid-overlay())   // before the #show line!
#show: cv.with(…)
```

In the free document `swiss` it is an option: `show-grid: true`.

Without touching the file, every template draws the grid when it is
compiled with an input, which is what the Grid button in `swiss ui` does:

```sh
typst compile --input swiss-grid=true main.typ grid.pdf
```
