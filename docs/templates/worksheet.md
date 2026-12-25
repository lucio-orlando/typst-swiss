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
| `points-table` | `true` | points per exercise, total, empty score row, on the first page; `false` leaves it out, or [place it yourself](#exercises-and-answers) |
| `grade` | `false` | grade column in the points table |
| `solutions` | `auto` | `auto` reads `--input solutions=true` |
| `numbering` | `"1"` | exercise numbers: `"1"`, `"A"`, `"a"`, `"I"`, … |
| `answer-style` | `"lines"` | space left by `solution`: `"lines"` or `"squares"` (maths) |
| `variant` | `auto` | `"A"` or `"B"`: [two versions of one exam](#two-variants); `auto` reads `--input variant=B`, without it `none` |
| `header` | `none` | [slots](../header-footer.md) from page 2, e.g. `(left: logo, right: [School])` |
| `footer` | `auto` | title and page number; `none`, or [slots](../header-footer.md) |
| `logo` | `none` | for `logo` in a header or footer |
| `equation-numbering` | `"all"` | which equations get a number: `"all"`, `"labelled"` (only those with a label, counted 1, 2, 3) or `none` |
| `tokens`, `accent` | | colour, sizes, margins: [Colour, type and spacing](../look.md) |

## Exercises and answers

| Function | What it does |
|---|---|
| `exercise(points: 4, title: [..])[..]` | a numbered exercise, the number in the label column; both settings are optional |
| `solution(lines: 3)[..]` | the solution: shown on the solution sheet; in the student version it leaves `lines` writing lines, or the `space` you give, e.g. `space: squares(40mm)` |
| `blank[12]` | a gap in a sentence: the answer on the solution sheet, an empty line otherwise; `width: 25mm` |
| `choice([..], [..], correct: 1)` | multiple choice; `correct` is the index of the right option, from 0, or a list of them; ticked on the solution sheet; `columns: 2` sets the options side by side |
| `lines(4)` | four empty writing lines, two units apart |
| `squares(40mm)` | a field of 5 mm squares for calculations and sketches; `size: 4mm` |
| `points-overview()` | the points table, where you place it; with `points-table: false` it stands only there; `grade: true` adds the grade column |

## Two variants

For an exam where neighbours should not copy, one file gives two
versions:

```sh
swiss build main.typ exam-a.pdf --input variant=A
swiss build main.typ exam-b.pdf --input variant=B
swiss build main.typ exam-b-solutions.pdf --input variant=B --input solutions=true
```

Variant A keeps the exercises in the order you wrote them. Variant B has
them in another order, numbered 1, 2, 3 again, with the points table to
match, and the options of every `choice` in another order too, the right
ones still ticked on the solution sheet. The order is fixed: every build
of B is the same, so the solutions of B always fit the exam B. The
variant stands in the head and in the footer.

Numbers or words that differ per variant, in the exercise and in its
solution:

```typst
#exercise(points: 2)[
  A line is #per-variant(a: [3], b: [5]) units high. How many millimetres?
  #solution[#per-variant(a: [12 mm], b: [20 mm])]
]
```

| Function | What it does |
|---|---|
| `per-variant(a: .., b: ..)` | content per variant; without a variant, A |
| `choice(.., shuffle: false)` | keeps the options of this choice in their order in B too, e.g. for "all of the above" |

The exercises trade places only among themselves and within their section,
between two headings: the headings, text between the exercises and
anything after the last one stay where they are. Only exercises at the top
level of the document move. A `#set` rule after the `#show` line puts the
rest of the document in its scope, where the exercises cannot move: B then
stops with a message. Set the look in the tokens, or
above the `#show` line.
