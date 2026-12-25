[typst-swiss](../README.md) › [Docs](README.md)

# What it can do

Everything typst-swiss does, one line each. Follow a link for how to use
it.

## Documents

- **[CV](templates/cv.md)**: one page or more from a data file, with a
  photo, in one column or [with a narrow side column](how-to.md#put-the-short-sections-in-a-narrow-column).
- **[CV for job portals](templates/cv.md#upload-forms-ats)**: a version
  that application tracking systems read correctly.
- **[Anonymous CV](templates/cv.md#anonymous-applications)**: without
  photo, name and contact details;
  [skill levels](templates/cv.md#skill-levels) as squares; a check that it
  [stays on one page](templates/cv.md#one-page).
- **[Job application](templates/dossier.md)**: cover letter, contents, CV
  and references in one PDF, made with one command.
- **[Letter](templates/letter.md)**: for Swiss window envelopes, with a
  follow-up header from page 2 and several signatures.
- **[Report](templates/report.md)**: title page, contents, notes in the
  margin column, sources and appendix, and everything under
  [Long documents](#long-documents).
- **[Thesis](templates/thesis.md)**: chapter openings, abstracts in several
  languages, the declaration of originality, a PDF/A to hand in.
- **[Article](templates/article.md)**: a title block with authors and
  abstract instead of a title page, one or two columns, a bibliography.
- **[Exam summary](templates/summary.md)**: small, dense columns on one or
  two pages.
- **[Slides](templates/slides.md)**: title, section and statement slides,
  16:9 or 4:3.
- **[Poster](templates/poster.md)**: A3 to A0, in 1 to 6 columns.
- **[One-pager](templates/onepager.md)**: a fact sheet with key figures
  beside the text.
- **[Worksheet](templates/worksheet.md)**: exercises with points, answer
  lines or squares, and a solution sheet;
  [two variants](templates/worksheet.md#two-variants) of one exam, A and B.
- **[Invoice](templates/invoice.md)**: the items, VAT per rate, a
  discount and the total, exact to the cent, for a window envelope; with a
  [Swiss QR-bill](templates/invoice.md#swiss-qr-bill) as the payment part.
- **[Minutes](templates/minutes.md)**: attendees, the agenda, decisions
  and action items, and a table of every action item at the end.
- **[Free layout](templates/swiss.md)**: anything else on the same grid:
  a programme, an invitation, a price list.

## Make it yours

- **[Accent colour](how-to.md#change-the-accent-colour)**: one colour for
  rules, labels and highlights.
- **[House style](house-style.md)**: your colour, logo and language once,
  for every new document.
- **[Header and footer](header-footer.md)**: a logo, your company, the
  address or "Page 3 of 12" in three slots on the grid.
- **[Colour, type and spacing](look.md)**: type sizes, margins, font, line
  weights and more, the same way in every template.
- **[Language and dates](language.md)**: English, German, French, Italian
  or Spanish labels and dates, and Swiss quotes «…».
- **[A second colour](look.md#colours-by-name)**: more colours by name in
  a palette, when you break the design on purpose.
- **[Design rules](look.md#when-the-design-says-no)**: a setting that
  would break the design stops the build and says what to change.

## Write

- **[Pictures and tables](how-to.md#add-a-picture-with-a-caption)** with
  captions, numbered and listed.
- **[Footnotes and margin notes](how-to.md#add-a-footnote-or-a-note-in-the-margin)**.
- **[Sources](how-to.md#cite-sources-and-add-a-bibliography)**: citations
  and a bibliography from a `.bib` file, in any citation style.
- **[Long documents in several files](how-to.md#split-a-long-document-into-several-files)**.
- **[Building blocks](building-blocks.md)**: key figures, callouts, things
  side by side, for your own layouts.
- **[Content blocks](building-blocks.md#content-blocks)**: code with line
  numbers, terminal sessions, file trees, diffs, API endpoints, timelines,
  steps, checklists, quotations, subfigures, QR codes and numbers with the
  separators of the language.
- **[Theorems and proofs](how-to.md#write-theorems-definitions-and-proofs)**:
  theorem, definition, lemma and example, numbered and referenced; a proof
  ends with a square.
- **[Placeholders](how-to.md#leave-room-for-a-picture-that-is-missing)**
  for pictures that are still missing, with their size.
- **[Word count](how-to.md#count-the-words)**: `swiss count` gives words,
  characters and reading time, and says what it counted.

## Long documents

In the [`report`](templates/report.md) and the
[`thesis`](templates/thesis.md), one-sided or two-sided. Every list is left
out while it is empty.

- **[Preface and management summary](how-to.md#add-a-preface-or-a-management-summary)**:
  each under its own heading, before the contents.
- **[Revision history](how-to.md#keep-a-revision-history)**: version, date,
  author and change in a table; the last version on the title page.
- **[Status](how-to.md#mark-it-as-a-draft-in-review-or-final)**: draft, in
  review or final on the title page. A draft gets line numbers and visible
  to-dos; a final document stops the build while a to-do is left.
- **[Review](how-to.md#review-a-draft-comments-changes-and-a-watermark)**:
  comments in the margin, added and removed text, a watermark and the list
  of to-dos, all gone in the final document.
- **[Abbreviations](how-to.md#explain-abbreviations)**: written out the
  first time, listed at the front, each linked to its entry.
- **[Glossary](how-to.md#define-terms-in-a-glossary)**: terms with
  definitions, linked from the text with `term()`.
- **[List of symbols](how-to.md#list-the-symbols)**: symbol, unit and
  meaning in a table.
- **[Lists of figures and tables](templates/report.md#contents-and-lists)**:
  also of code and equations; every entry with its page.
- **[Index](how-to.md#make-an-index)**: the marked terms with their page
  numbers, by letter, in columns on the grid.
- **[Parts](how-to.md#group-chapters-into-parts-part-i-part-ii)**: Part I,
  Part II group the chapters, each on an opening page.
- **[Mini-toc](how-to.md#show-the-sections-at-the-start-of-each-chapter)**:
  the sections of a chapter, with pages, under its heading.
- **[Landscape pages](how-to.md#turn-a-page-to-landscape-for-a-wide-table)**:
  one page turned for a wide table, with the margin column and running
  heads.
- **[Appendix](how-to.md#add-an-appendix)**: chapters numbered A, B, …
- **[Two-sided printing](how-to.md#print-on-both-sides)**: mirrored
  margins, chapters on the right, and a
  [binding offset](how-to.md#leave-room-for-the-binding) for the binding.
- **[AI tools and declaration](how-to.md#declare-the-ai-tools-i-used)**:
  the tools you used in a table, and the
  [declaration of originality](how-to.md#add-the-declaration-of-originality).

## Tools

- **[Live preview](how-to.md#see-the-pdf-while-i-write)**: `swiss watch`
  builds the PDF each time you save.
- **[Editor in the browser](cli.md#swiss-ui--editor-in-the-browser)**:
  `swiss ui` shows every setting as a form, next to the page.
- **[Editor in the terminal](cli.md#swiss-edit--editor-with-completion)**:
  `swiss edit` completes setting names and values.
- **[Autocomplete in VS Code](cli.md#autocomplete-in-other-editors)** and
  other editors.
- **[An application in one command](how-to.md#make-an-application-for-a-company)**:
  `swiss apply "Company"` in your CV folder.
- **[Upgrade with a check](cli.md#swiss-upgrade--move-a-document-to-a-newer-version)**:
  `swiss upgrade` moves a document to a new release and shows the pages
  that change.
- **[Check your set-up](troubleshooting.md)**: `swiss doctor` says what is
  missing and how to fix it.
- **[Show the grid](look.md#see-the-grid)** on the page while you work.

## Hand it in

- **[PDF/A](how-to.md#make-a-pdfa-to-hand-in-a-thesis)** for archives and
  universities.
- **[Some pages, or pictures of them](how-to.md#export-only-some-pages-or-pictures-of-the-pages)**.
- **[A size check before you upload](how-to.md#check-the-file-before-i-upload-it)**
  a job application.
- **[Documents that keep their look](how-to.md#keep-the-look-of-a-document-when-typst-swiss-changes)**
  when typst-swiss changes.
