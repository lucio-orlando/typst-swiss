[typst-swiss](../../README.md) › [Docs](../README.md) › Templates

# `onepager` — fact sheet, project summary

Everything on one page: a fact sheet, a project summary or a flyer, with a
big title, key figures in a sidebar and the text beside it.

**Layout.** One A4 page: kicker, title and lead at the top, then a sidebar with key
figures (columns 1–4) next to the text (5–12), or the text in columns.

| Fact sheet |
|---|
| ![fact sheet](../onepager-1.png) |

- **Start one:** `swiss new onepager ~/Documents/factsheet`, then `swiss watch --open` in that folder.
- **Settings:** all optional, listed under [Settings](#settings). Colour, type sizes and
  language work the same in every template: [Colour, type and spacing](../look.md) and [Language and dates](../language.md).
- **Everyday tasks:** [How do I …?](../how-to.md#text-pictures-and-tables)

## Example

```typst
#show: onepager.with(
  kicker: "Research project · 2026",
  title: "Typographic Grids in Responsive Interfaces",
  lead: "How a fixed 12-column system keeps its order on fluid screens.",
  sidebar: [#stat("48", [participants]) #stat("−13 %", [reading time])],
  footer: [Muster University · max\@example.ch],
  // head-fill: "accent",  // the head on an accent field
)
```

## Settings

| Setting | Default | What it does |
|---|---|---|
| `kicker`, `title`, `lead` | `none` | |
| `date`, `logo` | `none` | top right |
| `sidebar` | `none` | content beside the text; `none` = no sidebar |
| `sidebar-side`, `sidebar-columns` | `"left"`, `4` | `"left"` or `"right"`; its width in grid columns (2–6), including the empty columns of `sidebar-gap` |
| `sidebar-gap` | `0` | empty grid columns between the sidebar and the text (0, 1 or 2), as in the CV; they count in `sidebar-columns` |
| `columns` | `1` | text columns when there is no sidebar: 1, 2, 3, 4 or 6, so they stay on the 12-column grid |
| `footer` | `none` | the bottom row: `[content]`, or [slots](../header-footer.md) |
| `head-fill` | `none` | `"accent"` or `"ink"`: the head in white on a colour field |
| `meta` | `()` | facts row under the head: `(Client: "Muster AG", Duration: "6 months")`, three columns per fact |
| `sidebar-fill` | `none` | `"tint"`: a grey field behind the sidebar |
| `header` | `none` | [slots](../header-footer.md) above the head |
| `equation-numbering` | `"all"` | which equations get a number: `"all"`, `"labelled"` (only those with a label, counted 1, 2, 3) or `none` |
| `tokens`, `accent` | | colour, sizes, margins: [Colour, type and spacing](../look.md) |
