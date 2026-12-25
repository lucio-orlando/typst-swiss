[typst-swiss](../README.md) › [Docs](README.md)

# Colour, type and spacing

<!-- search: colour, color, accent, palette, more colours, fill, font, typeface, size, bigger text, margins, tokens, design, brand colour, line weight -->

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

## What you can change

| To change | Write in `tokens:` | |
|---|---|---|
| the text size | `size: (body: 10pt)` | also `small`, `large`, `display`; each larger than the one before |
| the margins | `margin: (left: 30mm)` | the others stay; left and right must differ |
| the font | `font: ("Helvetica Neue",), cap: 0.717` | an installed font, and its cap height |
| the language | `lang: "de"` | `"en"`, `"de"`, `"fr"`, `"it"`, `"es"` |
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

## All tokens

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
| `palette` | `(:)` | more colours by name, e.g. `(navy: rgb("#1d3a6e"))`; only with `strict: false` |
| `lang` / `region` | `"en"` / `none` | language: hyphenation, quotes, generated labels (`en`, `de`, `fr`, `it`) |
| `hyphenate` | `true` | hyphenation in ragged-right text |
| `stroke` | `(hair: 0.5pt, regular: 0.75pt, heavy: 2pt)` | the three line weights; every rule and table line uses one |
| `figures` | `"proportional"` | `"tabular"`: all digits the same width, so numbers line up |
| `emphasis` | `"accent"` | how `_text_` is set: `"accent"` (colour) or `"bold"` |
| `links` | `"plain"` | how links look: `"plain"`, `"accent"` or `"underline"` |
| `marker` | `"–"` | bullet of `-` lists, in the accent colour |
| `logo` | `none` | `path("logo.svg")`: the logo in every template's place, and for `logo` in a header or footer |
| `strict` | `true` | check the tokens against the rules above; `false` turns it off |

## When the design says no

The templates check the tokens against the [design rules](design.md):
more or fewer than four sizes, sizes that do not grow, equal left and right margins, a grid
other than 12 columns or a misspelt token stop the build with a message
that says what to change. To break a rule on purpose, add `strict: false`
to the tokens.

### Colours by name

`callout`, `stat`, `hrule` and `type-size` take their colour by name, so a
document stays with the colours of its tokens:

```typst
#stat("48", [participants], fill: "ink")
#hrule(color: "accent")
#type-size("large", fill: "gray")[…]
#callout(fill: none)[…]   // no tint behind the text
```

On a dark fill (`"accent"`, `"ink"`, `"gray"`) a callout sets its text
in white.

The names are `"accent"`, `"ink"`, `"gray"`, `"rule"` and `"tint"`. A
colour of its own (`rgb("#00ff00")`) stops the build. More than one
accent breaks the design on purpose: name the colours in a palette and
add `strict: false`:

```typst
#show: report.with(tokens: (strict: false, palette: (navy: rgb("#1d3a6e"))))
#stat("12", [new members], fill: "navy")
```

## See the grid

Every template draws the 12 columns and the baseline grid when it is built
with an input, and the file stays as it is (the **Grid** button of
`swiss ui` does the same):

```sh
swiss watch --open --input swiss-grid=true
```

In the free document `swiss` it is also an option: `show-grid: true`.
With Typst on its own, the input is the same:

```sh
typst compile --input swiss-grid=true main.typ grid.pdf
```
