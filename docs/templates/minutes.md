[typst-swiss](../../README.md) › [Docs](../README.md) › Templates

# `minutes` — minutes of a meeting

Who met, when and where, the agenda, and for every item what was said,
decided and who does what by when. The agenda items are the `=` headings,
numbered, with the number in the margin column; decisions and action
items carry their label there. All action items are collected in one
table at the end, each with the agenda item it came from.

| Minutes |
|---|
| ![minutes: head, agenda, decisions and action items](../minutes-1.png) |

- **Start one:** `swiss new minutes ~/Documents/minutes`, then `swiss watch --open` in that folder.
- **Settings:** all optional, listed under [Settings](#settings). Colour, type sizes and
  language work the same in every template: [Colour, type and spacing](../look.md) and [Language and dates](../language.md).
- **Everyday tasks:** [How do I …?](../how-to.md#write-the-minutes-of-a-meeting)

## Example

```typst
#show: minutes.with(
  title: "Steering committee 4",
  date: datetime(year: 2027, month: 1, day: 14),
  time: "14:00–15:30",
  place: "Zurich, room 3.14",
  attendees: ("Anna Meier (chair)", "Luca Rossi", "Sophie Favre"),
  absent: ("Peter Huber",),
)

= Budget 2027

Luca Rossi presented the budget.

#decision[The budget of CHF 184 000 is approved.]

#action(person: "Luca Rossi", due: datetime(year: 2027, month: 2, day: 4))[
  Ask two more printers for an offer.
]
```

## Settings

| Setting | Default | What it does |
|---|---|---|
| `title` | `auto` | the title over the head; `auto` is "Minutes" in the document language |
| `short-title` | `auto` | the title in the running head from page 2; `auto` is the title |
| `date` | `auto` | the date of the meeting; `auto` is today, `none` leaves the row out |
| `time` | `none` | e.g. `"14:00–15:30"`, after the date |
| `place` | `none` | where the meeting took place |
| `attendees` | `()` | the people present, a list of names; one alone may be a string |
| `absent` | `()` | the people excused |
| `meta` | `()` | more rows for the head, e.g. `(Chair: "A. Meier", Minutes: "B. Rossi")` |
| `agenda` | `auto` | the agenda in the head: `auto` lists the `=` headings, linked to them; a list of items instead, or `none` |
| `actions-list` | `true` | the table of all action items at the end; `false` leaves it out |
| `numbering` | `"1.1"` | numbers of the agenda items (`=`) and their parts (`==`) |
| `header` | `auto` | title and agenda item, from page 2; `none`, or [slots](../header-footer.md) |
| `footer` | `auto` | page number; `none`, or [slots](../header-footer.md) |
| `logo` | `none` | for `logo` in a header or footer |
| `tokens`, `accent` | | colour, sizes, margins: [Colour, type and spacing](../look.md) |

Rows of the head without a value are left out: minutes without `place`
show no "Place" row.

## Decisions and action items

| Function | What it does |
|---|---|
| `decision[..]` | a decision, its label in the margin column |
| `action(person: .., due: ..)[..]` | an action item: the task, who does it (a name or a list of names) and by when (a `datetime`, or text such as `"Next meeting"`); both are optional |

The table of action items lists them in the order of the minutes, with the
agenda item each one belongs to, linked to it. It has its own heading
("Action items", "Pendenzen", "Actions", "Azioni"), which the header and
the PDF bookmarks show, but the agenda leaves out.

Both functions work in the other templates too; without a margin column
the label stands before the text.
