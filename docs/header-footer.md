[typst-swiss](../README.md) › [Docs](README.md)

# Header and footer

<!-- search: logo, page number, company address, running head, running header, letterhead, page x of y, slots -->

Every template has a header at the top of the page and a footer at the
bottom, each with three slots on the grid: left, middle and right.
`header:` and `footer:` change them, the same way in every template:

```typst
#show: report.with(
  title: "Grids and Legibility",
  logo: path("logo.svg"),
  header: (left: logo, right: [Muster AG · Internal]),
  footer: (left: [Muster AG · Bahnhofstrasse 1 · 8001 Zürich]),
)
```

| Write | You get |
|---|---|
| `auto` | the template's own header or footer (see [below](#each-templates-own-header-and-footer)) |
| `none` | no header or footer |
| `(left: …, middle: …, right: …)` | your slots; the slots you leave out keep the template's own, `none` empties one |
| `first: true`, inside the brackets | also on the first page |
| `[Text]` alone | your text instead of the template's; the page number stays |

The header starts on the second page, so the title page, the letterhead or
the head of the first page stay clean; the footer is on every page.
Everything in them is set small and grey, with a hair rule between them
and the text. A wrong slot name stops the build: `report: header has no
slot "rigth"; use left, middle, right or first`.

## Where the slots sit

- **left** starts at column 1: columns 1–6. In report and thesis it is the
  margin column.
- **middle** follows, up to column 10.
- **right** is columns 11–12, set flush with the right edge, where the
  page number is.

A slot you leave empty gives its columns to the slot on its left, so a
long address in the left slot gets the whole width when the others are
empty. In a two-sided report or thesis the header's left slot and the
footer's right slot sit on the outer edge of every page; the other slots
move with them.

## What you can put in a slot

| Write | You get |
|---|---|
| `[Muster AG]` or `"Muster AG"` | text; markup such as `*bold*` works |
| `logo` | the logo (below), one unit (4 mm) tall, its top on the cap height of the text |
| `page-number` | the page number |
| `page-count` | the number of pages |
| `chapter` | the current chapter |
| `doc-title` | the title of the document |
| `today` | today's date, in the document language |
| `image("seal.svg", height: 6mm)` | any picture, at the size you give it |

Mix them in one slot: `right: [Page #page-number of #page-count]`.

## Each template's own header and footer

| Template | `header: auto` | `footer: auto` |
|---|---|---|
| report | title in the margin column, then the chapter | draft note, page number |
| thesis | the same, but not on the first page of a chapter | draft note, page number |
| letter | from page 2: recipient, date, page number | name and subject, from two pages on |
| cv | none | name, role, page number, from two pages on |
| dossier | the letter's follow-up pages, none in the CV | as in letter and cv |
| summary | none | title, subtitle, page number |
| worksheet | none | title, page number |
| slides | none | title, section, slide number; not on title and section slides |
| one-pager, poster | none | none: give the bottom row as `footer: [..]` or as slots |
| free layout (`swiss`) | none; `header: auto` gives title and subtitle | title, author, page number, from two pages on |

## The logo

`logo: path("logo.svg")` sets the logo of one document. It shows where the
template has a place for it (the title page of report and thesis, the
letterhead instead of your name, the title slide, the head of the poster
and the one-pager) and wherever you write `logo` in a slot. In the CV and
the job application, or for all documents at once, put it into the tokens:
`tokens: (logo: path("logo.svg"))` (see
[House style](house-style.md)).
SVG keeps it sharp at every size.
