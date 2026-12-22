[typst-swiss](../README.md) › [Docs](README.md)

# Settings and the look

Everything you can change in a document sits in one of three places:

| You want to change | Where | Example |
|---|---|---|
| **what is on the page**: title, authors, photo, contents, page numbers, … | the template's settings, in the `#show:` line | `title: "Grids and Legibility"` |
| **the header and footer**: logo, company, page numbers | `header:` and `footer:`, in the `#show:` line | `header: (left: logo)` |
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

## Header and footer

Every template has a header at the top of the page and a footer at the
bottom, each with three slots on the grid: left, middle and right.
`header:` and `footer:` change them, the same way in every template:

```typst
#show: report.with(
  title: "Grids and Legibility",
  logo: path("logo.svg"),
  header: (left: logo, right: [Muster AG · Internal]),
  footer: (left: [Muster AG · Bahnhofstrasse 1 · 8001 Zürich]),
)
```

| Write | You get |
|---|---|
| `auto` | the template's own header or footer (see [below](#each-templates-own-header-and-footer)) |
| `none` | no header or footer |
| `(left: …, middle: …, right: …)` | your slots; the slots you leave out keep the template's own, `none` empties one |
| `first: true`, inside the brackets | also on the first page |
| `[Text]` alone | your text instead of the template's; the page number stays |

The header starts on the second page, so the title page, the letterhead or
the head of the first page stay clean; the footer is on every page.
Everything in them is set small and grey, with a hair rule between them
and the text. A wrong slot name stops the build: `report: header has no
slot "rigth"; use left, middle, right or first`.

### Where the slots sit

- **left** starts at column 1: columns 1–3 in the header, 1–6 in the
  footer. In report and thesis it is the margin column.
- **middle** follows, up to column 10.
- **right** is columns 11–12, set flush with the right edge, where the
  page number is.

A slot you leave empty gives its columns to the slot on its left, so a
long address in the left slot gets the whole width when the others are
empty. In a two-sided report or thesis the header's left slot and the
footer's right slot sit on the outer edge of every page; the other slots
move with them.

### What you can put in a slot

| Write | You get |
|---|---|
| `[Muster AG]` or `"Muster AG"` | text; markup such as `*bold*` works |
| `logo` | the logo (below), one unit (4 mm) tall, its top on the cap height of the text |
| `page-number` | the page number |
| `page-count` | the number of pages |
| `chapter` | the current chapter |
| `doc-title` | the title of the document |
| `today` | today's date, in the document language |
| `image("seal.svg", height: 6mm)` | any picture, at the size you give it |

Mix them in one slot: `right: [Page #page-number of #page-count]`.

### Each template's own header and footer

| Template | `header: auto` | `footer: auto` |
|---|---|---|
| report | title in the margin column, then the chapter | draft note, page number |
| thesis | the same, but not on the first page of a chapter | draft note, page number |
| letter | from page 2: recipient, date, page number | name and subject, from two pages on |
| cv | none | name, role, page number, from two pages on |
| dossier | the letter's follow-up pages, none in the CV | as in letter and cv |
| summary, worksheet | none | title, page number |
| slides | none | title, section, slide number; not on title and section slides |
| one-pager, poster | none | none: give the bottom row as `footer: [..]` or as slots |
| free layout (`swiss`) | none; `header: auto` gives title and subtitle | title, author, page number, from two pages on |

### The logo

`logo: path("logo.svg")` sets the logo of one document. It shows where the
template has a place for it (the title page of report and thesis, the
letterhead instead of your name, the title slide, the head of the poster
and the one-pager) and wherever you write `logo` in a slot. In the CV and
the job application, or for all documents at once, put it into the tokens:
`tokens: (logo: path("logo.svg"))` (see
[One look for all your documents](#one-look-for-all-your-documents)).
SVG keeps it sharp at every size.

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
| `logo` | `none` | `path("logo.svg")`: the logo in every template's place, and for `logo` in a header or footer |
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

Set your colour, logo and language once, as your house style:

```sh
swiss style --accent "#007a5e" --logo ~/logo.svg --lang de --region ch
```

Every document you start from then on (`swiss new`, `swiss apply`, or a
new document in `swiss ui`) uses it: its `main.typ` begins with

```typst
#import "@local/swiss:0.2.0": *
#import "@local/house-style:1.0.0": house

#show: letter.with(
  tokens: house, // your house style (swiss style)
```

and the logo appears in the template's own place and wherever you write
`logo` in a header or footer. Change the style with `swiss style` again, or
any other token with `swiss style --edit`, and the documents that use it
follow at their next build. To add to it in one document:
`tokens: house + (size: (body: 10pt))`. To use it in a document you
started earlier, add the two lines above. All options:
[`swiss style`](cli.md#swiss-style--your-house-style).

Without the command, the same works with a file of your own, which can
also sit next to your documents in a shared folder:

```typst
// house-style.typ, next to logo.svg
#import "@local/swiss:0.2.0": make-tokens
#let house = make-tokens(accent: rgb("#007a5e"), logo: path("logo.svg"))

// main.typ
#import "@local/swiss:0.2.0": *
#import "../house-style.typ": house
#show: letter.with(tokens: house, …)
```

`path(..)` is read from the folder of `house-style.typ`. Typst only reads
files inside the project folder, though: build with `--root` set to a
folder that holds both, e.g. `swiss build --root ..`.

## When the design says no

The templates check the tokens against the [design rules](design.md):
more or fewer than four sizes, sizes that do not grow, equal left and right margins, a grid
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
