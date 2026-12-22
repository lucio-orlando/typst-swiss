[typst-swiss](../../README.md) › [Docs](../README.md) › Templates

# `summary` — exam summary

> All templates work the same way: `#show: name.with(settings)`, then the
> content. Every setting is optional. Strings from parameters or YAML are
> read as Typst markup (`*bold*`, `_accent_`, `#link(...)`), and files are
> passed as `path("…")`.

Two columns (6 grid columns each), dense typography with its own default
sizes (`6.5 / 7.5 / 9 / 16 pt`), narrower margins, no title page, just a
header strip.

## Example

```typst
#show: summary.with(
  title: "Linear Algebra",
  subtitle: "Module MA-201",
  author: "Max Muster",
  numbering: "1.1",
)
```

## Settings

| Parameter | Default | |
|---|---|---|
| `title`, `subtitle`, `author` | `none` | |
| `date` | `auto` | |
| `columns` | `2` | `3` works well with `flipped: true` |
| `flipped` | `false` | landscape |
| `numbering` | `none` | e.g. `"1.1"` |
| `column-rule` | `false` | hair rule in the middle of each column gutter |
| `column-break` | `false` | every `=` heading starts a new column |
| `toc` | `false` | compact table of contents at the start |
| `tokens`, `accent` | | merged over the compact defaults |
