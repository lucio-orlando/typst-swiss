[typst-swiss](../../README.md) › [Docs](../README.md) › Templates

# `report` — report, project paper

> All templates work the same way: `#show: name.with(settings)`, then the
> content. Every setting is optional. Strings from parameters or YAML are
> read as Typst markup (`*bold*`, `_accent_`, `#link(...)`), and files are
> passed as `path("…")`.

Running text in columns 5–12; chapter numbers, captions and running heads
hang in the margin column 1–4. Title page, table of contents, numbered
headings, figures/tables/code with captions, footnotes, numbered
(left-aligned) equations, bibliography, page numbers, optional lists of
figures and tables, appendix.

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

| Parameter | Default | |
|---|---|---|
| `title`, `subtitle` | `none` | |
| `authors` | `()` | string, list of strings or `(name:, affiliation:)` |
| `institution` | `none` | |
| `date` | `auto` | `auto` = today, `datetime(..)`, content or `none` |
| `logo` | `none` | `path(..)` or `image(..)` |
| `abstract` | `none` | shown on the title page |
| `keywords` | `()` | list of strings, on the title page and in the PDF metadata |
| `version` | `none` | e.g. `"1.2"`, on the title page |
| `meta` | `()` | extra `(label, value)` pairs on the title page (client, project number, …) |
| `confidential` | `false` | confidentiality mark on the title page |
| `title-page` | `true` | |
| `toc`, `toc-depth` | `true`, `2` | table of contents |
| `figures-list`, `tables-list` | `false` | list of figures / tables |
| `numbering` | `"1.1"` | heading numbering |
| `bibliography` | `none` | `path("refs.bib")` (BibTeX or Hayagriva YAML) or `bibliography(..)` |
| `citation-style` | `"ieee"` | any Typst style (`"apa"`, `"chicago-author-date"`, `"mla"`, `"harvard-cite-them-right"`, …) or `path("style.csl")` |
| `appendix` | `none` | content after the bibliography, numbered A, A.1, … |
| `hang` | `4` | width of the margin column in grid columns |
| `chapter-pagebreak` | `false` | start every chapter on a new page |
| `short-title` | `auto` | shorter title for the running head |
| `figure-placement` | `none` | `none` (in the text flow), `auto`, `top` or `bottom` (floating) |
| `footnotes` | `"page"` | `"page"` or `"margin"` (footnotes become sidenotes) |
| `two-sided` | `false` | mirrored margins for printing; margin column on the outside |
| `draft` | `false` | line numbers, visible `todo`s, "Draft" in the footer |
| `abbreviations` | `(:)` | `(UI: "User Interface")` for `abbr("UI")` and a list after the contents |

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
