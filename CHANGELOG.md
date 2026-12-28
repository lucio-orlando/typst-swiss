# Changelog

Every release is a git tag (`v0.9.0`) and, after `swiss install`, a frozen
package `@local/swiss:0.9.0`: a document keeps the look of the release in
its import line. To move a document to a newer release, run
`swiss upgrade` in its folder: it changes that line and shows which pages
look different. The changes that alter how existing documents
look are marked **Look**.

## Unreleased

## 0.10.1 — 2026-12-28

A CV header with several long links builds again, and links take the room
they are shown in.

- CV and dossier: a contact value six columns wide that no longer fits
  beside the cells before it starts the next row; it stopped the build
  ("cell's colspan would cause it to exceed the available column(s)"), as
  with LinkedIn and GitHub one after the other.
- **Look** (cv, dossier): a contact link counts as wide as it is shown,
  without `https://`, so `github.com/name` takes three columns instead of
  six.
- **Look**: a link with "@" in it (`https://mastodon.social/@name`) is a link, shown
  without `https://`; it was taken for an e-mail address.

## 0.10.0 — 2026-12-25

Spanish joins English, German, French and Italian, and swiss ui keeps up
with long documents: the preview and the PDF build at the same time, and
after an edit only the changed pages load again.

- Spanish: `tokens: (lang: "es")` sets every label in Spanish (Índice,
  Página, Anexos, the declaration of originality …), dates as "14 de marzo
  de 2026" and numbers as 1.000,50; `swiss style` and `swiss apply` take
  `--lang es`, and `swiss apply` reads it from `data-es.yaml`; swiss ui and
  swiss edit offer it. The QR-bill keeps the English texts: the Swiss
  standard has none in Spanish.
- `swiss apply`: a company name with ñ or í gets a folder name without
  them (`Peñarol` → `application-penarol`).
- swiss ui starts without looking up the computer's network name, a
  lookup that can stall the start for many seconds on a Mac without
  reverse DNS (as on the CI machines).
- swiss ui: the preview pages and the PDF build at the same time; a save of
  a 300-page thesis takes 3 seconds instead of 4.5.
- swiss ui: after an edit the preview loads only the pages that changed (one
  page instead of 300 for a word in a long thesis); the others keep their
  picture.
- swiss ui: the note "swiss upgrade moves it to the newest release" shows
  only when a newer release is installed, and names it; a document on the
  newest release got it too, because it was compared with the development
  version.

## 0.9.0 — 2026-12-25

The editors catch up with the library: swiss ui and swiss edit offer what
each template and block takes, and a document on an older release gets the
settings of that release. Every block of the insert menu builds as it is
inserted, the CV data form sets skill levels, and the documentation has a
version switch that reads as one.

- Documentation site: the version picker is framed like a control, with an
  arrow, and stacks under the name on narrow screens; the start page and
  the README put the documentation first, with a short "How it works" and
  pictures of the CV, long documents and business letters.
- Documentation site: a link to a section further up lands at the start of
  the section; it ended at its bottom, where the sticky heading stood.
- swiss ui and swiss edit: a document on an older release gets the
  settings and blocks of that release, read from its installed copy; a
  note in swiss ui says so and points to `swiss upgrade`. Before, a 0.3.0
  CV was offered the settings of this version, and an old template took
  some of them without a word (`anonymous: true` did nothing).
- swiss ui: Design has the `region` (Switzerland: 1’000.50 and «quotes»);
  the grey picker turns any colour into its grey; settings added since
  0.3.0 have plain names and sit in their group (equation and figure
  numbers, lists of code and equations, glossary, symbols, index and the
  contents per chapter under Structure).
- swiss edit: `#show: ` completes the templates before the first letter;
  tokens offer their values (`figures`, `emphasis`, `links`, `marker`,
  `strict`); words of a doc line (`amount`, `slots`, `name`) are no longer
  offered as values. Every setting of a function and every token has a
  description, and the CV contact keys include City and Languages.
- swiss ui: the CV data form sets a skill `level` with five buttons, 1 to
  5, shown as squares with `skills-style: "squares"`.
