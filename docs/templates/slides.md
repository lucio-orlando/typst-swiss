[typst-swiss](../../README.md) › [Docs](../README.md) › Templates

# `slides` — presentation, 16:9 or 4:3

> All templates work the same way: `#show: name.with(settings)`, then the
> content. Every setting is optional. Strings from parameters or YAML are
> read as Typst markup (`*bold*`, `_accent_`, `#link(...)`), and files are
> passed as `path("…")`.

`= Section` makes a section slide, `== Title` starts a new slide; the
content between two headings belongs to that slide. A footer with title,
section and "n / N", and a thin progress bar in the accent colour. Own
defaults: 8 mm unit, sizes `12 / 18 / 28 / 54 pt`, no hyphenation.

## Example

```typst
#show: slides.with(
  title: "Grids and Legibility",
  author: "Max Muster",
  event: "Design Research Colloquium",
)

= Results
== Reading time
#split(6)[Text left][#stat("−13 %", [reading time])]

#statement[A consistent grid made reading 13 % faster.]
#focus[Questions?]
#full-image(image("photo.jpg"), caption: [Zurich, 1959])
```

## Settings

| Parameter | Default | |
|---|---|---|
| `title`, `subtitle`, `author`, `event` | `none` | title slide |
| `date` | `auto` | |
| `logo` | `none` | |
| `progress` | `true` | progress bar |
| `aspect` | `"16-9"` | `"16-9"` or `"4-3"` |
| `agenda` | `false` | slide listing the sections after the title slide |
| `slide-numbers` | `true` | "n / total" in the footer |
| `footer` | `auto` | the title; `none` hides the footer, or own content |
| `section-fill` | `"ink"` | section slides: `"ink"`, `"accent"` or `"none"` |
| `tokens`, `accent` | | merged over the presentation defaults |
