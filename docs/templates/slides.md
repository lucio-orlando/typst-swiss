[typst-swiss](../../README.md) › [Docs](../README.md) › Templates

# `slides` — presentation, 16:9 or 4:3

Slides for a talk, in 16:9 or 4:3. Every heading starts a slide, so a
talk is a list of headings with the content under them.

**How it works.** `= Section` makes a section slide, `== Title` starts a new slide; the
content between two headings belongs to that slide. A footer with title,
section and "n / N", and a thin progress bar in the accent colour. Own
defaults: 8 mm unit, sizes `12 / 18 / 28 / 54 pt`, no hyphenation.

| Title | Content | Table | Statement |
|---|---|---|---|
| ![title](../slides-1.png) | ![content](../slides-4.png) | ![table](../slides-6.png) | ![statement](../slides-7.png) |

- **Start one:** `swiss new slides ~/Documents/talk`, then `swiss watch --open` in that folder.
- **Settings:** all optional, listed under [Settings](#settings). Colour, type sizes and
  language work the same in every template: [Colour, type and spacing](../look.md) and [Language and dates](../language.md).
- **Everyday tasks:** [How do I …?](../how-to.md#slides-posters-worksheets)

## Example

```typst
#show: slides.with(
  title: "Grids and Legibility",
  authors: "Max Muster",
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

| Setting | Default | What it does |
|---|---|---|
| `title`, `subtitle`, `authors`, `event` | `none` | title slide; `authors`: a name or a list of names |
| `date` | `auto` | |
| `logo` | `none` | on the title slide; also `logo` in a header or footer |
| `progress` | `true` | progress bar |
| `aspect` | `"16-9"` | `"16-9"` or `"4-3"` |
| `agenda` | `false` | slide listing the sections after the title slide |
| `page-numbers` | `"1 / 1"` | slide number in the footer: `"1 / 1"`, `"1"` or `none` |
| `footer` | `auto` | title, section and slide number; `none`, your own title as `[Text]`, or [slots](../header-footer.md) |
| `section-fill` | `"ink"` | behind section slides: `"ink"`, `"accent"` or `none` |
| `header` | `none` | [slots](../header-footer.md), e.g. `(right: logo)` for the logo on every slide; the top margin grows to three units to make room |
| `equation-numbering` | `none` | which equations get a number: `"all"`, `"labelled"` (only those with a label, counted 1, 2, 3) or `none` |
| `tokens`, `accent` | | colour, sizes, margins: [Colour, type and spacing](../look.md); merged over the presentation defaults |

## Slides of their own

| Function | What it does |
|---|---|
| `statement[..]` | a slide with one sentence in the display size, bold, in the middle of the slide |
| `focus[..]` | a slide in the accent colour, the text white in the display size: for a question, a pause or the end |
| `full-image(image(..), caption: [..])` | a picture over the whole slide, cut to fill it; the caption small on white at the bottom left, on the margin |

None of them has the footer or the progress bar.