- swiss ui: every block of the insert menu inserts a call that builds as it
  is, from the `Example:` line of its doc comment, and shows that call
  under its name and summary; blocks of one template (sidenote, exercise,
  statement …) are offered only there. Helpers for code (tokens, measures,
  values of a header or footer) are no longer in the menu.
- swiss ui: settings offer only values the template takes: the invoice
  `number` is a text field, `discount` and `qr-bill` are written as code
  (`5%`, `(iban: ..)`), the dossier `window` and the worksheet `variant`
  are choices.
- **Look** (worksheet): when date, duration and variant do not fit on one
  line of the head, the variant stands on a line of its own, whole; it
  was hyphenated ("Vari-ant B"). Heads that fit look the same.

## 0.8.0 — 2026-12-25

Meetings and business: minutes with agenda, decisions and action items;
an invoice with VAT per rate, discounts and rounding to 5 Rappen, and a
Swiss QR-bill after the SIX guidelines; an article template for papers.
The CV can be anonymous, show skill levels as squares and check that it
stays on one page; a worksheet can be an exam in two variants.

- New template `minutes`, for the minutes of a meeting: title, date and
  time, place, the people present and absent, and more rows with `meta`.
  Every `=` heading is an agenda item, numbered in the margin column; the
  agenda in the head lists them, linked (or `agenda: (..)` gives it).
  `decision[..]` and `action(person: .., due: ..)[..]` carry their label in
  the margin column, and a table at the end collects every action item
  with its agenda item, the person and the due date (`actions-list`).
  Labels in English, German, French and Italian; `swiss new minutes`
  starts one. `short-title` for the running head, as in the article.
- New template `article`, for a paper: no title page, a title block over
  all 12 columns with the authors (name, affiliation, e-mail), the date,
  the abstract and the keywords; the text in one column beside the margin
  column of the report, or in two columns of six grid columns
  (`columns: 2`); a bibliography at the end, in any citation style.
  `swiss new article` starts one, with a `refs.bib`.
- New template `invoice`, for an invoice in a Swiss window envelope:
  sender, recipient and the reference line as in the letter (invoice
  number, your references, the date to pay by), then the items over all
  12 columns with right-aligned, tabular figures, the discount (a share
  or an amount), the VAT per rate and the total. Net or gross prices
  (`prices`), no VAT (`vat-rate: none`), CHF or EUR. Every sum is
  computed with decimals and rounded half away from zero: each line and
  each VAT amount to the cent, the total to 5 Rappen in CHF (`rounding`).
  `invoice-items` and `invoice-totals` do the arithmetic and are tested
  in `tests/options/invoice-sums.typ`. Labels in English, German, French
  and Italian; `swiss new invoice` starts one.
- `invoice`: `qr-bill: (iban: ..)` adds a Swiss QR-bill, the payment
  part with receipt at the bottom edge of the last page, after the SIX
  Implementation Guidelines 2.4 and Style Guide 1.1: 148 × 105 mm and
  62 × 105 mm, the code 46 × 46 mm with error correction M and the Swiss
  cross, Liberation Sans (or Arial, Helvetica, Frutiger) from 6 to 11 pt,
  lines to cut along. Creditor and debtor come from sender and recipient;
  the amount is the total, or a field to fill in. IBAN (modulo 97), QR
  reference (modulo 10 recursive) and Creditor Reference (ISO 11649) are
  checked, so are the pairing of QR-IBAN and reference, the lengths, the
  characters and the amount. The payment part is the one exception to the
  design rules, as the standard requires ([the design](docs/design.md)).
  Liberation Sans now ships in `fonts/`, with its licence. Test a bill
  with your banking app before you send it.
- `cv`: `anonymous: true` leaves out the photo, the name and the contact
  details (in the footer and the PDF metadata too); the role takes the
  name's place. Entries can carry a `level` from 1 to 5, which
  `skills-style: "squares"` shows as five small squares in two grid
  columns, black for the level, grey for the rest; `"text"` (the default)
  leaves it out. `one-page: true` stops the build when the CV takes more
  than one page.
