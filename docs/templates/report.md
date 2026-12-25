[typst-swiss](../../README.md) › [Docs](../README.md) › Templates

# `report` — report, project paper

For reports and project papers: title page, table of contents, numbered
chapters with figures and tables, footnotes, sources and an appendix, all
set up for you. For long documents there is more, all optional: a preface
and management summary, a revision history, a status (draft, in review,
final), abbreviations, a glossary, a list of symbols, an index, parts,
mini-tocs, landscape pages and a binding offset.

**Layout.** Running text in columns 5–12; chapter numbers, captions and running heads
hang in the margin column 1–4. Title page, table of contents, numbered
headings, figures/tables/code with captions, footnotes, numbered
(left-aligned) equations, bibliography, page numbers, optional lists of
figures and tables, appendix. Every generated list is left out while it
is empty.

| Title page | Chapter |
|---|---|
| ![report: title page](../report-1.png) | ![report: chapters with their numbers in the margin column](../report-3.png) |

- **Start one:** `swiss new report ~/Documents/report`, then `swiss watch --open` in that folder.
- **Settings:** all optional, listed under [Settings](#settings). Colour, type sizes and
  language work the same in every template: [Colour, type and spacing](../look.md) and [Language and dates](../language.md).
- **Everyday tasks:** [How do I …?](../how-to.md#reports-and-theses)

## Example

```typst
#show: report.with(
  title: "Grids and Legibility",
  authors: ((name: "Max Muster", affiliation: "Design"), "Erika Beispiel"),
  institution: "Muster University",
  logo: path("logo.svg"),
  bibliography: path("refs.bib"),
  citation-style: "apa",
  appendix: include "appendix.typ",
  status: "review",                 // on the title page; line numbers for comments
  abbreviations: (UI: "User Interface"),
  glossary: ("Baseline grid": [Lines one unit apart on which the text sits.]),
  index: true,
)
```

## Settings

### Title page

| Setting | Default | What it does |
|---|---|---|
| `title`, `subtitle` | `none` | |
| `authors` | `()` | string, list of strings or `(name:, affiliation:)` |
| `institution` | `none` | |
| `date` | `auto` | `auto` = today, `datetime(..)`, content or `none` |
| `logo` | `none` | `path(..)` or `image(..)`: on the title page, and as `logo` in a header or footer |
| `abstract` | `none` | shown on the title page |
| `keywords` | `()` | list of strings, on the title page and in the PDF metadata; one alone may be a string |
| `meta` | `()` | extra `(label, value)` pairs on the title page (client, project number, …) |
| `confidential` | `false` | confidentiality mark on the title page |
| `title-page` | `true` | |

### Front matter

After the title page, each on a page of its own, before the contents.

| Setting | Default | What it does |
|---|---|---|
| `preface`, `management-summary` | `none` | front matter after the title page, each under its own heading on a new page, before the contents |
| `revision-history` | `()` | the versions, oldest first: `((version: "1.0", date: datetime(..), author: "Max Muster", change: [..]), ..)`, as a table after the title page |

### Status and review

| Setting | Default | What it does |
|---|---|---|
| `status` | `none` | the stage: `"draft"`, `"review"` or `"final"`, on the title page; `draft` and `todos` follow it ([below](#status-draft-and-version)) |
| `draft` | `auto` | line numbers, visible `todo`s and the status in the footer; `auto`: on while the status is `"draft"` or `"review"` |
| `todos` | `auto` | outside the draft todos are hidden; `"error"` stops the build while any is left; `auto`: `"error"` for a final document |
| `todos-list` | `false` | in draft mode, a list of the todos with their pages, linked, after the other lists ([review a draft](../how-to.md#review-a-draft-comments-changes-and-a-watermark)) |
| `watermark` | `none` | a word in the tint grey behind the text, once on every page, at its middle, flush left on the grid; `auto`: the status ("Draft", "In review") while in draft, or any text, e.g. `"Confidential"` |
| `version` | `auto` | on the title page: the version of the last `revision-history` entry, or e.g. `"1.2"`; `none` leaves it out |

How they work together: [Status, draft and version](#status-draft-and-version).

### Contents and lists

| Setting | Default | What it does |
|---|---|---|
| `toc`, `toc-depth` | `true`, `2` | table of contents |
| `figures-list`, `tables-list` | `false` | list of figures / tables, left out while the report has none |
| `code-list` | `false` | list of the code with a caption, `code(caption: ..)`; left out while there is none |
| `equations-list` | `false` | list of the equations with a label, each shown with its number; left out while there is none |
| `abbreviations` | `(:)` | `(UI: "User Interface")` for `abbr("UI")` and a list after the contents |
| `symbols` | `()` | `((symbol: $v$, unit: [m/s], meaning: [Speed]), ..)`, a table after the abbreviations; `unit` may be left out |
| `mini-toc` | `false` | `true`: the sections of each numbered chapter, with their pages, under its heading; left out in a chapter without sections |
| `index` | `false` | `true`: an index of the terms marked with `index("Grid")`, after the appendix ([how-to](../how-to.md#make-an-index)) |
| `glossary` | `(:)` | `("Baseline grid": [..])` for `term("Baseline grid")` and a list after the abbreviations and symbols ([how-to](../how-to.md#define-terms-in-a-glossary)) |

### Chapters and headings

| Setting | Default | What it does |
|---|---|---|
| `numbering` | `"1.1"` | heading numbering |
| `chapter-pagebreak` | `false` | start every chapter on a new page |
| `short-title` | `auto` | shorter title for the running head |

### Sources and appendix

| Setting | Default | What it does |
|---|---|---|
| `bibliography` | `none` | `path("refs.bib")` (BibTeX or Hayagriva YAML) or `bibliography(..)` |
| `citation-style` | `"ieee"` | any Typst style (`"apa"`, `"chicago-author-date"`, `"mla"`, `"harvard-cite-them-right"`, …) or `path("style.csl")` |
| `ai-tools` | `()` | the AI tools you used, as a table after the bibliography: `((name: "ChatGPT", purpose: "Outline", sections: "1–3"),)`; `sections` is text or a list |
| `appendix` | `none` | content after the bibliography, numbered A, A.1, … |

### Page layout

| Setting | Default | What it does |
|---|---|---|
| `hang` | `4` | width of the margin column in whole grid columns, 0 to 8 |
| `figure-placement` | `none` | `none` (in the text flow), `auto`, `top` or `bottom` (floating) |
| `figure-numbering` | `"continuous"` | `"chapter"`: figures, tables and code numbered by chapter, 2.1, 2.2, and A.1 in the appendix; references and lists follow |
| `footnotes` | `"page"` | `"page"` or `"margin"` (footnotes become sidenotes) |
| `two-sided` | `false` | mirrored margins for printing; margin column on the outside |
| `binding-offset` | `0pt` | extra inner margin for the binding, e.g. `8mm`, on every page; only with `two-sided: true` |
| `header` | `auto` | title and chapter, from page 2; `none`, or [slots](../header-footer.md) such as `(left: logo)` |
| `footer` | `auto` | draft note and page number; `none`, or [slots](../header-footer.md) |
| `equation-numbering` | `"all"` | which equations get a number: `"all"`, `"labelled"` (only those with a label, counted 1, 2, 3) or `none` |
| `theorem-counter` | `"shared"` | `"shared"`: theorems, definitions, lemmas and examples counted together (1, 2, 3); `"separate"`: each kind on its own ([study blocks](../building-blocks.md#theorems-definitions-and-proofs)) |
| `tokens`, `accent` | | colour, sizes, margins: [Colour, type and spacing](../look.md) |

The appendix can also be switched on manually: `#show: appendix` anywhere
in the document.

## Long documents

For the `report` and the `thesis` alike.

```typst
Text#sidenote[A numbered note in the margin column.] continues.
Text#margin-note[An unnumbered note, e.g. a definition.] continues.
#todo[Check this number.]         // shown in a draft or in review (status, or draft: true)

The #abbr("UI") of …              // first use: "User Interface (UI)", then "UI"
On the #term("Baseline grid") …   // a glossary term, linked to its definition
#index("Grid")                    // an entry of the index (index: true)
#part[Foundations]                // Part I, on a page of its own
#landscape-page[#figure(table(..))]  // a page turned for a wide table

#wide(figure(image("wide.png"), caption: [Uses the margin column too.]))
#figure(placement: bottom, ..)    // float a single figure
```

- **Sidenotes** align with the line they belong to, stack when they would
  overlap and share one numbering with `#footnote` (which becomes a
  sidenote with `footnotes: "margin"`).
- **Floating figures** (`figure-placement: auto`) never float above a
  chapter opening; on such pages they go to the bottom.
- **Two-sided** documents put the margin column, running heads and page
  numbers on the outer edge, and empty filler pages before chapters stay
  blank. `binding-offset: 8mm` adds room for the binding on the inside.
- **Without a margin column** (`hang: 0`) sidenotes and margin notes
  become footnotes.

### Abbreviations, glossary, symbols and index

All four are lists the template sets for you, on label rows or tables on
the grid, and leaves out while they are empty:

| You write | In the text | The list |
|---|---|---|
| `abbreviations: (UI: "User Interface")` | `#abbr("UI")`: "User Interface (UI)" the first time, then "UI" | after the contents, sorted |
| `glossary: ("Grid": [The columns …])` | `#term("Grid")`, or `#term("Grid")[grids]` for other words | after the symbols, sorted |
| `symbols: ((symbol: $v$, unit: [m/s], meaning: [Speed]),)` | the symbol, in your equations | after the abbreviations, in your order |
| `index: true` | `#index("Grid")` where the term is (invisible) | at the end, by letter, with pages |

Every `abbr` and `term` links to its entry, in the colour of the text
around it. Sorting ignores case and accents: "Überlauf" comes after
"Typ". A `term` that is not in the glossary stops the build and names it.

### Parts and landscape pages

- `#part[Foundations]` opens a page of its own before the next chapter:
  "Part I" in the accent colour above the title, the rule of a chapter
  opening, no running head. Chapter numbers run on across parts; the
  contents list the parts with their chapters.
- `#landscape-page[..]` turns one page for a wide table or figure. It keeps
  the margins, the margin column with its captions and sidenotes, the
  running heads and the page number; the 12 columns span the long edge.

### Status, draft and version

Four settings say where a document stands, and each has one job:

| Setting | What it is | Default |
|---|---|---|
| `status` | the stage, on the title page: `"draft"`, `"review"`, `"final"` | `none`: no status |
| `draft` | the review aids: line numbers, visible todos, the status and date in the footer | `auto`: on for `"draft"` and `"review"` |
| `todos` | what a todo does outside the draft | `auto`: `"error"` for `"final"`, else hidden |
| `version` | the version on the title page | `auto`: the last `revision-history` entry |

Set the status and the rest follows: a document in review gets line
numbers for the comments, a final one stops the build while a todo is
left. `draft: true` alone still works as before; together with
`status: "final"` it stops the build, as the two contradict each other.

In draft mode the review aids show; outside it they leave nothing on the
page:

| In the text | In draft mode | Outside the draft |
|---|---|---|
| `todo[..]` | an accent field in the margin column | hidden, counted by `swiss build` |
| `comment(author: "MM")[..]` | the author in bold, then the text, in the margin column | gone |
| `added[..]` | underlined in the accent colour | plain text |
| `removed[..]` | grey, struck through with a hair line | gone |
| `todos-list: true` | a list of the todos with their pages | left out |
| `watermark: auto` | the status behind the text | none |
