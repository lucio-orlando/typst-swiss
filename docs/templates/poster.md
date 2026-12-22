[typst-swiss](../../README.md) › [Docs](../README.md) › Templates

# `poster` — A3 to A0

> All templates work the same way: `#show: name.with(settings)`, then the
> content. Every setting is optional. Strings from parameters or YAML are
> read as Typst markup (`*bold*`, `_accent_`, `#link(...)`), and files are
> passed as `path("…")`.

The A4 design scaled up: every length token (unit, gutter, margins, type
sizes) is multiplied by the short side of the paper / 210 mm, so an A1
poster has the proportions of an A4 page. Large title, body in grid-aligned
columns with numbered sections, footer row for contact and references.

## Example

```typst
#show: poster.with(
  title: "Typographic Grids in Responsive Interfaces",
  subtitle: "One sentence with the main finding.",
  authors: ("Max Muster", "Erika Beispiel"),
  affiliation: "Muster University \\ School of Design",
  event: "Design Research Conference 2026",
  paper: "a1",
  footer: grid(columns: (1fr, 1fr), [*Contact* \ ..], [*Project* \ ..]),
)
```

## Settings

| Parameter | Default | |
|---|---|---|
| `title`, `subtitle`, `authors`, `affiliation` | `none` | |
| `event`, `date` | `none` | top right |
| `logo` | `none` | top left |
| `paper` | `"a1"` | `"a3"`, `"a2"`, `"a1"`, `"a0"` |
| `landscape` | `false` | |
| `columns` | `3` | 2, 3, 4 or 6 stay on the 12-column grid |
| `footer` | `none` | bottom row |
| `band` | `false` | head in white on the accent colour |
| `numbering` | `"01"` | section numbers; `none` for plain headings |
| `tokens`, `accent` | | applied before scaling |

`scale-tokens(t, k)` is exported for your own large formats.
