[typst-swiss](../../README.md) › [Docs](../README.md) › Templates

# `swiss` — free document, from scratch

For anything the other templates do not cover (programme, flyer, price
list, notes, invitation …): `swiss` sets up the page, the grid, the four
type sizes, the colours, headings, tables, code and footnotes, and leaves
the layout to you. You build it from the [building blocks](../building-blocks.md).
`swiss new blank <dir>` starts one, with a short tour of the blocks to
delete.

| A programme |
|---|
| ![a programme](../blank-1.png) |

- **Start one:** `swiss new blank ~/Documents/programme`, then `swiss watch --open` in that folder.
- **Settings:** all optional, listed under [Settings](#settings). Colour, type sizes and
  language work the same in every template: [Colour, type and spacing](../look.md) and [Language and dates](../language.md).
- **Everyday tasks:** [How do I …?](../how-to.md#text-pictures-and-tables)

## Example

```typst
#show: swiss.with(
  title: "Grid Days 2026",
  subtitle: "Two days of talks and workshops",
  date: auto,
  // show-grid: true,   // see the 12 columns and the baseline grid while you work
)

#span-row(
  (4, stat("14", [talks])),
  (4, stat("2", [days])),
  (4, stat("120", [places])),
)

= Thursday
#label-row[09:00][*Opening* \ Max Muster]
#label-row[09:30][*The grid as a working tool*]
```

Every `span-row` cell is `(columns, content)`; the columns of a row add up
to 12. Without a title there is no head, and the page starts empty.

## Settings

| Setting | Default | What it does |
|---|---|---|
| `title`, `subtitle` | `none` | with a title, a head opens the document (accent rule, title, subtitle) |
| `authors`, `date` | `none` | shown under the title; `date: auto` is today |
| `head` | `auto` | `auto` = shown when there is a title, `true`, `false` |
| `paper`, `landscape` | `auto`, `false` | e.g. `paper: "a5", landscape: true`; `auto` takes the tokens (A4) |
| `columns` | `1` | text columns: 1, 2, 3, 4 or 6, so they line up with the grid |
| `numbering` | `none` | heading numbering, e.g. `"1.1"` |
| `heading-style` | `"rule"` | level-1 headings with a rule above: `"rule"`, `"accent"`, `"plain"` (no rule) |
| `header` | `none` | `auto` = title and subtitle, or [slots](../header-footer.md); from page 2 |
| `footer` | `auto` | title, authors and page number (from 2 pages); `none`, or [slots](../header-footer.md) |
| `page-numbers` | `"1 / 1"` | `"1 / 1"`, `"1"` or `none` |
| `show-grid` | `false` | draw the column and baseline grid |
| `logo` | `none` | for `logo` in a header or footer |
| `equation-numbering` | `"all"` | which equations get a number: `"all"`, `"labelled"` (only those with a label, counted 1, 2, 3) or `none` |
| `theorem-counter` | `"shared"` | `"shared"`: theorems, definitions, lemmas and examples counted together (1, 2, 3); `"separate"`: each kind on its own ([study blocks](../building-blocks.md#theorems-definitions-and-proofs)) |
| `tokens`, `accent` | | colour, sizes, margins: [Colour, type and spacing](../look.md) |
