[typst-swiss](../../README.md) › [Docs](../README.md) › Templates

# `thesis` — Bachelor, Master or Matura thesis

The report layout with everything a submission needs: a title page with
programme, supervisors and examiners; roman-numbered front matter
(abstracts in several languages, acknowledgements, contents, lists,
abbreviations); chapters that open on a new page with a large number;
sidenotes by default; floating figures; bibliography; appendix A, B, …; and
a declaration of originality with signature lines (texts in en/de/fr/it/es).
Like the [`report`](report.md#long-documents), it
also has a preface, a revision history, a status (draft, in review,
final), a glossary, a list of symbols, an index, parts, mini-tocs,
landscape pages and a binding offset, all optional; every list is left
out while it is empty.

| Title page | Chapter | Wide figure |
|---|---|---|
| ![thesis: title page](../thesis-1.png) | ![thesis: a chapter opening](../thesis-11.png) | ![thesis: a figure across the margin column](../thesis-14.png) |

- **Start one:** `swiss new thesis ~/Documents/thesis`, then `swiss watch --open` in that folder.
- **Settings:** all optional, listed under [Settings](#settings). Colour, type sizes and
  language work the same in every template: [Colour, type and spacing](../look.md) and [Language and dates](../language.md).
- **Everyday tasks:** [How do I …?](../how-to.md#reports-and-theses)

## Example

```typst
#show: thesis.with(
  kind: "Bachelor Thesis",
  title: "Typographic Grids in Responsive Interfaces",
  short-title: "Typographic Grids",
  authors: ((name: "Max Muster", id: "21-123-456", email: "max@example.ch"),),
  programme: "BA Visual Communication",
  institution: "Muster University", department: "School of Design",
  supervisors: ("Prof. Dr. Erika Beispiel",),
  place: "Zurich", date: datetime(year: 2026, month: 6, day: 12),
  abstract: [..], abstracts: (de: [..]),
  abbreviations: (UI: "User Interface"),
  bibliography: path("refs.bib"),
  appendix: include "chapters/appendix.typ",
  status: "draft",                  // "review", "final": see Status and review
  // two-sided: true, binding-offset: 8mm, mini-toc: true, index: true,
)

#include "chapters/introduction.typ"
```

## Settings

### Title page

| Setting | Default | What it does |
|---|---|---|
| `title`, `subtitle`, `short-title` | `none`, `none`, `auto` | |
| `kind` | `none` | e.g. `"Master Thesis"` |
| `authors`, `supervisors`, `examiners` | `()` | string or `(name:, id:, email:)`, or a list of them |
| `programme`, `institution`, `department` | `none` | |
| `place`, `date` | `none`, `auto` | "Submitted: Zurich, 12 June 2026" |
| `logo` | `none` | `path(..)` or `image(..)`: on the title page, and as `logo` in a header or footer |
| `meta` | `()` | extra `(label, value)` pairs on the title page |
| `confidential` | `false` | confidentiality mark on the title page |

### Front and back matter

| Setting | Default | What it does |
|---|---|---|
| `revision-history` | `()` | the versions, oldest first: `((version: "1.0", date: datetime(..), author: "Max Muster", change: [..]), ..)`, as a table at the start of the front matter |
| `preface`, `management-summary` | `none` | front matter before the abstract, each under its own heading |
| `abstract`, `abstracts` | `none`, `(:)` | abstract, plus others by language: `(de: [..], fr: [..])` |
| `keywords` | `()` | list of strings, under the abstract and in the PDF metadata; one alone may be a string |
| `acknowledgements` | `none` | |
| `declaration` | `auto` | standard text in the document language, own content or `none` |
| `declaration-position` | `"back"` | `"back"` or `"front"` |
| `ai-tools` | `()` | the AI tools you used, as a table before the declaration (without one: after the bibliography): `((name: "ChatGPT", purpose: "Language editing", sections: ("1", "5")),)`; `sections` is text or a list |

### Status and review

| Setting | Default | What it does |
|---|---|---|
| `status` | `none` | the stage: `"draft"`, `"review"` or `"final"`, on the title page; `draft` and `todos` follow it ([as in the report](report.md#status-draft-and-version)) |
| `draft` | `auto` | line numbers, visible `todo`s and the status in the footer; `auto`: on while the status is `"draft"` or `"review"` |
| `todos` | `auto` | outside the draft todos are hidden; `"error"` stops the build while any is left; `auto`: `"error"` for a final thesis |
| `todos-list` | `false` | in draft mode, a list of the todos with their pages, linked, after the other lists ([review a draft](../how-to.md#review-a-draft-comments-changes-and-a-watermark)) |
| `watermark` | `none` | a word in the tint grey behind the text, once on every page, at its middle, flush left on the grid; `auto`: the status ("Draft", "In review") while in draft, or any text, e.g. `"Confidential"` |
| `version` | `auto` | on the title page: the version of the last `revision-history` entry, or e.g. `"1.2"` |

How they work together: [Status, draft and version](report.md#status-draft-and-version).

### Contents and lists

| Setting | Default | What it does |
|---|---|---|
| `toc`, `toc-depth` | `true`, `3` | |
| `figures-list`, `tables-list` | `false` | left out while the thesis has no figures or tables |
| `code-list` | `false` | list of the code with a caption, `code(caption: ..)`; left out while there is none |
| `equations-list` | `false` | list of the equations with a label, each shown with its number; left out while there is none |
| `abbreviations` | `(:)` | `(UI: "User Interface")` for `abbr("UI")` and a list after the contents |
| `symbols` | `()` | `((symbol: $v$, unit: [m/s], meaning: [Speed]), ..)`, a table after the abbreviations |
| `glossary` | `(:)` | `("Baseline grid": [..])` for `term("Baseline grid")` and a list after the symbols |
| `index` | `false` | `true`: an index of the terms marked with `index("Grid")`, after the appendix, before the declaration |
| `mini-toc` | `false` | `true`: the sections of each numbered chapter, with their pages, under its opening |

The lists share their pages after the contents. How they work:
[Abbreviations, glossary, symbols and index](report.md#abbreviations-glossary-symbols-and-index).
Parts and landscape pages: [as in the report](report.md#parts-and-landscape-pages).

### Sources and appendix

| Setting | Default | What it does |
|---|---|---|
| `bibliography`, `citation-style` | `none`, `"apa"` | |
| `appendix` | `none` | content, numbered A, B, … |

### Chapters and page layout

| Setting | Default | What it does |
|---|---|---|
| `numbering`, `hang` | `"1.1"`, `4` | `hang`: the margin column in whole grid columns, 0 to 8 |
| `chapter-style` | `"opening"` | `"opening"` (large number and title) or `"compact"` (new page, rule heading as in `report`) |
| `two-sided` | `false` | chapters start on odd pages |
| `binding-offset` | `0pt` | extra inner margin for the binding, e.g. `8mm`, on every page; only with `two-sided: true` |
| `footnotes` | `"margin"` | |
| `figure-placement` | `auto` | floating |
| `figure-numbering` | `"continuous"` | `"chapter"`: figures, tables and code numbered by chapter, 2.1, 2.2, and A.1 in the appendix; references and lists follow |
| `header` | `auto` | title and chapter, not on chapter openings; `none`, or [slots](../header-footer.md) |
| `footer` | `auto` | draft note and page number; `none`, or [slots](../header-footer.md) |
| `equation-numbering` | `"all"` | which equations get a number: `"all"`, `"labelled"` (only those with a label, counted 1, 2, 3) or `none` |
| `theorem-counter` | `"shared"` | `"shared"`: theorems, definitions, lemmas and examples counted together (1, 2, 3); `"separate"`: each kind on its own ([study blocks](../building-blocks.md#theorems-definitions-and-proofs)) |
| `tokens`, `accent` | | colour, sizes, margins: [Colour, type and spacing](../look.md) |
