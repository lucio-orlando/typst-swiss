# Changelog

Every release is a git tag (`v0.1.0`) and, after `swiss install`, a frozen
package `@local/swiss:0.1.0`: a document keeps the look of the release in
its import line. To move a document to a newer release, change that line
and look at the PDF again. The changes that alter how existing documents
look are marked **Look**.

## Unreleased

- A documentation site in the style of the templates, built from `docs/` with `site/build.py` and published on GitHub Pages, with a search that finds every setting.

## 0.1.0 — 2026-12-22

The first release.

**Templates**, all in one Swiss Style design (12-column grid, Inter, four
sizes, black and grey plus one accent), in English, German, French and
Italian:

- `cv`: from a `data.yaml`; photo; one column or with a sidebar; dates in a
  column or inline (`dates: "inline"`, for upload forms that read the text);
  every line on the baseline grid.
- `dossier`: a job application in one PDF: cover letter, contents, CV and
  your references and diplomas, with bookmarks; warns about large files and
  scans without text.
- `letter`: Swiss C5/C6 window envelopes, left or right; fold marks;
  reference line; several signers.
- `report` and `thesis`: title page, contents, numbered chapters, figures,
  tables, footnotes, sidenotes, bibliography, appendix; abstracts, a
  declaration and two-sided printing for the thesis.
- `summary`, `slides`, `poster`, `onepager`, `worksheet` (with points table
  and solution sheet), and `swiss` for layouts of your own.
- Building blocks (`span-row`, `label-row`, `callout`, `stat`, …) and design
  tokens to change sizes, colours and spacing for one or all documents.

**Tools**

- `swiss`: `new`, `apply`, `build`, `watch`, `png`, `open`, `install`,
  `update`, `fonts`, `doctor`, tab completion.
- `swiss ui`: an editor in the browser with forms and a live preview.
- `swiss edit`: a terminal editor with completion.
- Releases: `swiss install` installs every release tag as a frozen package,
  and new documents start on the newest release (`--dev` for the
  development version).
