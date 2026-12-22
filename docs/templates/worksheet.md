[typst-swiss](../../README.md) › [Docs](../README.md) › Templates

# `worksheet` — worksheet, exam

> All templates work the same way: `#show: name.with(settings)`, then the
> content. Every setting is optional. Strings from parameters or YAML are
> read as Typst markup (`*bold*`, `_accent_`, `#link(...)`), and files are
> passed as `path("…")`.

Numbered exercises with points, a points table that adds itself up, name
fields, and answer space. The same source gives the solution sheet:
`swiss build main.typ solutions.pdf --input solutions=true`.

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

| Parameter | Default | |
|---|---|---|
| `title`, `subject`, `course` | `none` | |
| `date`, `duration` | `auto`, `none` | top right |
| `instructions` | `none` | small note under the head |
| `fields` | `auto` | fields to fill in; default name and class |
| `points-table` | `true` | points per exercise, total, empty score row |
| `grade` | `false` | grade column in the points table |
| `solutions` | `auto` | `auto` reads `--input solutions=true` |
| `numbering` | `"1"` | exercise numbers: `"1"`, `"A"`, `"a"`, `"I"`, … |
| `answer-style` | `"lines"` | space left by `solution`: `"lines"` or `"squares"` (maths) |
| `tokens`, `accent` | | |
