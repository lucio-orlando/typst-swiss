[typst-swiss](../README.md) › [Docs](README.md)

# How do I …?

Short answers to the things people want to do, sorted by topic. Each one
shows what to type and links to the full reference. Search (`/` on the
documentation site) finds every question here.

New to typst-swiss? Read [How a document works](basics.md) first: five
minutes, and every answer below makes sense.

## Start and build

### Start a new document

```sh
swiss new                            # choose a template from a menu
swiss new report ~/Documents/report  # or name the template and the folder
```

The folder gets a `main.typ` with the most useful settings already in it,
switched off as `// comments`. Remove the `//` to switch one on. Prefer
forms? `swiss ui ~/Documents/report` lets you pick the template in the
browser. All templates: [Templates](README.md).

### See the PDF while I write

```sh
cd ~/Documents/report
swiss watch --open      # opens main.pdf and rebuilds it on every save
```

Or edit with a preview next to the text: `swiss ui` (in the browser) or
`swiss edit` (in the terminal). See [The `swiss` command](cli.md).

### Find the PDF

It is `main.pdf`, next to `main.typ`. For another name:
`swiss build main.typ report.pdf`.

### Export only some pages, or pictures of the pages

```sh
swiss build main.typ first-page.pdf --pages 1
swiss png --ppi 200                  # main-1.png, main-2.png, …
```

### Make a PDF/A to hand in a thesis

```sh
swiss build --pdf-standard a-2b
```

Many universities ask for PDF/A. For an accessible PDF use
`--pdf-standard ua-1`; Typst then asks for a description (`alt:`) of every
image.

### Work without the terminal

