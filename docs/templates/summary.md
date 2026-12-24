[typst-swiss](../../README.md) › [Docs](../README.md) › Templates

# `summary` — exam summary

Small, dense type in two or three columns, to get a whole course onto a
few pages for the exam.

**Layout.** Two columns (6 grid columns each), dense typography with its own default
sizes (`6.5 / 7.5 / 9 / 16 pt`), narrower margins, no title page, just a
header strip.

| Two columns |
|---|
| ![two columns](../summary-1.png) |

- **Start one:** `swiss new summary ~/Documents/summary`, then `swiss watch --open` in that folder.
- **Settings:** all optional, listed under [Settings](#settings). Colour, type sizes and
  language work the same in every template: [Colour, type and spacing](../look.md) and [Language and dates](../language.md).
- **Everyday tasks:** [How do I …?](../how-to.md#text-pictures-and-tables)

## Example

```typst
#show: summary.with(
  title: "Linear Algebra",
  subtitle: "Module MA-201",
  authors: "Max Muster",
  numbering: "1.1",
)
```

## Settings

| Setting | Default | What it does |
|---|---|---|
| `title`, `subtitle`, `authors` | `none` | `authors`: a name or a list of names |
| `date` | `auto` | |
| `columns` | `2` | 1, 2, 3, 4 or 6, so they stay on the grid; `3` works well with `landscape: true` |
| `landscape` | `false` | turn the page to landscape |
| `numbering` | `none` | e.g. `"1.1"` |
| `column-rule` | `false` | hair rule in the middle of each column gutter |
| `column-break` | `false` | every `=` heading starts a new column |
| `toc` | `false` | compact table of contents at the start |
| `header` | `none` | [slots](../header-footer.md) from page 2 |
| `footer` | `auto` | title, subtitle and page number; `none`, or [slots](../header-footer.md) |
| `logo` | `none` | for `logo` in a header or footer |
| `equation-numbering` | `"all"` | which equations get a number: `"all"`, `"labelled"` (only those with a label, counted 1, 2, 3) or `none` |
| `theorem-counter` | `"shared"` | `"shared"`: theorems, definitions, lemmas and examples counted together (1, 2, 3); `"separate"`: each kind on its own ([study blocks](../building-blocks.md#theorems-definitions-and-proofs)) |
| `tokens`, `accent` | | colour, sizes, margins: [Colour, type and spacing](../look.md); merged over the compact defaults |
