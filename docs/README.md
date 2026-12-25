[typst-swiss](../README.md) › Docs

# Documentation

Everything about typst-swiss: how a document works, how to do things, and
every setting of every template.

## Start here

- **[How a document works](basics.md)**: the three parts of `main.typ`,
  writing text, and the values you see in settings. Five minutes.
- **[How do I …?](how-to.md)**: short answers for everyday tasks, from
  "change the colour" to "make a German CV" and "hand in a PDF/A".
- **[What it can do](features.md)**: every feature, one line each, with a
  link to how it works.
- **[Reports and theses](how-to.md#reports-and-theses)**: everything a long
  document needs, from the preface and revision history to the glossary,
  index, parts and landscape pages.

## Make it yours

- **[Change a setting](configure.md)**: what you can change, where, and the
  three ways to do it (by hand, `swiss ui`, `swiss edit`).
- **[Header and footer](header-footer.md)**: a logo, your company, page
  numbers.
- **[Colour, type and spacing](look.md)**: the accent colour, sizes,
  margins, font, and every design token.
- **[Language and dates](language.md)**: German, French, Italian, Spanish,
  Swiss quotes.
- **[House style](house-style.md)**: one look for all your documents.

## Templates

Which one do you need? Every template shares the same design; pick the one
whose structure fits.

| You want to make | Template | Start with |
|---|---|---|
| a CV, one page or more, with a photo | [`cv`](templates/cv.md) | `swiss new cv ~/Documents/cv` |
| a job application in one PDF: letter, contents, CV, references | [`dossier`](templates/dossier.md) | `swiss apply "Company"` (in your CV folder) |
| a letter for a Swiss window envelope | [`letter`](templates/letter.md) | `swiss new letter ~/Documents/letter` |
| an invoice with VAT and totals, for a window envelope | [`invoice`](templates/invoice.md) | `swiss new invoice ~/Documents/invoice` |
| a report or project paper, with title page, contents and sources | [`report`](templates/report.md) | `swiss new report ~/Documents/report` |
| a Bachelor, Master or Matura thesis | [`thesis`](templates/thesis.md) | `swiss new thesis ~/Documents/thesis` |
| an article or paper, in one or two columns, without a title page | [`article`](templates/article.md) | `swiss new article ~/Documents/article` |
| an exam summary or cheat sheet, small and dense | [`summary`](templates/summary.md) | `swiss new summary ~/Documents/summary` |
| slides for a talk | [`slides`](templates/slides.md) | `swiss new slides ~/Documents/talk` |
| a conference poster, A3 to A0 | [`poster`](templates/poster.md) | `swiss new poster ~/Documents/poster` |
| a fact sheet, project summary or flyer on one page | [`onepager`](templates/onepager.md) | `swiss new onepager ~/Documents/factsheet` |
| a worksheet or exam with points and a solution sheet | [`worksheet`](templates/worksheet.md) | `swiss new worksheet ~/Documents/worksheet` |
| the minutes of a meeting, with decisions and action items | [`minutes`](templates/minutes.md) | `swiss new minutes ~/Documents/minutes` |
| anything else: programme, invitation, price list | [`swiss`](templates/swiss.md) (free layout) | `swiss new blank ~/Documents/programme` |

| CV | Application | Letter | Report | Thesis | Summary |
|---|---|---|---|---|---|
| [![CV: name, profile and experience on the grid](cv-1.png)](templates/cv.md) | [![job application: the contents page](dossier-2.png)](templates/dossier.md) | [![letter for a right window envelope](letter-1.png)](templates/letter.md) | [![report: title page](report-1.png)](templates/report.md) | [![thesis: a chapter opening](thesis-11.png)](templates/thesis.md) | [![exam summary: dense columns on one page](summary-1.png)](templates/summary.md) |

| Slides | Poster | One-pager | Worksheet | Free layout |
|---|---|---|---|---|
| [![slides: a content slide](slides-4.png)](templates/slides.md) | [![A1 poster](poster-1.png)](templates/poster.md) | [![one-pager: key figures beside the text](onepager-1.png)](templates/onepager.md) | [![worksheet with exercises and answer space](worksheet-1.png)](templates/worksheet.md) | [![free layout: a blank page on the grid](blank-1.png)](templates/swiss.md) |

| Article | Minutes | Invoice |
|---|---|---|
| [![article: title block, abstract and two columns](article-1.png)](templates/article.md) | [![minutes: head, agenda, decisions and action items](minutes-1.png)](templates/minutes.md) | [![an invoice: items, VAT per rate and the total](invoice-1.png)](templates/invoice.md) |

## Reference

- [Building blocks](building-blocks.md): `span-row`, rules, callouts, key
  figures … for your own layouts and additions.
- [The design](design.md): the rules every template follows, and why.
- [The `swiss` command](cli.md): every command, `swiss ui` and `swiss edit`.
- [Installation in detail](install.md): updating, versions, fonts, the
  Typst web app.
- [Troubleshooting](troubleshooting.md): error messages and what to do.
- [For contributors](contributing.md): repo structure, adding a template,
  tests, releases.
- [Changelog](../CHANGELOG.md): what changed in each release.