Run `swiss ui` once in a document folder: everything else (settings, text,
CV data, preview) happens in the browser. See
[`swiss ui`](cli.md#swiss-ui--editor-in-the-browser).

## Change the look

The look is the same for every template: `accent:` and `tokens:` in the
`#show:` line. More in [Colour, type and spacing](look.md).

### Change the accent colour

```typst
#show: report.with(title: "…", accent: rgb("#0055a4"))
```

It colours the rules, labels and highlights. Black and grey stay.

### Make the text bigger or smaller

```typst
#show: report.with(…, tokens: (size: (body: 10pt)))
```

The four sizes are `small`, `body`, `large` and `display`; set only the ones
you change. Each must stay larger than the one before.

### Change the margins

```typst
#show: report.with(…, tokens: (margin: (left: 30mm)))
```

The other margins stay. Left and right must differ: the design is
asymmetric on purpose.

### Use another font

```typst
#show: report.with(…, tokens: (font: ("Helvetica Neue",), cap: 0.717))
```

The font has to be installed on your computer. `cap` is its cap height; it
keeps the lines on the grid. Inter ships with typst-swiss.

### Set _highlighted_ text in bold instead of colour

```typst
#show: report.with(…, tokens: (emphasis: "bold"))
```

### Show links in colour or underlined

```typst
#show: report.with(…, tokens: (links: "accent"))   // or "underline"
```

### Line up the numbers in tables

```typst
#show: report.with(…, tokens: (figures: "tabular"))
```

All digits then have the same width.

### Turn off hyphenation

```typst
#show: report.with(…, tokens: (hyphenate: false))
```

The CV and the application dossier never hyphenate.

### Use the same look in all my documents

Make it your house style once:

```sh
swiss style --accent "#007a5e" --logo ~/logo.svg --lang de --region ch
```

Every new document uses it. See
[One look for all your documents](house-style.md).

### Change my house style

Run `swiss style` with the new values (`swiss style --accent "#0055a4"`),
or `swiss style --edit` for sizes, margins or the font. Documents that use
it follow at their next build. `swiss style` alone shows it.

### See the grid while I work

Press **Grid** in `swiss ui`, or build with an input; this works in every
template and leaves the file as it is:

```sh
swiss watch --open --input swiss-grid=true
```

In the free document `swiss`, `show-grid: true` does the same.

## Header and footer

Every template has a header and a footer with three slots: left, middle
and right. All the details:
[Header and footer](header-footer.md).

### Put a logo in the header

```typst
#show: report.with(…,
  logo: path("logo.svg"),
  header: (left: logo),
)
```

Put `logo.svg` next to `main.typ`. The logo is 4 mm tall and hangs from the
same line as the text beside it; the rest of the header stays the
template's own. For your own size: `left: image("logo.svg", height: 6mm)`.

### Put the company address in the footer

```typst
#show: letter.with(…,
  footer: (left: [Muster AG · Bahnhofstrasse 1 · 8001 Zürich · muster.ch]),
)
```

The rest of the footer stays the template's own. With the default footer of
a letter or CV, a one-page document has no footer; once you set your own,
it is on every page. A letter numbers its pages in the follow-up header.

### Number the pages as "Page 3 of 12"

```typst
#show: report.with(…, footer: (right: [Page #page-number of #page-count]))
```

### Show the header on the first page too

Add `first: true`: `header: (left: logo, first: true)`. The title pages of
report and thesis stay without it.

### Put a line of text at the top of every page

```typst
#show: swiss.with(…, header: (left: [Muster AG], right: [Internal], first: true))
```

`chapter`, `doc-title` and `today` fill in the chapter, the title and
today's date.

### Turn off the header or the footer

`header: none` or `footer: none`. To empty one slot only, set it to
`none`: `footer: (left: none)`.

### Use the same logo in all my documents

`swiss style --logo ~/logo.svg`: every new document then shows it in its
place (title page, letterhead, title slide), and `logo` works in every
header and footer. See
[One look for all your documents](house-style.md).

### Put the logo on every slide

```typst
#show: slides.with(…, logo: path("logo.svg"), header: (right: logo))
```

Title and section slides stay without it.

## Language and dates

### Write in German, French, Italian or Spanish

```typst
#show: letter.with(…, tokens: (lang: "de"))      // "fr", "it", "es"; "en" is the default
```

Labels ("Inhalt", "Seite", "Beilagen"), dates ("14. März 2026"), quotes and
hyphenation follow the language.

### Use Swiss quotation marks «…»

```typst
#show: letter.with(…, tokens: (lang: "de", region: "ch"))
```

### Write the date myself

```typst
date: auto,                                    // today (the default)
date: datetime(year: 2026, month: 3, day: 14), // written in the document language
date: "Spring 2026",                           // exactly this text
date: none,                                    // no date
```

## Text, pictures and tables

The basics (headings, bold, lists, links) are in
[Writing text](basics.md#writing-text).

### Add a picture with a caption

```typst
#figure(
  image("photo.jpg", width: 80%),
  caption: [The grid of the 1959 poster.],
)
```

The picture file lies in the document folder. Without a caption, just
`#image("photo.jpg", width: 50%)`.

### Add a table

```typst
#figure(
  table(
    columns: 3,
    table.header[Year][Students][Change],
    [2024], [120], [+4 %],
    [2025], [131], [+9 %],
  ),
  caption: [Students per year.],
)
```

The design draws the lines: a rule under the header, hair lines between
the rows.

### Add a footnote or a note in the margin

```typst
Text#footnote[At the foot of the page.] continues.
Text#sidenote[In the margin column, next to this line.] continues.
```

`sidenote` and `margin-note` work in `report` and `thesis`. To turn all
footnotes into margin notes: `footnotes: "margin"`.

### Leave room for a picture that is missing
<!-- search: placeholder, missing image, picture later, platzhalter, empty figure -->

```typst
#figure(placeholder(width: 60%, height: 40mm)[Floor plan], caption: [The lab])
```

A grey field with a hair rule, its size in the corner ("96 × 40 mm") and
what goes there. The height is rounded up to whole units, so the text
after it stays on the grid. Swap in the `image(..)` when you have it.

### Write theorems, definitions and proofs
<!-- search: theorem, definition, lemma, proof, example, maths notes, satz, beweis -->

```typst
#theorem(title: "Pythagoras")[$a^2 + b^2 = c^2$] <pyth>
#proof[…]
As @pyth shows, …
```

`theorem`, `definition`, `lemma` and `example` are numbered and can be
referenced; `proof` ends with a small square. They share one counter,
or count each on its own with `theorem-counter: "separate"`. [All of
them](building-blocks.md#theorems-definitions-and-proofs).

### Cite sources and add a bibliography

Export your sources as a `.bib` file (Zotero, Citavi, Mendeley …), put it
in the document folder, then:

```typst
#show: thesis.with(…, bibliography: path("refs.bib"), citation-style: "apa")

As shown by @muster2024, …       // cites the entry with the key muster2024
```

The bibliography appears at the end. Other styles: `"ieee"`,
`"chicago-author-date"`, `"mla"`, …

### Split a long document into several files

```typst
#include "chapters/introduction.typ"
#include "chapters/method.typ"
```

The `thesis` starter is already set up like this.

### Start a new page

```typst
#pagebreak()
```

### Put things side by side

```typst
#span-row(
  (8, [The text, eight grid columns wide.]),
  (4, [A note, the other four.]),
)
```

The numbers are grid columns and add up to 12. More pieces like this:
[Building blocks](building-blocks.md).

### Write an e-mail address in the text

`max\@example.ch`: in the text, a bare `@` starts a citation. In settings
and in `data.yaml` it works as it is.

## CV

### Start my CV

```sh
swiss new cv ~/Documents/cv
```

Your details go into `data.yaml`, the layout settings into `main.typ`. With
`swiss ui ~/Documents/cv`, `data.yaml` is a form. Every field:
[The data file](templates/cv.md#the-data-file).

### Add my photo

Put the photo into the CV folder, name it in `data.yaml` and switch on the
line in `main.typ`:

```yaml
photo: photo.jpg
```

```typst
#show: cv.with(data: data, photo: path(data.photo))
```

A 4:5 portrait fits best; others are cropped.

### Add a section or an entry

```yaml
sections:
  - title: Experience
    entries:
      - date: 2023 – today
        title: Interaction Designer
        org: Muster AG
        location: Zurich
        bullets: [Led the design system, Ran the user tests]
  - title: Languages
    entries:
      - label: German
        text: Native
```

### Put the short sections in a narrow column

Move them from `sections:` to `sidebar:` in `data.yaml`. The photo and the
contact details go there too. `sidebar-side: "right"` in `main.typ` moves the
column to the right.

### Make a German version of my CV

Copy `data.yaml` to `data-de.yaml` and translate it. Then a second file
`main-de.typ`:

```typst
#import "@local/swiss:0.10.0": *
#let data = yaml("data-de.yaml")
#show: cv.with(data: data, photo: path(data.photo), tokens: (lang: "de", region: "ch"))
```

Build it with `swiss build main-de.typ`.

### Make a version for job portals

Portals that read your PDF can lose the dates in the date column. Build a
second copy with the dates under each title:

```typst
#show: cv.with(data: data, photo: path(data.photo), dates: "inline")
```

Why: [Upload forms (ATS)](templates/cv.md#upload-forms-ats).

### Fit long dates

For dates like "September 2021 – today", make the date column wider:
`label-columns: 3`.

### Make an anonymous CV

```typst
#show: cv.with(data: data, anonymous: true)
```

No photo, no name, no contact details; the role stands at the top. See
[Anonymous applications](templates/cv.md#anonymous-applications).

### Show skill levels

Give an entry `level: 4` (of 5) and set `skills-style: "squares"`: five
small squares, four of them black. See
[Skill levels](templates/cv.md#skill-levels).

### Keep the CV on one page

`one-page: true` stops the build when it runs onto a second page.

## Job applications

### Make an application for a company

From your CV folder:

```sh
swiss apply "Beispiel AG" --position "Interaction Designer"
cd application-beispiel-ag
swiss watch --open
```

It copies your CV data and photo into a new folder and starts the letter.
Write the letter in `main.typ`; the contents page and the CV follow. See
[`dossier`](templates/dossier.md).

### Add references and diplomas

Put the PDFs into `documents/` and list them in `main.typ`:

```typst
documents: (
  (title: "Reference Muster AG", file: path("documents/reference.pdf")),
  (title: "Bachelor diploma", file: path("documents/diploma.pdf")),
),
```

They are added at full size, listed in the contents and as enclosures.

### Sign the letter

Put `signature.png` next to your CV data before `swiss apply`, or into the
application folder, and set:

```typst
signature: image("signature.png", height: 12mm),
```

### Check the file before I upload it

`swiss build` warns when the PDF is larger than 5 MB and when a document is
a scan without text, which portals cannot read. See
[Before you send it](templates/dossier.md#before-you-send-it).

## Letters

### Write a letter longer than one page

Just keep writing. From the second page, a header names the recipient, the
date and the page ("2 / 3"), as Swiss business letters do, and the footer
names you and the subject. Your own: `header: (left: logo)` keeps the date
and the page number; `header: none` leaves it out.

### Use an envelope with the window on the left

```typst
#show: letter.with(…, window: "left")
```

### Let several people sign

```typst
signer: ("Max Muster", "Erika Beispiel"),
signature: (image("max.png", height: 12mm), image("erika.png", height: 12mm)),
```

### Add a reference line, enclosures or copies

```typst
references: ("Your reference": "AB 12", "Our reference": "MM"),
enclosures: ("CV", "References"),
cc: ("Erika Beispiel",),
```

All settings: [`letter`](templates/letter.md#settings).

## Reports and theses

Everything a long document needs, in the order it appears in the PDF.
All of it works the same in `report` and `thesis`, one-sided and
two-sided; a list or table stays out of the PDF while it is empty. Every
setting: [`report`](templates/report.md#settings),
[`thesis`](templates/thesis.md#settings).

### Write an article in two columns
<!-- search: paper, journal, conference, two columns, abstract -->

```sh
swiss new article ~/Documents/article
```

```typst
#show: article.with(title: "…", abstract: […], columns: 2, bibliography: path("refs.bib"))
```

No title page: the title, the authors and the abstract open the first
page, the text follows in two columns of six grid columns; `columns: 1`
keeps one column with the margin column of the report. A figure across
both columns takes `placement: top, scope: "parent"`. See
[article](templates/article.md).

### Leave out the title page or the table of contents
<!-- search: no title page, no contents, toc -->

```typst
#show: report.with(…, title-page: false, toc: false)
```

### Add a preface or a management summary
<!-- search: foreword, vorwort, executive summary, management summary, front matter -->

```typst
#show: report.with(…,
  preface: [I thank …],
  management-summary: [The study shows …],
)
```

Each gets its own heading ("Preface", "Management summary", in the
document language) and its own page before the contents. In the `thesis`
they open the front matter after the revision history, before the abstract.

### Keep a revision history
<!-- search: version, versions, change log, document history, änderungsverzeichnis, revision table -->

```typst
#show: report.with(…, revision-history: (
  (version: "0.9", date: datetime(year: 2026, month: 5, day: 15),
   author: "Max Muster", change: [Draft for review]),
  (version: "1.0", date: datetime(year: 2026, month: 6, day: 12),
   author: "Max Muster", change: [Final version]),
))
```

A table of the versions, oldest first, after the title page. The title
page shows the last version ("1.0") by itself; `version: "1.1"` sets it by
hand, `version: none` leaves it out. Only `version` is required in an
entry.

### Mark it as a draft, in review or final
<!-- search: draft, review, final, status, todo, to-do, line numbers, entwurf, unfinished -->

```typst
#show: report.with(…, status: "review")   // "draft", "review" or "final"

#todo[Check this number.]     // shown in a draft or in review
```

The status stands on the title page, in the accent colour while the
document is not final. It decides the rest:

| `status` | Line numbers and visible todos | A todo that is left |
|---|---|---|
| `"draft"`, `"review"` | yes, and the status in the footer | shown in the margin |
| `"final"` | no | stops the build: `3 todos are left, on pages 4, 9` |
| none (default) | no | hidden, `swiss build` says how many and where |

`draft: true` or `false` and `todos: "hide"` or `"error"` override this
when you need to; `draft: true` with `status: "final"` stops the build,
as the two contradict each other. [Status, draft and version in
detail](templates/report.md#status-draft-and-version).

### Review a draft: comments, changes and a watermark
<!-- search: review, comment, reviewer, track changes, added, removed, strikethrough, watermark, wasserzeichen, kommentar, list of todos -->

```typst
#show: report.with(…, status: "review", watermark: auto, todos-list: true)

The grid has #removed[ten] #added[twelve] columns.
#comment(author: "MM")[Is this still true?]
```

In draft mode:

- `comment` stands in the margin column, the author in bold.
- `added` text is underlined in the accent colour, `removed` text grey
  and struck through.
- `watermark: auto` sets the status ("In review") behind the text,
  once in the middle of every page, in the lightest grey and flush left,
  so the text stays readable. Any word works too: `watermark: "Confidential"`, also in a
  final document.
- `todos-list: true` lists the todos with their pages, linked, after the
  other lists.

Set `status: "final"` and only the added text is left: comments, removed
text, the todo list and the automatic watermark are gone.

### Count the words
<!-- search: word count, words, characters, reading time, wörter zählen, zeichen, length -->

```sh
swiss count
```

```text
main.typ: the main text, from the first chapter to the last
  8412 words · 54107 characters (46031 without spaces) · about 37 min to read at 230 words a minute
```

It says what it counted: in a report or thesis the main text (not the
title page, front matter, bibliography or appendix), in the other
templates the text after the `#show:` line, in a CV its data. Code,
equations, todos, comments and removed text never count.

### Explain abbreviations
<!-- search: abbreviation, acronym, abkürzung, abbr, list of abbreviations -->

```typst
#show: report.with(…, abbreviations: (UI: "User Interface"))

The #abbr("UI") of …     // first time "User Interface (UI)", then "UI"
```

A list of all abbreviations follows the table of contents, and every
`abbr` links to its entry.

### Define terms in a glossary
<!-- search: glossary, glossar, terms, definitions, term, word list -->

```typst
#show: report.with(…, glossary: (
  "Baseline grid": [Lines one unit apart on which the body text sits.],
))

Text sits on the #term("Baseline grid").            // the term, linked
The #term("Baseline grid")[baseline grids] of …     // other words, same link
```

The glossary works like the abbreviations: a list on the grid after the
contents, sorted without regard to case and accents, each `term` linked
to its definition. A `term` that is not in the glossary stops the build.

### List the symbols
<!-- search: symbols, list of symbols, symbolverzeichnis, notation, units, nomenclature, formula symbols -->

```typst
#show: thesis.with(…, symbols: (
  (symbol: $v$, unit: [m/s], meaning: [Speed]),
  (symbol: $F_"max"$, unit: [N], meaning: [Largest force on the beam]),
  (symbol: $phi$, meaning: [Relative humidity]),       // no unit
))
```

A table of symbol, unit and meaning, in the order you give, after the
list of abbreviations.

### Make an index
<!-- search: index, register, stichwortverzeichnis, keyword index, page numbers of terms -->

```typst
#show: report.with(…, index: true)

The #index("Grid")grid places … #index("Baseline grid", "Unit")  // invisible marks
```

Each mark records the page it is on. At the end of the document the index
lists the terms by letter, sorted without regard to case and accents, with
their pages, linked, in columns of four page columns. Without marks there is
no index.

### Add the abstract in a second language
<!-- search: abstract, zusammenfassung, résumé, second language, keywords -->

```typst
#show: thesis.with(…, abstract: [English text …], abstracts: (de: [Deutscher Text …]))
```

### Add the declaration of originality
<!-- search: declaration, selbständigkeitserklärung, eigenständigkeitserklärung, plagiarism, signature -->

The `thesis` has one at the end, in the document language. Put it at the
front with `declaration-position: "front"`, write your own with
`declaration: [ … ]`, or leave it out with `declaration: none`.

### Declare the AI tools I used
<!-- search: ai, chatgpt, copilot, ai tools, ki, declaration of ai use -->

```typst
#show: thesis.with(…, ai-tools: (
  (name: "ChatGPT", purpose: [Language editing], sections: ("1", "5")),
))
```

A table of the tools, what you used them for and where, before the
declaration (in the `report`, and in a thesis without a declaration: after
the bibliography).

### Group chapters into parts: Part I, Part II
<!-- search: part, parts, teil, part i, book parts -->

```typst
#part[Foundations]
= Grid
= Type
#part[Application]
= Colour            // chapter 3: chapter numbers run on
```

Each part opens a page of its own, in the style of a chapter opening, with
"Part I" above its title; in a two-sided document on the right, the page
behind it left blank. The contents list the parts with their chapters.

### Show the sections at the start of each chapter
<!-- search: mini-toc, minitoc, chapter contents, chapter overview, sections -->

```typst
#show: thesis.with(…, mini-toc: true)
```

Under each numbered chapter heading: its sections with their pages, then
the text. A chapter without sections has none.

### Start every chapter on a new page
<!-- search: chapter on new page, pagebreak, page break -->

`chapter-pagebreak: true` in `report`. In `thesis` every chapter starts on
a new page anyway.

### Turn a page to landscape for a wide table
<!-- search: landscape, querformat, wide table, rotate page, sideways, flipped -->

```typst
#landscape-page[
  #figure(table(columns: 12, ..), caption: [All sites, all months.])
]
```

The page is turned to landscape and keeps everything else: margins, the
margin column with sidenotes and captions, running heads, page numbers and,
in a two-sided document, its side of the spread. The 12 columns span the
long edge. The text goes on, after it, on the next page.

### Add an appendix
<!-- search: appendix, anhang, annex -->

```typst
#show: report.with(…, appendix: include "appendix.typ")
```

Its headings are numbered A, A.1, … Or switch it on in the text with
`#show: appendix`.

### Print on both sides
<!-- search: two-sided, double-sided, duplex, recto verso, doppelseitig -->

```typst
#show: thesis.with(…, two-sided: true)
```

The margin column and page numbers move to the outer edge, and chapters
start on a right-hand page.

### Leave room for the binding
<!-- search: binding, binding offset, bundsteg, bound, spiral, glue binding, gutter margin -->

```typst
#show: thesis.with(…, two-sided: true, binding-offset: 8mm)
```

Adds 8 mm to the inner margin of every page, the title page included, so
the text is not lost in the binding. The 12 columns share the narrower
text area, so everything stays on the grid. It needs `two-sided: true`:
in a one-sided document, widen the left margin instead,
`tokens: (margin: (left: 30mm))`.

## Meetings and business

### Write the minutes of a meeting

```sh
swiss new minutes ~/Documents/minutes
```

Every `=` heading is an agenda item; the agenda in the head lists them by
itself. Write what was said as text, and mark what follows from it:

```typst
#decision[The budget of CHF 184 000 is approved.]
#action(person: "Luca Rossi", due: datetime(year: 2027, month: 2, day: 4))[
  Ask two more printers for an offer.
]
```

All action items come together in a table at the end, with the agenda
item each one belongs to; `actions-list: false` leaves it out. More rows
for the head, such as the chair: `meta: (Chair: "Anna Meier")`. See
[minutes](templates/minutes.md).

### Write an invoice
<!-- search: bill, Rechnung, facture, VAT, MWST, totals -->

```sh
swiss new invoice ~/Documents/invoice
```

List what you charge; the template adds it up, VAT per rate included:

```typst
items: (
  (description: "Design", quantity: 18, unit: "h", price: 140),
  (description: "Book", price: 48.50, vat: 2.6),
),
discount: 5%,
```

Prices that already include the VAT: `prices: "gross"`. No VAT at all:
`vat-rate: none`. The total is rounded to 5 Rappen in CHF and to the cent
in EUR (`rounding: 0.01` for CHF to the cent). See
[invoice](templates/invoice.md).

### Add a QR-bill to an invoice
<!-- search: QR-Rechnung, Einzahlungsschein, payment slip, QR code, IBAN -->

```typst
qr-bill: (iban: "CH44 3199 9123 0008 8901 2"),
```

The payment part with receipt fills the bottom of the last page, with the
total, your address and the recipient's. With a QR-IBAN the reference is
made from the invoice number; with an ordinary IBAN give a Creditor
Reference, `reference: "RF18 5390 0754 7034"`, or none. Scan it with your
banking app before you send a real bill. Every key:
[QR-bill](templates/invoice.md#swiss-qr-bill).

## Slides, posters, worksheets

### Make 4:3 slides

```typst
#show: slides.with(…, aspect: "4-3")
```

New slides start with a heading: `=` for a section slide, `==` for a slide.

### Choose the poster size

```typst
#show: poster.with(…, paper: "a0")      // "a3", "a2", "a1" (default), "a0"
```

Everything scales with it, so the A1 design looks the same on A0.

### Print the solution sheet of a worksheet

```sh
swiss build main.typ solutions.pdf --input solutions=true
```

The same file gives the worksheet and, with this input, the solutions.

### Make two variants of an exam
<!-- search: version A B, Variante, cheating, shuffle -->

```sh
swiss build main.typ exam-b.pdf --input variant=B
```

B has the exercises and the options of every choice in another, fixed
order; `#per-variant(a: [3], b: [5])` changes numbers. See
[Two variants](templates/worksheet.md#two-variants).

### Leave squares instead of lines for the answers

```typst
#show: worksheet.with(…, answer-style: "squares")
```

## Updates and versions

### Update typst-swiss

```sh
swiss update
```

### Keep the look of a document when typst-swiss changes

Nothing to do: every document names its version in the first line
(`@local/swiss:0.10.0`), and that version stays as it is. New documents use
the newest release.

### Move a document to a newer version

```sh
swiss upgrade --check    # in the document's folder: which pages would change
swiss upgrade            # move it to the newest release
```

It shows which pages look different, with an image of each change, and
what the [Changelog](../CHANGELOG.md) says about it.
`swiss upgrade --to 0.1.0` goes back. See
[`swiss upgrade`](cli.md#swiss-upgrade--move-a-document-to-a-newer-version).

## Something went wrong

See [Troubleshooting](troubleshooting.md), or run `swiss doctor`: it checks
Typst, the fonts, the library and the command, and says what to do.
