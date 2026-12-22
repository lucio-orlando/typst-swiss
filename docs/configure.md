[typst-swiss](../README.md) › [Docs](README.md)

# Settings and the look

Everything you can change in a document sits in one of three places:

| You want to change | Where | Example |
|---|---|---|
| **what is on the page**: title, authors, photo, contents, page numbers, … | the template's settings, in the `#show:` line | `title: "Grids and Legibility"` |
| **how it looks**: colour, type sizes, margins, font, language | `accent:` and `tokens:`, also in the `#show:` line, the same for every template | `accent: rgb("#0055a4")` |
| **the content of a CV** | `data.yaml` next to `main.typ` | `role: Interaction Designer` |

## Three ways to change a setting

- **In `main.typ`**, by hand. The starter file lists the most useful
  settings as `// comments`: remove the `//` to switch one on, change the
  value, save.
- **In `swiss ui`**, as a form: every setting of the template in plain
  words, grouped (Content, Look, Page & layout, Structure, Advanced), with
  a search field, colour swatches and a date picker. **Design** edits the
  tokens. Changes are written into `main.typ` at once.
- **In `swiss edit`** (or VS Code with Tinymist): Tab completes the setting
  names and their allowed values, and a line at the bottom explains the
  setting under the cursor.

## Template settings

Each template has its own settings, listed on its page with defaults and
allowed values: [Templates](README.md). Some examples:

```typst
#show: report.with(
  title: "Grids and Legibility",     // text
  authors: ("Max Muster",),          // a list (note the comma with one item)
  toc: false,                        // on / off
  date: auto,                        // let the template decide (today)
  logo: path("logo.svg"),            // a file in the document folder
)
```

Every setting is optional: leave out what you do not need, and the
template uses its default. What the values mean (`auto`, `none`, lists,
`path(..)`, colours, lengths) is in
[Values you will see in settings](basics.md#values-you-will-see-in-settings).

## The look: accent and tokens

Two settings work the same in every template:

- `accent:` is the one colour: rules, labels, highlights.
- `tokens:` are the design values: sizes, margins, font, language and
  more. List only what you change; everything else keeps its default.

For example:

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

### What you can change

| To change | Write in `tokens:` | |
|---|---|---|
| the text size | `size: (body: 10pt)` | also `small`, `large`, `display`; each larger than the one before |
| the margins | `margin: (left: 30mm)` | the others stay; left and right must differ |
| the font | `font: ("Helvetica Neue",), cap: 0.717` | an installed font, and its cap height |
| the language | `lang: "de"` | `"en"`, `"de"`, `"fr"`, `"it"` |
| Swiss quotes «…» | `region: "ch"` | together with `lang` |
| how _highlights_ look | `emphasis: "bold"` | default `"accent"` (colour) |
| how links look | `links: "accent"` | `"plain"` (default), `"accent"`, `"underline"` |
| numbers in tables | `figures: "tabular"` | all digits the same width |
| hyphenation | `hyphenate: false` | |
| the bullet of lists | `marker: "•"` | default "–" |
| the paper size | `paper: "a5"` | for the free document; the others are made for A4 |
| the grey | `gray: rgb("#777777")` | secondary text |
| the line weights | `stroke: (heavy: 3pt)` | `hair`, `regular`, `heavy` |
| the spacing | `unit: 3.5mm` | all vertical space is a multiple of it |

### All tokens

The defaults live in [`src/tokens.typ`](../src/tokens.typ).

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

## Language and dates

`tokens: (lang: "de")` (or `"fr"`, `"it"`) changes everything that is
generated: labels like "Inhalt", "Seite" or "Beilagen", the date
("14. März 2026"), quotation marks and hyphenation. Add `region: "ch"` for
Swiss quotes («…»). Your own text stays as you write it.

Dates are `auto` (today) in most templates. Give a fixed one as
`datetime(year: 2026, month: 3, day: 14)`, which is written in the
document's language, as text (`"Spring 2026"`), or switch it off with
`none`.

## One look for all your documents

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

## When the design says no

The templates check the tokens against the [design rules](design.md):
five sizes, sizes that do not grow, equal left and right margins, a grid
other than 12 columns or a misspelt token stop the build with a message
that says what to change. To break a rule on purpose, add `strict: false`
to the tokens.

## See the grid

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
