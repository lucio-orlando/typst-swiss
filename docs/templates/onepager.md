[typst-swiss](../../README.md) › [Docs](../README.md) › Templates

# `onepager` — fact sheet, project summary

> All templates work the same way: `#show: name.with(settings)`, then the
> content. Every setting is optional. Strings from parameters or YAML are
> read as Typst markup (`*bold*`, `_accent_`, `#link(...)`), and files are
> passed as `path("…")`.

One A4 page: kicker, title and lead at the top, then a sidebar with key
figures (columns 1–4) next to the text (5–12), or the text in columns.

## Example

```typst
#show: onepager.with(
  kicker: "Research project · 2026",
  title: "Typographic Grids in Responsive Interfaces",
  lead: "How a fixed 12-column system keeps its order on fluid screens.",
  aside: [#stat("48", [participants]) #stat("−13 %", [reading time])],
  footer: [Muster University · max\@example.ch],
  // band: true,     // head on an accent band
)
```

## Settings

| Parameter | Default | |
|---|---|---|
| `kicker`, `title`, `lead` | `none` | |
| `date`, `logo` | `none` | top right |
| `aside` | `none` | sidebar content; `none` = no sidebar |
| `aside-span`, `aside-side` | `4`, `"left"` | sidebar width in columns, `"left"` or `"right"` |
| `columns` | `1` | text columns when there is no sidebar |
| `footer` | `none` | |
| `band` | `false` | head in white on the accent colour |
| `meta` | `()` | facts row under the head: `(Client: "Muster AG", Duration: "6 months")`, three columns per fact |
| `aside-fill` | `false` | grey tint behind the sidebar |
| `tokens`, `accent` | | |