- `worksheet`: `variant: "A"` or `"B"` (or `--input variant=B`) makes
  two versions of one exam: B has the exercises and the options of each
  `choice` in another order, the same on every build, renumbered, with
  the points table and the ticked answers of the solution sheet to match.
  `per-variant(a: .., b: ..)` gives content that differs, in an exercise
  and in its solution. The variant stands in the head and the footer.
  `choice(shuffle: false)` keeps an order. Labels in English, German,
  French and Italian. B reorders the exercises only within their part,
  between two headings; headings and text stay where they are.
- **Look** (report, thesis): the `watermark` stands once on each page, on
  the baseline nearest the middle of the page; it was repeated every 12
  units down the page and covered the title page and the text in a
  pattern.
- **Look** (report, thesis): the title page of a draft or a document in
  review has no line numbers; only the text is reviewed line by line.
- **Look**: a `callout` on a dark fill (`"accent"`, `"ink"`, `"gray"` or a
  dark palette colour) sets its label, title and text in white; they were
  black and could not be read.
- **Look** (worksheet): a heading has four units above it, more than
  between two exercises, so a part stands apart from the exercise before
  it; it sat one unit under that exercise.
- **Look** (report, thesis): with `hang: 0` (no margin column) figures
  and tables lost their caption; it now stands under the figure and above
  the table, on one line with its number.
