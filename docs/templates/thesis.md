[typst-swiss](../../README.md) › [Docs](../README.md) › Templates

# `thesis` — Bachelor, Master or Matura thesis

> All templates work the same way: `#show: name.with(settings)`, then the
> content. Every setting is optional. Strings from parameters or YAML are
> read as Typst markup (`*bold*`, `_accent_`, `#link(...)`), and files are
> passed as `path("…")`.

The report layout with everything a submission needs: a title page with
programme, supervisors and examiners; roman-numbered front matter
(abstracts in several languages, acknowledgements, contents, lists,
abbreviations); chapters that open on a new page with a large number;
sidenotes by default; floating figures; bibliography; appendix A, B, …; and
a declaration of originality with signature lines (texts in en/de/fr/it).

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
  // two-sided: true, draft: true,
)

#include "chapters/introduction.typ"
```

## Settings

| Parameter | Default | |
|---|---|---|
| `title`, `subtitle`, `short-title` | `none`, `none`, `auto` | |
| `kind` | `none` | e.g. `"Master Thesis"` |
| `authors`, `supervisors`, `examiners` | `()` | string or `(name:, id:, email:)`, or a list of them |
| `programme`, `institution`, `department` | `none` | |
| `place`, `date` | `none`, `auto` | "Submitted: Zurich, 12 June 2026" |
| `logo` | `none` | `path(..)` or `image(..)` |
| `meta` | `()` | extra `(label, value)` pairs on the title page |
| `confidential` | `false` | confidentiality mark on the title page |
| `abstract`, `abstracts` | `none`, `(:)` | abstract, plus others by language: `(de: [..], fr: [..])` |
| `keywords` | `()` | list of strings, under the abstract and in the PDF metadata |
| `acknowledgements` | `none` | |
| `declaration` | `auto` | standard text in the document language, own content or `none` |
| `declaration-position` | `"back"` | `"back"` or `"front"` |
| `toc`, `toc-depth` | `true`, `3` | |
| `figures-list`, `tables-list` | `false` | |
| `abbreviations` | `(:)` | see `report` |
| `bibliography`, `citation-style` | `none`, `"apa"` | |
| `appendix` | `none` | content, numbered A, B, … |
| `numbering`, `hang` | `"1.1"`, `4` | |
| `two-sided` | `false` | chapters start on odd pages |
| `chapter-style` | `"opening"` | `"opening"` (large number and title) or `"compact"` (new page, rule heading as in `report`) |
| `footnotes` | `"margin"` | |
| `figure-placement` | `auto` | floating |
| `draft` | `false` | |
