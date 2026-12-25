[typst-swiss](../../README.md) › [Docs](../README.md) › Templates

# `article` — article, paper

A paper for a journal, a conference or a course. There is no title page:
a title block opens the first page, with the authors, the date, the
abstract and the keywords. The text follows in one column, with the
margin column for the heading numbers, captions and sidenotes as in the
report, or in two columns of six grid columns each. The bibliography
closes it.

| Article |
|---|
| ![article: title block, abstract and two columns](../article-1.png) |

- **Start one:** `swiss new article ~/Documents/article`, then `swiss watch --open` in that folder.
- **Settings:** all optional, listed under [Settings](#settings). Colour, type sizes and
  language work the same in every template: [Colour, type and spacing](../look.md) and [Language and dates](../language.md).
- **Everyday tasks:** [How do I …?](../how-to.md#write-an-article-in-two-columns)

## Example

```typst
#show: article.with(
  title: "Line Length on the Grid",
  authors: (
    (name: "Erika Beispiel", affiliation: "Muster University", email: "erika@example.org"),
    (name: "Max Muster", affiliation: "Institute of Visual Communication"),
  ),
  abstract: [We measured the reading speed of 48 readers …],
  keywords: ("grid systems", "line length"),
  columns: 2,
  bibliography: path("refs.bib"),
)

= Introduction

The grid is the central ordering principle of the Swiss Style @mueller-brockmann1981.
```

## Settings

| Setting | Default | What it does |
|---|---|---|
| `title`, `subtitle` | `none` | the title in display size, the subtitle in grey below it |
| `short-title` | `auto` | the title in the running head from page 2; `auto` is the title |
| `authors` | `()` | names, or `(name:, affiliation:, email:)` each; four to a row, three grid columns each |
| `date` | `auto` | after the authors; `auto` is today, `none` leaves it out |
| `abstract` | `none` | beside its label under the authors |
| `keywords` | `()` | under the abstract and in the PDF metadata; one alone may be a string |
| `columns` | `1` | `1`: one column beside the margin column; `2`: two columns of six grid columns |
| `numbering` | `"1.1"` | heading numbering |
| `bibliography` | `none` | `path("refs.bib")` or `bibliography(..)`; at the end, under "References" |
| `citation-style` | `"ieee"` | any Typst or CSL style, e.g. `"apa"`, `"chicago-author-date"` |
| `figure-placement` | `none` | `none` (in the flow), `auto`, `top` or `bottom` |
| `footnotes` | `"page"` | `"margin"` sets them as sidenotes in the margin column (one column only) |
| `header` | `auto` | title and section, from page 2; `none`, or [slots](../header-footer.md) |
| `footer` | `auto` | page number; `none`, or [slots](../header-footer.md) |
| `logo` | `none` | for `logo` in a header or footer |
| `equation-numbering` | `"all"` | which equations get a number: `"all"`, `"labelled"` or `none` |
| `theorem-counter` | `"shared"` | theorems, definitions, lemmas and examples counted together, or `"separate"` |
| `tokens`, `accent` | | colour, sizes, margins: [Colour, type and spacing](../look.md) |

## One column or two

In one column the text stands in columns 4 to 12; heading numbers,
figure captions and, with `footnotes: "margin"`, the footnotes stand in
columns 1 to 3, as in the [report](report.md). In two columns there is no
margin column: numbers stand before the headings, captions under the
figures and above the tables. A figure across both columns:

```typst
#figure(placement: top, scope: "parent", image("wide.png"), caption: [..])
```

The title block always spans all 12 columns, and the text starts under it
on the baseline grid.