- swiss ui: the `agenda` setting is called "Agenda" (it was "Agenda
  slide"), as it is a setting of the minutes too.
- Documentation site: a version switch beside the name. The site opens on
  the newest release; every older release keeps its docs in a folder of
  its own (`0.7.0/`), and changes on `main` wait in `dev/` until they are
  released. The switch leads to the same page in the other version.
  `python3 site/build.py --all` builds it as GitHub Pages shows it.

## 0.7.0 — 2026-12-24

Review and study: comments, changes, a watermark and the list of todos for
the drafts of a report or thesis; theorems, definitions and proofs for
notes in maths; `swiss count` for the length of a text. Colours by name
with a palette, and a gap beside the sidebar. A review of the whole code
made `swiss ui` and `swiss edit` safe against lost text, checks every
setting with a clear message, and puts small text, rules and fields back
on the grid.

- Study blocks for every template with content rules: `theorem`,
  `definition`, `lemma` and `example`, numbered, with a bold label and
  the text upright; `proof` ends with a small square in ink. A label after
  a block makes it referable (`@rank` gives "Theorem 2", translated). New
  setting `theorem-counter` (summary, report, thesis, swiss): `"shared"`
  (default) counts all four together, `"separate"` each on its own. With a
  margin column the number hangs in it, as the heading numbers do. The
  summary example uses them.
- `swiss count`: words, characters with and without spaces, and reading
  time, and it says what it counted: the main text of a report or thesis,
  the data of a CV, else the text after the `#show:` line; never code,
  equations, todos, comments or removed text.
- Review aids for the report and the thesis, shown in draft mode only:
  `comment(author: ..)[..]` in the margin column; `added[..]` underlined
  in the accent colour and `removed[..]` grey and struck through, of which
  only the added text is left outside the draft; `todos-list: true`, the
  todos with their pages, linked, after the other lists.
- New setting `watermark` (report, thesis): a word in the tint grey behind
  the text of every page, bold and upright, flush left on column 1 and on
  the baseline grid. `auto` shows the status while the document is in
  draft; any text, e.g. `"Confidential"`, shows always.
- `placeholder(width:, height:)[..]`: a stand-in for a missing picture, a
  tint field with a hair rule, its size and what goes there; the height is
  rounded up to whole units.
- `callout(fill:)`, `stat(fill:)`, `hrule(color:)` and `type-size(fill:)`
  take a colour name of the tokens: `"accent"`, `"ink"`, `"gray"`, `"rule"`
  or `"tint"`; the token colours as values (`t.accent`) still work, and
  `callout(fill: none)` draws no tint. Any other colour stops the build,
  unless the tokens have `strict: false`.
- New token `palette`: more colours by name, e.g.
  `palette: (navy: rgb("#1d3a6e"))`, for the settings above. More than one
  accent breaks the design, so it needs `strict: false`.
- New setting `sidebar-gap` (cv, onepager): the empty grid columns between
  the sidebar and the text, 0, 1 or 2. `sidebar-columns` now means the same
  in both templates: the sidebar's columns including that gap. The defaults
  (1 in the cv, 0 in the one-pager) keep every page as it was.
- When todos stop a final document, the message says to set
  `status: "review"` to see them, instead of `draft: true`, which a final
  status does not allow.
- `swiss ui` is safer with your files:
  - a setting with an open bracket or quote is refused with a message,
    instead of cutting off the head of the file;
  - a change that could not be saved stays marked unsaved and is sent
    again with the next edit;
  - switching files during a save no longer reports a false conflict;
  - it only reads and writes the files it lists;
  - CV text with leading spaces, a blank last line or line breaks pasted
    from a PDF stays valid YAML;
  - a picture added to a chapter file in a subfolder gets the right path;
  - a PDF that cannot be written shows as an error;
  - an upload never overwrites another one;
  - an odd request gets an error answer instead of a dropped connection.
- `swiss` is harder to misuse:
  - `swiss upgrade` leaves documents in subfolders with a `main.typ` of
    their own alone, refuses a mistyped path instead of upgrading the
    document in the current folder, and puts the files back after any
    error, not only after Ctrl-C;
  - `swiss build`, `png` and `watch` refuse any output file that is a link,
    not only `main.pdf`;
  - `swiss open` rebuilds when a chapter, the data or a picture is newer
    than the PDF;
  - a mistyped folder says so, instead of "main.typ not found";
  - `swiss new` refuses a path into the repo through a missing folder;
  - `swiss style` refuses values with a line break, stops when it cannot
    add a key to a hand-edited file, needs typst and takes an editor with
    spaces in its path;
  - `swiss doctor` shows accents with a `b` in them whole;
  - `swiss ui --port` takes 1 to 65535; a bad `SWISS_MAX_MB` gives a note;
  - the todo note after a build names `status: "review"`;
  - bash completion keeps file names with spaces whole;
  - `swiss update` works in git worktrees.
- `swiss edit` no longer loses your text:
  - a save that fails (read-only folder, full disk) shows a message
    instead of ending the editor;
  - if the editor stops on an error or the terminal window closes, the
    unsaved text goes to `<file>.rescue`;
  - a file changed by another program since it was opened (`swiss ui`, for
    example) is overwritten only with a second Ctrl+S;
  - saving through a link writes the file it points to and keeps the link;
  - a file with mixed line endings keeps the ending most lines have;
  - a file that is not UTF-8, or an unknown locale, gives a message
    instead of a traceback;
  - a build that fails in an unusual way ends as an error, so the next
    save builds again;
  - the completion list closes on Ctrl+A and other editing keys instead
    of mangling the line; Backspace removes one tab; a paste is one undo
    step; settings already given after a quoted `\"` or a comment are no
    longer offered again.
- The documentation site build stops at a code block that is never
  closed and at a link out of the repo, never clears a folder it did not
  build, keeps `_` in link addresses, and refuses unknown arguments. The
  Universe package takes only `.typ` files from `src/`, and its reported
  size now includes the top-level files.
- Wrong values stop the build with a message that names the setting and
  says what to write, instead of an error deep inside the library:
  - tokens of the wrong kind (`accent: "red"`, `unit: 4`, a size without
    a unit), and `tokens` that is not a dictionary;
  - `hang` that is not a whole number of grid columns from 0 to 8;
  - `columns` that does not divide the 12 grid columns, in `swiss`,
    `summary` and `onepager` too (the poster already checked it);
  - true/false settings given as text (`two-sided: "yes"`), and
    `solutions` in the worksheet;
  - an unknown `strength` of `hrule`, `label-style` of `label-row` or key
    of the letter's `window-geometry`; a contact entry without a value.
- A list setting with one entry may be a plain string: `keywords: "grid"`,
  and in the letter `enclosures: "CV"`, `cc: "Max Muster"`; the worksheet's
  `fields: "Name"` too. A contact may also be a list of `(label, value)`
  pairs.
- `letter(closing: auto)` writes the usual closing of the document
  language, as the dossier already did.
- `swiss ui` and `swiss edit` show the right descriptions for the letter's
  `signer`, `signature`, `place` and `date`, and offer only real values
  for `paper` in `swiss` and `place` in the dossier.
- A bibliography given as a string (`bibliography: "refs.bib"`) stops with
  a message that asks for `path("refs.bib")`, as a logo or photo does,
  instead of "file not found" inside the library.
- A new document with a house style and its own tokens writes
  `merge(house, (..))` instead of `house + (..)`, which dropped the house
  sizes as soon as the document set one size; the docs say so too.

- **Look** (summary): with `column-rule: true`, the rules between the columns
  start below the title strip; they ran through it on the first page.
- **Look** (slides): the progress bar is a heavy rule, the weight of the other
  heavy rules, instead of a 1.5 mm bar.
- **Look** (summary, slides): code blocks take the template's own pitch of
  small text, as everywhere else in it; in the other templates they stay
  as they are.
- **Look** (onepager, poster, worksheet): small text on several lines sits
  on the small pitch (0.875 units), as captions and footnotes do: the
  one-pager sidebar, the label under a `stat`, a figure's `source`, the
  source of a `quote-block` and the worksheet's instructions.
- **Look** (thesis): the two signature lines of the declaration start and end
  on page columns.
- **Look** (worksheet): the boxes of a `choice` are as high as the capitals,
  as in a `checklist`, so they no longer rise above the letters.

## 0.6.0 — 2026-12-24

The long-form features a report or thesis needs: preface and management
summary, a revision history with the version on the title page, a status
(draft, review, final) that decides the review aids and whether todos may
remain, a glossary on the mechanism of the abbreviations, a list of
symbols, an index in grid columns, mini-tocs, parts, landscape pages for
wide tables and a binding offset. Every new list is left out while empty.
Fixes put chapter openings, unnumbered headings and grid rows back on the
grid in every layout; the entries marked **Look** change existing
documents.

- `binding-offset` in the report and the thesis: extra inner margin for
  the binding (e.g. `8mm`), on every page of a two-sided document; the
  12 columns share the narrower text area.
- `landscape-page[..]` turns a page for a wide table or figure. It keeps
  the margins, the margin column, sidenotes, running heads and the side
  of the spread; grid rows, tables and the grid overlay use the long edge.
- **Look** (swiss): with `landscape: true`, label and grid rows in a text
  column start on the page columns; they were worked out from the short
  edge of the paper.
- **Look** (report, thesis): with `hang: 0` a sidenote is a plain
  footnote, with one number; it showed two and counted twice.
- `part[Title]` in the report and the thesis groups the chapters after
  it: "Part I" and the title on a page of its own, in the style of the
  chapter opening, listed in the contents; chapter numbers run on.
- `mini-toc: true` in the report and the thesis: the sections of each
  numbered chapter, with their pages, under its heading.
- **Look** (report): `chapter-pagebreak: true` starts every chapter on a
  new page; the long-form heading layout had swallowed it, so it did
  nothing.
- **Look** (thesis): chapter openings and section rules keep their
  spacing next to a margin column (it was lost in one- and two-sided
  layouts), and the space after a chapter title is rounded up to whole
  units, so the text after it sits on the baseline grid in every layout
  and after titles of any length.
- `index: true` in the report and the thesis, with `index("Term")` in the
  text: an index of the marked terms with their page numbers, grouped by
  letter and set in columns of whole page columns.
- `symbols` in the report and the thesis: a list of symbols with unit and
  meaning, as a table on the grid after the abbreviations.
- `glossary` in the report and the thesis, with `term("Grid")` in the
  text: the same mechanism as `abbreviations` and `abbr()`. Both lists are
  sorted without regard to case and accents, and every `abbr` and `term`
  links to its entry, in the colour of the text around it.
- **Look** (report, thesis): the list of abbreviations is set on label
  rows on the page grid (the abbreviation in two columns, the long form in
  the rest) instead of a fixed 6em column, like the glossary.
- `status: "draft" | "review" | "final"` in the report and the thesis, on
  the title page (draft and review in the accent colour). `draft` and
  `todos` follow it unless set: their new default `auto` turns the review
  aids on for a draft or a document in review, and stops the build when
  a final document has todos left. `draft: true` with a final status
  stops the build.
- **Look** (report, thesis): the note in the footer of a draft is in the
  document language ("Entwurf · 24. Dezember 2026"), or names the status
  ("In review · …"); it was always "Draft".
- **Look** (report, thesis): in two-sided documents and with `hang: 0`, an
  unnumbered heading (Contents, Abstract, References, …) starts on the
  text edge; it stood one gutter to the right of it.
- `revision-history` in the report and the thesis: the versions with
  date, author and change, as a table on the grid after the title page.
  `version: auto`, the new default, shows the last version from it on the
  title page; without a history there is no version, as before.
- `preface` and `management-summary` in the report and the thesis: front
  matter under their own headings ("Vorwort", "Management Summary"),
  before the contents.
- **Look** (report, thesis): grid rows in the text column sit on the page
  grid. `span-row`, `label-row`, `meta-list`, `columns-from`, `split`,
  `timeline` and `steps` divided the narrower text column into twelve
  tracks of its own, so their cells started beside the page columns; now
  every cell edge moves to the nearest page column (3 + 9 becomes 2 + 6
  of the 8 columns), on both sides of a two-sided spread. Rows over the
  full width and rows inside a callout stay as they were.
- The grid overlay (`--input swiss-grid=true`) is mirrored on the
  left-hand pages of a two-sided thesis, like the margins.
- The thesis scaffold has no example todo any more, so a new thesis
  builds without a note about hidden todos.
## 0.5.0 — 2026-12-24

Blocks for technical and editorial documents, all built from the existing
parts: code with line numbers and marked lines, callout types, equation
and figure numbering, subfigures and sources, numbers in the Swiss
format, and quotes, timelines, steps, checklists, terminals, file trees,
diffs, API endpoints and QR codes. Every change is a new option: existing
documents look the same.

- Content blocks, built from the existing parts: `quote-block` (indented
  by grid columns, large or bold, never italic), `timeline` and `steps`
  (label rows, accent numbers), `checklist` (square boxes), `terminal`,
  `file-tree`, `diff` (added bold, removed grey) and `api-endpoint` (mono
  on the tint), `qr-code` (in ink, via the tiaoma package). All of them in
  one document: `examples/blocks`.
- `source[..]`: a source line under a figure or a table, small and grey
  ("Source:", "Quelle:", "Source :", "Fonte:").
- `subfigures(..)` and `subfigure(..)`: pictures side by side on the
  grid columns under one numbered figure, each with its (a), (b) caption
  and a label of its own ("Figure 2a").
- `figure-numbering: "continuous" | "chapter"` in the report and the
  thesis: figures, tables and code numbered by chapter (2.1, A.1 in the
  appendix), in references and lists too.
- `format-number(..)`: numbers with the separators of the region and
  language (1’000.50 with `region: "ch"`), a real minus sign and a narrow
  space before the unit.
- `equation-numbering: "all" | "labelled" | none` in every template with
  content rules (all but the CV, the letter and the dossier). Each keeps
  its numbering as the default: `"all"`, in the slides `none`. With
  `"labelled"` only the equations with a label get a number.
- `equations-list` in the report and the thesis: a list of the labelled
  equations, each shown with its number, left out while there is none.
- `callout(type: ..)`: `"note"`, `"tip"`, `"warning"`, `"important"` or
  `"example"` adds a bold label in the accent colour and the document
  language ("Warnung · Zuerst sichern"); note, tip and example take the
  regular bar, important and warning the heavy one. Without `type` a
  callout looks as before.
- `code-list` in the report and the thesis: a list of the code with a
  caption ("Listings", "Listati"), next to the lists of figures and
  tables, and left out like them while there is none.
- `code(..)`: a code block with grey line numbers (`line-numbers: true`),
  marked lines (`highlight: (2, 3)`) with a heavy accent bar at the edge
  of the tint, a file name on top (`filename:`) and a numbered "Listing"
  caption (`caption:`).
## 0.4.0 — 2026-12-24

A place to declare AI tools, no forgotten todos, code in the document's own
colours, no empty lists, the old setting names retired, and the package
ready for Typst Universe.

- **Look** (report, thesis): `figures-list` and `tables-list` leave a list
  out while the document has no figures or tables, instead of printing its
  title over nothing. In the thesis the next list opens the page.
- **Look**: code is highlighted with the document's own colours instead of
  Typst's: comments grey, keywords and headings bold, strings, numbers and
  constants in the accent colour, everything else black; never italic. It
  follows `accent:` and the tokens.
- No forgotten todos: outside the draft, `todo[..]` is still hidden, and
  `swiss build` now says how many are left and on which pages of the PDF.
  `todos: "error"` in the report and the thesis stops the build while any
  is left. Pages look the same as before.
- `ai-tools` in the thesis and the report: the AI tools you used, as a
  list of `(name:, purpose:, sections:)`, printed as a table under its own
  heading ("AI tools", "KI-Hilfsmittel", "Outils d'IA", "Strumenti di
  IA"), on the grid. In the thesis it stands before the declaration, which
  already says that AI use is declared in the thesis; in the report after
  the bibliography.
- The old setting names are gone, as 0.3.0 announced (its table lists the
  new ones): a document that still uses one stops with a message that
  names the new setting ("onepager: aside is now `sidebar`"), and `swiss
  upgrade` leaves it on its version until you rename the setting.
- The CV stops at a setting it does not have (`lable-columns: 3`); it
  ignored it, as the other templates never did.
- Ready for Typst Universe: `universe/build.py` builds `@preview/swiss`
  with the CV as its starter template, a thumbnail, a README whose
  examples compile, and the template files under MIT-0; a test starts a
  project from it with `typst init`.

## 0.3.0 — 2026-12-24

One name per setting across the templates, one look for openings,
captions and page numbers, a reviewed and hardened command, and
documentation you can find your way in.

- Fixes found in a review: the summary's `header:` works (its title strip
  no longer stands in for it); numbers in the CV data (`date: 2020`) and
  e-mail addresses anywhere in a text build; the job application takes
  company and position as plain text (`C# Developer`); page counts find
  `.PDF` files and names with accents as macOS stores them; the poster
  works with one or two columns; `margin:` accepts a length or x / y;
  `swiss apply` takes the house style's language; `swiss upgrade` reads
  the real import line.
- Safer files: saving in `swiss ui` and `swiss edit` never writes through
  a link someone left in the folder and keeps the file's permissions;
  `swiss build` refuses a `main.pdf` that is a link; `swiss style` and
  `swiss upgrade` undo everything when something fails or you press
  Ctrl-C.
- **Look**: the middle slot of a header sits on the same column as the
  footer's (column 7) in every template without a margin column.
- **Look** (slides): the footer names a slide's own section (it showed the
  next one on the slide before a section), and the slide number is bold
  as in the other templates.
