[typst-swiss](../../README.md) › [Docs](../README.md) › Templates

# `poster` — A3 to A0

A conference poster from A3 to A0 that looks like your documents: a big
title, the text in columns with numbered sections, and a footer for
contact details and sources.

**Layout.** The A4 design scaled up: every length token (unit, gutter, margins, type
sizes) is multiplied by the short side of the paper / 210 mm, so an A1
poster has the proportions of an A4 page. Large title, body in grid-aligned
columns with numbered sections, footer row for contact and references.

| A1 poster |
|---|
| ![a1 poster](../poster-1.png) |

- **Start one:** `swiss new poster ~/Documents/poster`, then `swiss watch --open` in that folder.
- **Settings:** all optional, listed under [Settings](#settings). Colour, type sizes and
  language work the same in every template: [Colour, type and spacing](../look.md) and [Language and dates](../language.md).
- **Everyday tasks:** [How do I …?](../how-to.md#slides-posters-worksheets)

## Example

```typst
#show: poster.with(
  title: "Typographic Grids in Responsive Interfaces",
  subtitle: "One sentence with the main finding.",
  authors: ("Max Muster", "Erika Beispiel"),
  institution: "Muster University \\ School of Design",
  event: "Design Research Conference 2026",
  paper: "a1",
  footer: grid(columns: (1fr, 1fr), [*Contact* \ ..], [*Project* \ ..]),
)
```

## Settings

| Setting | Default | What it does |
|---|---|---|
| `title`, `subtitle`, `authors`, `institution` | `none` | `authors`: a name or a list of names |
| `event`, `date` | `none` | top right |
| `logo` | `none` | top left; also `logo` in a header or footer |
| `paper` | `"a1"` | `"a3"`, `"a2"`, `"a1"`, `"a0"` |
| `landscape` | `false` | |
| `columns` | `3` | 1, 2, 3, 4 or 6, so they stay on the 12-column grid |
| `footer` | `none` | the bottom row: `[content]` (contact, URL, QR code), or [slots](../header-footer.md) |
| `head-fill` | `none` | `"accent"` or `"ink"`: the head in white on a colour field |
| `numbering` | `"01"` | section numbers; `none` for plain headings |
| `header` | `none` | [slots](../header-footer.md) above the head |
| `equation-numbering` | `"all"` | which equations get a number: `"all"`, `"labelled"` (only those with a label, counted 1, 2, 3) or `none` |
| `tokens`, `accent` | | colour, sizes, margins: [Colour, type and spacing](../look.md); applied before scaling |

`scale-tokens(t, k)` is exported for your own large formats.
