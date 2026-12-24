[typst-swiss](../../README.md) › [Docs](../README.md) › Templates

# `report` — report, project paper

For reports and project papers: title page, table of contents, numbered
chapters with figures and tables, footnotes, sources and an appendix, all
set up for you.

**Layout.** Running text in columns 5–12; chapter numbers, captions and running heads
hang in the margin column 1–4. Title page, table of contents, numbered
headings, figures/tables/code with captions, footnotes, numbered
(left-aligned) equations, bibliography, page numbers, optional lists of
figures and tables, appendix.

| Title page | Chapter |
|---|---|
| ![report: title page](../report-1.png) | ![report: a chapter with notes in the margin column](../report-3.png) |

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
| `preface`, `management-summary` | `none` | front matter after the title page, each under its own heading on a new page, before the contents |
| `keywords` | `()` | list of strings, on the title page and in the PDF metadata |
| `version` | `auto` | on the title page: the version of the last `revision-history` entry, or e.g. `"1.2"`; `none` leaves it out |
| `revision-history` | `()` | the versions, oldest first: `((version: "1.0", date: datetime(..), author: "Max Muster", change: [..]), ..)`, as a table after the title page |
| `meta` | `()` | extra `(label, value)` pairs on the title page (client, project number, …) |
| `confidential` | `false` | confidentiality mark on the title page |
| `title-page` | `true` | |

### Contents and lists

| Setting | Default | What it does |
|---|---|---|
| `toc`, `toc-depth` | `true`, `2` | table of contents |
| `figures-list`, `tables-list` | `false` | list of figures / tables, left out while the report has none |
| `code-list` | `false` | list of the code with a caption, `code(caption: ..)`; left out while there is none |
| `equations-list` | `false` | list of the equations with a label, each shown with its number; left out while there is none |
| `abbreviations` | `(:)` | `(UI: "User Interface")` for `abbr("UI")` and a list after the contents |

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
| `hang` | `4` | width of the margin column in grid columns |
| `figure-placement` | `none` | `none` (in the text flow), `auto`, `top` or `bottom` (floating) |
| `figure-numbering` | `"continuous"` | `"chapter"`: figures, tables and code numbered by chapter, 2.1, 2.2, and A.1 in the appendix; references and lists follow |
| `footnotes` | `"page"` | `"page"` or `"margin"` (footnotes become sidenotes) |
| `two-sided` | `false` | mirrored margins for printing; margin column on the outside |
| `draft` | `false` | line numbers, visible `todo`s, "Draft" in the footer |
| `todos` | `"hide"` | outside the draft todos are hidden; `"error"` stops the build while any is left |
| `header` | `auto` | title and chapter, from page 2; `none`, or [slots](../header-footer.md) such as `(left: logo)` |
| `footer` | `auto` | draft note and page number; `none`, or [slots](../header-footer.md) |
| `equation-numbering` | `"all"` | which equations get a number: `"all"`, `"labelled"` (only those with a label, counted 1, 2, 3) or `none` |
| `tokens`, `accent` | | colour, sizes, margins: [Colour, type and spacing](../look.md) |

The appendix can also be switched on manually: `#show: appendix` anywhere
in the document.

## Long-form features (`report` and `thesis`)

```typst
Text#sidenote[A numbered note in the margin column.] continues.
Text#margin-note[An unnumbered note, e.g. a definition.] continues.
#todo[Check this number.]         // only visible with draft: true

The #abbr("UI") of …              // first use: "User Interface (UI)", then "UI"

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
  blank.