- **Look** (summary, worksheet): a one-page document has no footer, as in
  the CV, the letter and the free layout.
- **Look** (report, thesis): on the title page, a list of people starts
  on the same line as the other entries (it started one line lower).
- One name per setting in every template. The old names still work until
  0.4.0; `swiss ui` and `swiss edit` offer only the new ones:

  | Template | Old | New |
  |---|---|---|
  | free layout, summary, slides | `author` | `authors` (a name or a list) |
  | free layout, summary | `flipped` | `landscape`, as in the poster |
  | poster | `affiliation` | `institution`, as in the report and thesis |
  | slides | `slide-numbers: false` | `page-numbers: none` (`"1 / 1"`, `"1"` or `none`, as in the free layout) |
  | poster, one-pager | `band: true` | `head-fill: "accent"` (or `"ink"`) |
  | one-pager | `aside`, `aside-side`, `aside-span` | `sidebar`, `sidebar-side`, `sidebar-columns` |
  | one-pager | `aside-fill: true` | `sidebar-fill: "tint"` |
  | CV | `sidebar: "right"` | `sidebar-side: "right"`, as in the one-pager |

  Every `…-fill` setting takes a colour name: `"ink"`, `"accent"`, `"tint"`
  or `none`.
- A setting with a choice of values (`footnotes`, `figure-placement`,
  `declaration-position`, `section-fill`, `sidebar-side`, a poster's
  `columns`) stops the build with the allowed values when it gets another
  one; it was ignored. Every template setting is described in `swiss ui`
  and `swiss edit`.
