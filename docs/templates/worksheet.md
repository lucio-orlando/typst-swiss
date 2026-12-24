[typst-swiss](../../README.md) › [Docs](../README.md) › Templates

# `worksheet` — worksheet, exam

Numbered exercises with points, a points table that adds itself up, name
fields, and answer space. The same source gives the solution sheet:
`swiss build main.typ solutions.pdf --input solutions=true`.

| Worksheet |
|---|
| ![worksheet with exercises and answer space](../worksheet-1.png) |

- **Start one:** `swiss new worksheet ~/Documents/worksheet`, then `swiss watch --open` in that folder.
- **Settings:** all optional, listed under [Settings](#settings). Colour, type sizes and
  language work the same in every template: [Colour, type and spacing](../look.md) and [Language and dates](../language.md).
- **Everyday tasks:** [How do I …?](../how-to.md#slides-posters-worksheets)

## Example

```typst
#show: worksheet.with(
  subject: "Typography", course: "Class 3b",
  title: "Worksheet 4: Grid systems",
  duration: "45 min",
  grade: true,
)

#exercise(points: 2, title: [Terms])[
  The space between two columns is called the #blank[gutter].
]
#exercise(points: 3)[
  #choice(correct: (0, 2), columns: 2, [..], [..], [..], [..])
]
#exercise(points: 4)[
  Explain …
  #solution(lines: 4)[Model answer.]          // writing lines for students
]
#exercise(points: 5)[
  Calculate …
  #solution(space: squares(40mm))[Working.]   // 5 mm squares for students
]
```

## Settings

| Setting | Default | What it does |
|---|---|---|
| `title`, `subject`, `course` | `none` | |
| `date`, `duration` | `auto`, `none` | top right |
| `instructions` | `none` | small note under the head |
| `fields` | `auto` | fields to fill in; default name and class; one alone may be a string |
| `points-table` | `true` | points per exercise, total, empty score row |
| `grade` | `false` | grade column in the points table |
| `solutions` | `auto` | `auto` reads `--input solutions=true` |
| `numbering` | `"1"` | exercise numbers: `"1"`, `"A"`, `"a"`, `"I"`, … |
| `answer-style` | `"lines"` | space left by `solution`: `"lines"` or `"squares"` (maths) |
| `header` | `none` | [slots](../header-footer.md) from page 2, e.g. `(left: logo, right: [School])` |
| `footer` | `auto` | title and page number; `none`, or [slots](../header-footer.md) |
| `logo` | `none` | for `logo` in a header or footer |
| `equation-numbering` | `"all"` | which equations get a number: `"all"`, `"labelled"` (only those with a label, counted 1, 2, 3) or `none` |
| `tokens`, `accent` | | colour, sizes, margins: [Colour, type and spacing](../look.md) |