- Documentation: the navigation is grouped by what you want to do (Get
  started, Templates, Make it yours, Guides and tools, Help); the page you
  are on unfolds its sections and marks the one you read. New pages: [What
  it can do](docs/features.md), every feature in one line, and, from the
  former "Settings and the look", [Change a setting](docs/configure.md),
  [Header and footer](docs/header-footer.md), [Colour, type and
  spacing](docs/look.md), [Language and dates](docs/language.md) and [House
  style](docs/house-style.md). The search box suggests common tasks before
  you type and finds pages by other words ("brand", "German", "page x of
  y").
- **Look** (cv, dossier, onepager, worksheet): every document opens with
  the heavy accent rule above its title, as the letter, report, thesis,
  poster, slides and free layout do; black heavy rules only divide.
- **Look**: captions are the same in every template: "Figure 1" in bold,
  the text in grey (the one-pager, slides, summary and free layout wrote
  "Table 1:" all in grey). Table headers are not hyphenated.
- **Look** (report, thesis): the numbers in the contents and the lists of
  figures and tables stand in the margin column, as the heading numbers do;
  a chapter at the top of a page has no header rule above its own, and the
  first chapter after the appendix title no rule under it.
- **Look** (slides): with a header, the top margin grows to three units, so
  a logo no longer touches the top edge.
- **Look** (dossier): every page shows its number, also the cover letter,
  the contents page and the documents, so the contents can be checked.
- **Look** (poster): section numbers have tabular figures, so 01 and 11
  are as wide.
- `before:` of the CV and the letter is for the job application only:
  `swiss ui` and `swiss edit` no longer list it.
- `swiss upgrade` shows only the **Look** entries for the document's
  template: entries name them as `**Look** (letter, cv):`.
- Examples: the footers of the poster and one-pager on the grid, quiet
  placeholder figures, and a two-page letter that shows the follow-up
  header.
- `swiss upgrade`: moves a document to the newest release (or `--to` any
  installed version), renders every page before and after, writes an image
  of each change, and lists the changelog's **Look** entries for its
  template. If it does not build on the new version, nothing changes;
  `--check` only looks.
- The report example shows the logo in its running header.

## 0.2.0 — 2026-12-22

Headers, footers and a logo in every template, and a house style for all
your documents.

- Headers and footers in every template: `header:` and `footer:` take three
  slots on the grid, `(left: …, middle: …, right: …)`, plus `first: true`;
  slots you leave out keep the template's own. `logo`, `page-number`,
  `page-count`, `chapter`, `doc-title` and `today` go into a slot. Report,
  thesis, letter, CV, summary, worksheet, slides, one-pager, poster, the
  free layout and the job application all have both. `swiss ui` edits them
  as three fields with buttons for the logo and the page number, and
  `swiss edit` completes the slot names.
- A logo for every template: `logo:` in the template, or `tokens: (logo:
  path("logo.svg"))` for a house style; each template shows it in its own
  place (title page, letterhead, title slide, the head of poster and
  one-pager).
- `swiss style`: your colour, logo and language once, as a house style
  (`@local/house-style`); `swiss new`, `swiss apply` and new documents in
  `swiss ui` use it as `tokens: house`, every change is checked against
  the templates first, and `swiss doctor` shows it.
- **Look** (letter, dossier): letters longer than one page get a follow-up
  header from page 2: recipient, date and page number. The page number
  moves there from the footer, which keeps your name and the subject.
- A misspelt token stops the build and suggests the right name
  (`there is no token "accnet"; did you mean "accent"?`).
- **Look** (poster): the lines of a two-line poster footer are as far apart as
  other small text.
- **Look** (cv): plain content as the CV's `footer:` now fills the name and
  role slots and keeps the page number, instead of replacing the whole
  footer.
- A documentation site in the style of the templates, built from `docs/`
  with `site/build.py` and published on GitHub Pages: how-to answers, a
  settings guide, and a search that finds every question and setting.
- `swiss install` makes the frozen releases readable for every user on the
  computer.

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
