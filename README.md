# typst-swiss

![typst-swiss: Swiss Style documents from plain text, with real pages of the CV, letter, report, thesis, slides, poster and other templates](docs/hero.png)

**Clean, consistent PDF documents in the Swiss Style, written as plain
text.** CVs, letters, reports, theses, slides, posters, fact sheets,
worksheets, exam summaries, or anything else, all in one design: a
12-column grid, one typeface, black and grey plus a single accent colour.

You write the content. The design and spacing are already done, and every
document you make looks like it belongs to the same family.

![swiss ui: the settings on the left, the CV as a form in the middle, and the page with its grid on the right](docs/screens/swiss-ui.jpg)

**`swiss ui`**, the editor in the browser: every setting a form field, the
CV as a form, and the pages next to it, updated as you type. Here with the
grid shown. Prefer a text editor? Every document is a plain `.typ` file.

**Contents**

1. [What is this?](#what-is-this)
2. [What you can make](#what-you-can-make)
3. [Quick start](#quick-start)
4. [How a document works](#how-a-document-works)
5. [Common tasks](#common-tasks)
6. [Templates in detail](#templates-in-detail)
7. [Building blocks](#building-blocks)
8. [The design](#the-design)
9. [The `swiss` command](#the-swiss-command)
10. [Installation in detail](#installation-in-detail)
11. [Troubleshooting](#troubleshooting)
12. [For contributors](#for-contributors)

---

## What is this?

**[Typst](https://typst.app)** is a free, open-source program that turns
a text file into a PDF, much like LaTeX, but fast and far simpler. You write
`= Introduction` for a heading and `*important*` for bold text, save the
file, and Typst produces the PDF in a fraction of a second.

**typst-swiss** adds four things on top of Typst:

1. **Ready-made document types** (templates) that share one design: you
   fill in your name, title and text, the layout follows.
2. **A command, `swiss`**, that sets up a new document with one line,
   builds the PDF, and keeps it updated while you write.
3. **An editor in the browser, `swiss ui`**: every setting as a form field,
   the CV as a form, and the pages next to it, updated as you type.
4. **A small terminal editor, `swiss edit`**, that suggests the available
   settings as you type, so you do not have to look them up.

**Who it is for:** students (thesis, reports, exam summaries), job
seekers (CV, cover letter), teachers (worksheets with automatic solution
sheets), researchers (posters, slides), and anyone who wants documents that
look designed without doing the design every time.

**Why text instead of Word?** The design cannot slowly drift apart:
headings, spacing and margins are always the same. The content is plain
text, so it fits in Git, Dropbox or any backup, and a CV in English and
German can share one structure. Changing one colour or font size changes
every page at once.

**What you need:** a Mac or a Linux computer, and a little comfort with
the terminal (typing a few commands). No design or programming skills.
Windows works with WSL (not tested).

**Your documents stay separate.** This repo holds only the designs and
tools, no personal content. Your CV or thesis lives in its own folder
anywhere on your computer and points to the library with one line.

---

## What you can make

| Template | For | What you get |
|---|---|---|
| `cv` | curriculum vitae | content in a simple `data.yaml` file; photo; one or two columns; several pages |
| `dossier` | job applications | cover letter, contents, CV and your references and diplomas in **one PDF**, from the CV's `data.yaml`; `swiss apply "Company"` sets it up |
| `letter` | letters, cover letters | address fits Swiss C5/C6 window envelopes (left or right window); fold marks; reference line; several signers |
| `report` | reports, project papers | title page, contents, numbered chapters, figures, tables, footnotes, bibliography, appendix |
| `thesis` | Bachelor, Master, Matura thesis | everything in `report`, plus abstracts in several languages, notes in the margin, a declaration of originality |
| `summary` | exam summaries, cheat sheets | small type in 2–3 columns, as much as possible on few pages |
| `slides` | presentations | 16:9 or 4:3, section slides, agenda, page numbers, progress bar |
| `poster` | conference posters | A3 to A0, the A4 design scaled up |
| `onepager` | fact sheets, project summaries, flyers | big title, key figures in a sidebar, one page |
| `worksheet` | worksheets, exams | numbered exercises with points, a points table that adds itself up, a solution sheet from the same file |
| `blank` (`swiss`) | anything else: programmes, invitations, price lists, notes | the design without a fixed structure; you arrange the page from [building blocks](#building-blocks) |

All of them can be in **English, German, French or Italian**. Labels like
"Contents", "Page" or "Enclosures", dates and hyphenation follow the
language you set.

| CV | Report | | Letter | Summary |
|---|---|---|---|---|
| ![cv](docs/cv-1.png) | ![report](docs/report-1.png) | ![report](docs/report-3.png) | ![letter](docs/letter-1.png) | ![summary](docs/summary-1.png) |

| Thesis | | | Poster | One-pager | Worksheet |
|---|---|---|---|---|---|
| ![thesis](docs/thesis-1.png) | ![thesis](docs/thesis-5.png) | ![thesis](docs/thesis-7.png) | ![poster](docs/poster-1.png) | ![onepager](docs/onepager-1.png) | ![worksheet](docs/worksheet-1.png) |

| Application dossier | | |
|---|---|---|
| ![dossier](docs/dossier-1.png) | ![dossier](docs/dossier-2.png) | ![dossier](docs/dossier-3.png) |

| Slides | | | | Your own layout |
|---|---|---|---|---|
| ![slides](docs/slides-1.png) | ![slides](docs/slides-4.png) | ![slides](docs/slides-6.png) | ![slides](docs/slides-7.png) | ![blank](docs/blank-1.png) |

Every page here is a real PDF made from a short text file, all with
fictional data. Open them in [`examples/`](examples).

---

## Quick start

About ten minutes, once. After that, a new document is one command.

### 1. Install Typst

Typst 0.15 or newer.

```sh
brew install typst          # macOS (with Homebrew)
```

On Linux use your package manager, `cargo install --locked typst-cli`, or
download a binary from the [Typst releases](https://github.com/typst/typst/releases).
Check with `typst --version`.

### 2. Get typst-swiss

```sh
git clone https://github.com/lucio-orlando/typst-swiss.git ~/projects/typst-swiss
~/projects/typst-swiss/bin/swiss install
```

`swiss install` makes the library known to Typst and puts the `swiss`
command into `~/.local/bin`. If that folder is not on your `PATH` yet, it
prints the line to add to your shell profile (`~/.zshrc` or `~/.bashrc`).
Open a new terminal afterwards. Optional but handy: Tab completion for the
command, with one more line in the same file:

```sh
eval "$(swiss completions zsh)"     # in ~/.zshrc (bash: completions bash, in ~/.bashrc)
```

Check that everything is in place:

```sh
swiss fonts install   # optional: so a plain `typst compile` finds Inter too
swiss doctor
```

```text
  repo      ~/projects/typst-swiss (swiss 0.1.0)
  typst     0.15.1
  fonts     Inter (~/projects/typst-swiss/fonts)
            Inter installed, plain typst finds it too
  package   @local/swiss:0.1.0 -> ~/projects/typst-swiss
  cli       ~/.local/bin/swiss
  editor    swiss edit (Python 3.9)
```

### 3. Make your first document

```sh
swiss new letter ~/Documents/my-letter
cd ~/Documents/my-letter
swiss watch --open
```

- `swiss new letter …` creates the folder with a filled-in starter file,
  `main.typ`. Run `swiss new` without anything to choose from a menu, and
  `swiss list` to see all templates.
- `swiss watch --open` builds `main.pdf`, opens it, and rebuilds it every
  time you save. Leave it running.

Now open `main.typ` in any text editor (TextEdit in plain-text mode, VS
Code, nano, …) or with `swiss edit`. Change the name and the text, save, and
the PDF updates. That is the whole workflow.

**Prefer forms over text?** Run `swiss ui` in the folder instead. It opens
the document in your browser: the settings as fields and menus, the text
with formatting buttons, and the pages next to it. In an empty folder it
lets you pick a template first. See [`swiss ui`](#swiss-ui--editor-in-the-browser).

### 4. Next steps

- Read [How a document works](#how-a-document-works) to understand the
  file you just edited (five minutes).
- Uncomment the options in the starter file: every template lists its
  most useful settings there as `// comments`.
- Look up a template in [Templates in detail](#templates-in-detail) for
  all its settings.

---

## How a document works

Every document is a folder with a `main.typ` file (and sometimes a few
more, like `data.yaml` for the CV or a photo). A `main.typ` has three
parts:

```typst
#import "@local/swiss:0.1.0": *        // 1. load the library

#show: report.with(                    // 2. choose a template and fill in its settings
  title: "Grids and Legibility",
  authors: ("Max Muster",),
  date: auto,                          //    auto = today
  accent: rgb("#0055a4"),              //    blue instead of red
)

= Introduction                         // 3. your content
The grid gives every page the *same* order.
```

1. **The import line** loads typst-swiss. `swiss new` writes it for you.
2. **The `#show:` line** picks the template (`report`, `cv`, `letter`, …)
   and its settings, written as `name: value,`. All settings are optional;
   leave out what you do not need. Lines starting with `//` are comments:
   remove the `//` to switch an option on.
3. **Everything after it** is your content, written in Typst markup.

### Writing text

The few things you need most:

| You write | You get |
|---|---|
| `= Heading`, `== Subheading` | headings (numbered in reports and theses) |
| a blank line | a new paragraph |
| `*bold*` | **bold** |
| `_highlight_` | text in the accent colour (this design uses colour instead of italics) |
| `- item` / `+ item` | bullet list / numbered list |
| `\` at the end of a line | line break |
| `#link("https://example.com")[a link]` | a clickable link |
| `#image("photo.jpg", width: 50%)` | an image from the document folder |
| `#footnote[More detail.]` | a footnote |
| `$a^2 + b^2 = c^2$` | maths |
| `@muster2024` | a citation, with a bibliography file |
| `name\@example.com` | an e-mail address in the text (a bare `@` starts a citation) |
| `// note to self` | a comment, not printed |

The [Typst documentation](https://typst.app/docs/reference/syntax/) has
the full syntax: tables, figures, maths and more.

### Settings: values you will see

| Value | Meaning |
|---|---|
| `"text"` | a piece of text, read as markup: `"*Bold* name"` works |
| `[text]` | content, can hold anything: `[Line one \ Line two]` |
| `auto` | let the template decide (e.g. `date: auto` is today) |
| `none` | switch off (e.g. `footer: none`) |
| `true` / `false` | on / off |
| `("a", "b")` | a list; a list with one item needs a comma: `("a",)` |
| `(Client: "Muster AG", Year: "2026")` | pairs of label and value |
| `path("logo.svg")` | a file next to your `main.typ`, for logos, photos and bibliographies (see below) |
| `rgb("#0055a4")` | a colour |
| `12mm`, `9pt`, `50%` | lengths |

**Files you pass to a template** (`photo`, `logo`, `bibliography`) are
written as `path("photo.jpg")`, not just `"photo.jpg"`. A plain string
would be looked up inside the library instead of in your folder. The
templates stop with a clear message if you forget.

---

## Common tasks

**Change the accent colour**

```typst
#show: cv.with(data: data, accent: rgb("#0055a4"))
```

**Write in German, French or Italian.** Labels, dates, quotes and
hyphenation follow:

```typst
#show: letter.with(…, tokens: (lang: "de", region: "ch"))   // «Swiss quotes», 12. März 2026
```

**Bigger or smaller text**

```typst
#show: report.with(…, tokens: (size: (body: 10pt)))
```

**Add a photo or logo**

```typst
#show: cv.with(data: data, photo: path("photo.jpg"))
#show: report.with(…, logo: path("logo.svg"))
```

**A two-column CV** (photo, contact and short sections in a narrow
column): put those sections under `sidebar:` instead of `sections:` in
`data.yaml`. See [`cv`](#cv--curriculum-vitae).

**Something no template covers**

```sh
swiss new blank ~/Documents/programme
```

This gives you the page, fonts and headings without a fixed structure. You
arrange the content with [building blocks](#building-blocks) such as
`span-row((8, [text]), (4, [note]))`: 8 grid columns for the text, 4 for
the note. Add `show-grid: true` to see the columns while you work. See
[`swiss`](#swiss--free-document-from-scratch).

**Split a long document into several files**

```typst
#include "chapters/introduction.typ"
#include "chapters/method.typ"
```

The `thesis` starter is already set up like this.

**Citations and a bibliography.** Put your sources in a `.bib` file
(exported from Zotero, Citavi, Mendeley …), then cite them as `@key`:

```typst
#show: thesis.with(…, bibliography: path("refs.bib"), citation-style: "apa")
```

**One look for all your documents**: see
[Overriding tokens](#overriding-tokens-per-document).

**A PDF for archiving or submission** (PDF/A, often required for theses):

```sh
swiss build --pdf-standard a-2b
```

**Images of the pages** (e.g. for a website): `swiss png --ppi 200`.

**The solution sheet of a worksheet**:
`swiss build main.typ solutions.pdf --input solutions=true`.

---

## Templates in detail

All templates work the same way: `#show: name.with(settings)`, then the
content. Every setting is optional. Strings from parameters or YAML are
read as Typst markup (`*bold*`, `_accent_`, `#link(...)`), and files are
passed as `path("…")`.

### `swiss` — free document, from scratch

For anything the other templates do not cover (programme, flyer, price
list, notes, invitation …): `swiss` sets up the page, the grid, the four
type sizes, the colours, headings, tables, code and footnotes, and leaves
the layout to you. You build it from the [building blocks](#building-blocks).
`swiss new blank <dir>` starts one, with a short tour of the blocks to
delete.

```typst
#show: swiss.with(
  title: "Grid Days 2026",
  subtitle: "Two days of talks and workshops",
  date: auto,
  // show-grid: true,   // see the 12 columns and the baseline grid while you work
)

#span-row(
  (4, stat("14", [talks])),
  (4, stat("2", [days])),
  (4, stat("120", [places])),
)

= Thursday
#label-row[09:00][*Opening* \ Max Muster]
#label-row[09:30][*The grid as a working tool*]
```

Every `span-row` cell is `(columns, content)`; the columns of a row add up
to 12. Without a title there is no head, and the page starts empty.

| Parameter | Default | |
|---|---|---|
| `title`, `subtitle` | `none` | with a title, a head opens the document (accent rule, title, subtitle) |
| `author`, `date` | `none` | shown under the title; `date: auto` is today |
| `head` | `auto` | `auto` = shown when there is a title, `true`, `false` |
| `paper`, `flipped` | `auto`, `false` | e.g. `paper: "a5", flipped: true`; `auto` takes the tokens (A4) |
| `columns` | `1` | text columns; 2, 3, 4 or 6 line up with the grid |
| `numbering` | `none` | heading numbering, e.g. `"1.1"` |
| `heading-style` | `"rule"` | level-1 headings with a rule above: `"rule"`, `"accent"`, `"plain"` (no rule) |
| `header` | `none` | `auto` = title and subtitle, or your own content; from page 2 |
| `footer` | `auto` | title, author and page number (from 2 pages); `none` or your own content |
| `page-numbers` | `"1 / 1"` | `"1 / 1"`, `"1"` or `none` |
| `show-grid` | `false` | draw the column and baseline grid |
| `tokens`, `accent` | | |

### `cv` — curriculum vitae

A heavy rule runs across the top. Below it the photo sits in columns 1–3;
beside it the name (bold) and the role (grey), both large, start at the
photo's top edge, and the contact details, label over value in cells of
three columns, end at its bottom edge. The sections follow on three edges: titles in columns 1–3,
dates in columns 4–5, entries from column 6, which keeps lines near 70
characters. One or more pages; from two pages on, a footer with
name and page number appears.

```typst
#let data = yaml("data.yaml")
#show: cv.with(data: data, photo: path(data.photo))

// optional: more sections directly in Typst
#cv-section("Interests")[
  #cv-entry(label: "Sports", text: "Running, climbing")
]
```

Without additional content you can also use the function form
`#cv(data: data)`. Its page settings only apply to the call itself, so use
the show form if content follows.

**Two columns.** Put sections under `sidebar:` instead of `sections:` in
`data.yaml` and they go into a narrow column, together with the photo and
the contact details. Both columns stay on the page grid: the sidebar takes
columns 1–4, the main part 5–12 with dates in its first two columns.

```yaml
sections:            # wide column
  - title: Experience
    entries: [...]
sidebar:             # narrow column
  - title: Languages
    entries:
      - label: German
        text: Native
  - title: Hobbies
    entries:
      - text: Diving, football, tennis
```

![cv with sidebar](docs/cv-sidebar-1.png)

| Parameter | Default | |
|---|---|---|
| `data` | `(:)` | dictionary, usually `yaml("data.yaml")` |
| `photo` | `none` | `path("photo.jpg")`, `image(..)` or bytes; 4:5 aspect ratio, columns 1–3 |
| `sidebar` | `"left"` | side of the narrow column when the data has `sidebar` sections: `"left"`, `"right"`, or `none` to list them after the others in one column |
| `sidebar-columns` | `4` | width of the narrow column in grid columns, including the empty column before the main part (4–8) |
| `label-columns` | `auto` | grid columns for dates and labels (auto: 2); 3 for long dates like "September 2021–today" |
| `dates` | `"column"` | `"inline"` sets each date on the grey line under its title and label rows as one line, in one column, for upload forms (see below) |
| `profile-size` | `"large"` | `"large"` or `"body"` for a longer profile |
| `footer` | `auto` | `auto` (multi-page only), `none` or custom content |
| `tokens`, `accent` | | see above |

YAML schema:

```yaml
name: Max Muster
role: Interaction Designer
photo: photo.jpg                # only used via path(data.photo)
contact:                        # dictionary (order is kept) …
  Email: max@example.ch         #   emails/URLs/+41… become links
  Phone: +41 79 000 00 00
  Address: Street 1, 8000 Zurich #   too wide for its cell: one line per comma
# contact: [{label: Email, value: …}]   # … or a list
profile: Short profile, set large.
profile-title: Profile          # optional, default depends on lang
sections:
  - title: Experience
    text: optional intro text
    entries:
      - date: 2021–present      # left column (alias: label)
        title: Position         # bold
        org: Company            # grey, combined with location
        location: Zurich
        text: paragraph
        bullets: [point, point]
        tags: [A, B, C]         # "A · B · C"
```

Entries with a `title` or `bullets` get one empty line of space, plain
label/value rows half a line.

**Upload forms (ATS).** Many job portals read the text out of your PDF to
fill in their form. Most of them read by position, and a date column next
to the entries looks to them like a separate column of text: the dates can
end up detached from their jobs. The PDF is tagged, which helps the ones
that read tags, but for upload forms build a second copy with
`dates: "inline"`: every date then sits on the grey line under its title
("Company, 08/2023 – 07/2025") and label rows read as one line. The CV
never hyphenates, so no keyword is split across two lines.

```typst
#show: cv.with(data: data, photo: path(data.photo), dates: "inline")
```

### `dossier` — job application

In Switzerland you usually send an application as one PDF: the cover
letter, the CV, then your references (Arbeitszeugnisse) and diplomas. The
`dossier` template builds exactly that from the `data.yaml` of your CV:

1. **Cover letter**: the `letter` template. Your name, address, phone and
   e-mail come from the CV data; the place defaults to the town in your
   address; the subject reads "Application as …"; the enclosures list itself.
2. **Contents**: "Application as … at …", every part with its page number
   (the numbers are links), your name and contact at the foot.
3. **CV**: the `cv` template, with the same data.
4. **Documents**: every page of every PDF you list, at full size.

Every part is a bookmark in the PDF, and nothing is hyphenated, because job
portals read the whole file.

![dossier](docs/dossier-2.png)

**Start one per application** from your CV folder:

```sh
cd ~/Documents/cv
swiss apply "Beispiel AG" --position "Interaction Designer"
#   ./application-beispiel-ag/  main.typ, data.yaml, photo, documents/
swiss apply "Beispiel AG" --cv data-de.yaml     # German: from data-de.yaml
```

`swiss apply` copies the CV data and the photo, so each application keeps
the version you sent. Put your references and diplomas into `documents/`,
list them in `main.typ`, write the letter below the settings and run
`swiss watch --open`.

```typst
#import "@local/swiss:0.1.0": *
#let data = yaml("data.yaml")

#show: dossier.with(
  data: data,
  photo: path(data.photo),
  company: "Beispiel AG",
  position: "Interaction Designer",
  recipient: ("Beispiel AG", "Ms Erika Beispiel", "Bahnhofstrasse 99", "3000 Bern"),
  documents: (
    (title: "Reference Muster AG", file: path("documents/reference.pdf")),
    (title: "Bachelor diploma", file: path("documents/diploma.pdf")),
  ),
)

Dear Ms Beispiel

The text of your letter.
```

**Signature.** Put a `signature.png` (or `.jpg`, `.svg`) next to your CV
data: `swiss apply` copies it and sets it under the letter.

**Before you send it**, `swiss build` checks what a job portal will see:

- **File size.** Above 5 MB it names the largest documents, because many
  portals accept no more. Scan at 150–200 dpi in greyscale, or compress the
  scans first. Set another limit with `SWISS_MAX_MB=10 swiss build`.
- **Scans without text.** A scanned reference is an image: portals that read
  the text get nothing from it. `swiss build` lists such documents; run them
  through OCR (for example [ocrmypdf](https://ocrmypdf.readthedocs.io)) if it
  matters. The check uses `pdftotext`, or PDFKit on macOS.

**Page counts.** Typst cannot tell how many pages a PDF has. `swiss build`,
`watch`, `ui` and `edit` count them for you. With a plain `typst compile`,
give the number yourself: `pages: 2`, or `pages: (1, 3)` for single pages.

| Parameter | Default | |
|---|---|---|
| `data`, `photo` | | the CV data and photo, as for `cv` |
| `company`, `position` | `none` | for the subject and the contents page |
| `recipient` | `()` | address lines of the letter |
| `sender` | `auto` | name, address, phone and e-mail from `data.contact`, or a `letter` sender |
| `place` | `auto` | the town of your address, without the postcode |
| `date`, `closing`, `signature`, `window` | | as in `letter`; `closing: auto` is the usual greeting in the document language |
| `subject` | `auto` | "Application as <position>" |
| `enclosures` | `auto` | the CV and the documents; an array or `()` |
| `documents` | `()` | `(title:, file: path(..), pages: auto \| n \| (1, 3))` each |
| `contents` | `true` | the contents page after the letter |
| `cv-options` | `(:)` | options for `cv`, e.g. `(dates: "inline")` for job portals |
| `tokens`, `accent` | | for all parts |

### `report` — report, project paper

Running text in columns 5–12; chapter numbers, captions and running heads
hang in the margin column 1–4. Title page, table of contents, numbered
headings, figures/tables/code with captions, footnotes, numbered
(left-aligned) equations, bibliography, page numbers, optional lists of
figures and tables, appendix.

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

#### Long-form features (`report` and `thesis`)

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

### `thesis` — Bachelor, Master or Matura thesis

The report layout with everything a submission needs: a title page with
programme, supervisors and examiners; roman-numbered front matter
(abstracts in several languages, acknowledgements, contents, lists,
abbreviations); chapters that open on a new page with a large number;
sidenotes by default; floating figures; bibliography; appendix A, B, …; and
a declaration of originality with signature lines (texts in en/de/fr/it).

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

### `letter` — letter, Swiss format

For C5/C6 window envelopes following SN 010 130. The address snaps to the
grid column that lies inside the window (right: column 7 ≈ 113 mm, left:
column 1 = 24 mm). Your name sits under a short accent bar at the top; your
address and contact details stand beside the window, level with the return
address. The letter body runs in columns 1–9.

```typst
#show: letter.with(
  sender: (
    name: "Max Muster",
    address: ("Musterstrasse 1", "8000 Zurich"),
    contact: (Phone: "+41 79 000 00 00", Email: "max@example.ch"),
  ),
  recipient: ("Beispiel AG", "Ms Erika Beispiel", "Bahnhofstrasse 99", "3000 Bern"),
  place: "Zurich",
  subject: "Application",
  closing: "Kind regards",
  window: "left",
)

Dear Ms Beispiel

…
```

| Parameter | Default | |
|---|---|---|
| `sender` | `(:)` | `(name:, address:, contact:)`; `address` as a list or a string with line breaks |
| `recipient` | `()` | lines as a list, a string with `\n` or content |
| `place`, `date` | `none`, `auto` | gives "Zurich, 14 March 2026" |
| `subject` | `none` | bold |
| `closing` | `none` | e.g. "Kind regards" |
| `signature` | `none` | e.g. `image("signature.png", height: 12mm)` |
| `signer` | `auto` | name below the closing (default: `sender.name`); a list for several signers side by side, with `signature` as a list too |
| `enclosures` | `()` | enclosures |
| `cc` | `()` | who gets a copy, listed after the enclosures |
| `references` | `()` | reference line above the subject: `("Your reference": "AB 12", "Our reference": "MM")`; the date joins it |
| `logo` | `none` | replaces the name in the letterhead |
| `window` | `"right"` | `"right"` or `"left"` |
| `window-geometry` | `(:)` | overrides `top`, `left`, `width`, `height`, `ref`, `column` |
| `return-address` | `auto` | return address line in the window; `none` or custom content |
| `fold-marks` | `true` | fold marks at 105 and 210 mm |

Geometry (from the top-left corner of the sheet, after KOMA-Script
SN/SNleft):

| Window | address field top | left | width × height | place/date line |
|---|---|---|---|---|
| right | 45 mm | 112 mm | 90 × 45 mm | 98.5 mm |
| left | 35.5 mm | 20 mm | 100 × 45 mm | 89 mm |

### `summary` — exam summary

Two columns (6 grid columns each), dense typography with its own default
sizes (`6.5 / 7.5 / 9 / 16 pt`), narrower margins, no title page, just a
header strip.

```typst
#show: summary.with(
  title: "Linear Algebra",
  subtitle: "Module MA-201",
  author: "Max Muster",
  numbering: "1.1",
)
```

| Parameter | Default | |
|---|---|---|
| `title`, `subtitle`, `author` | `none` | |
| `date` | `auto` | |
| `columns` | `2` | `3` works well with `flipped: true` |
| `flipped` | `false` | landscape |
| `numbering` | `none` | e.g. `"1.1"` |
| `column-rule` | `false` | hair rule in the middle of each column gutter |
| `column-break` | `false` | every `=` heading starts a new column |
| `toc` | `false` | compact table of contents at the start |
| `tokens`, `accent` | | merged over the compact defaults |

### `slides` — presentation, 16:9 or 4:3

`= Section` makes a section slide, `== Title` starts a new slide; the
content between two headings belongs to that slide. A footer with title,
section and "n / N", and a thin progress bar in the accent colour. Own
defaults: 8 mm unit, sizes `12 / 18 / 28 / 54 pt`, no hyphenation.

```typst
#show: slides.with(
  title: "Grids and Legibility",
  author: "Max Muster",
  event: "Design Research Colloquium",
)

= Results
== Reading time
#split(6)[Text left][#stat("−13 %", [reading time])]

#statement[A consistent grid made reading 13 % faster.]
#focus[Questions?]
#full-image(image("photo.jpg"), caption: [Zurich, 1959])
```

| Parameter | Default | |
|---|---|---|
| `title`, `subtitle`, `author`, `event` | `none` | title slide |
| `date` | `auto` | |
| `logo` | `none` | |
| `progress` | `true` | progress bar |
| `aspect` | `"16-9"` | `"16-9"` or `"4-3"` |
| `agenda` | `false` | slide listing the sections after the title slide |
| `slide-numbers` | `true` | "n / total" in the footer |
| `footer` | `auto` | the title; `none` hides the footer, or own content |
| `section-fill` | `"ink"` | section slides: `"ink"`, `"accent"` or `"none"` |
| `tokens`, `accent` | | merged over the presentation defaults |

### `poster` — A3 to A0

The A4 design scaled up: every length token (unit, gutter, margins, type
sizes) is multiplied by the short side of the paper / 210 mm, so an A1
poster has the proportions of an A4 page. Large title, body in grid-aligned
columns with numbered sections, footer row for contact and references.

```typst
#show: poster.with(
  title: "Typographic Grids in Responsive Interfaces",
  subtitle: "One sentence with the main finding.",
  authors: ("Max Muster", "Erika Beispiel"),
  affiliation: "Muster University \\ School of Design",
  event: "Design Research Conference 2026",
  paper: "a1",
  footer: grid(columns: (1fr, 1fr), [*Contact* \ ..], [*Project* \ ..]),
)
```

| Parameter | Default | |
|---|---|---|
| `title`, `subtitle`, `authors`, `affiliation` | `none` | |
| `event`, `date` | `none` | top right |
| `logo` | `none` | top left |
| `paper` | `"a1"` | `"a3"`, `"a2"`, `"a1"`, `"a0"` |
| `landscape` | `false` | |
| `columns` | `3` | 2, 3, 4 or 6 stay on the 12-column grid |
| `footer` | `none` | bottom row |
| `band` | `false` | head in white on the accent colour |
| `numbering` | `"01"` | section numbers; `none` for plain headings |
| `tokens`, `accent` | | applied before scaling |

`scale-tokens(t, k)` is exported for your own large formats.

### `onepager` — fact sheet, project summary

One A4 page: kicker, title and lead at the top, then a sidebar with key
figures (columns 1–4) next to the text (5–12), or the text in columns.

```typst
#show: onepager.with(
  kicker: "Research project · 2026",
  title: "Typographic Grids in Responsive Interfaces",
  lead: "How a fixed 12-column system keeps its order on fluid screens.",
  aside: [#stat("48", [participants]) #stat("−13 %", [reading time])],
  footer: [Muster University · max\@example.ch],
  // band: true,     // head on an accent band
)
```

| Parameter | Default | |
|---|---|---|
| `kicker`, `title`, `lead` | `none` | |
| `date`, `logo` | `none` | top right |
| `aside` | `none` | sidebar content; `none` = no sidebar |
| `aside-span`, `aside-side` | `4`, `"left"` | sidebar width in columns, `"left"` or `"right"` |
| `columns` | `1` | text columns when there is no sidebar |
| `footer` | `none` | |
| `band` | `false` | head in white on the accent colour |
| `meta` | `()` | facts row under the head: `(Client: "Muster AG", Duration: "6 months")`, three columns per fact |
| `aside-fill` | `false` | grey tint behind the sidebar |
| `tokens`, `accent` | | |

### `worksheet` — worksheet, exam

Numbered exercises with points, a points table that adds itself up, name
fields, and answer space. The same source gives the solution sheet:
`swiss build main.typ solutions.pdf --input solutions=true`.

```typst
#show: worksheet.with(
  subject: "Typography", course: "Class 3b",
  title: "Worksheet 4: Grid systems",
  duration: "45 min",
  grade: true,
)

#exercise(points: 2, title: [Terms])[
  The space between two columns is called the #blank[gutter].
]
#exercise(points: 3)[
  #choice(correct: (0, 2), columns: 2, [..], [..], [..], [..])
]
#exercise(points: 4)[
  Explain …
  #solution(lines: 4)[Model answer.]          // writing lines for students
]
#exercise(points: 5)[
  Calculate …
  #solution(space: squares(40mm))[Working.]   // 5 mm squares for students
]
```

| Parameter | Default | |
|---|---|---|
| `title`, `subject`, `course` | `none` | |
| `date`, `duration` | `auto`, `none` | top right |
| `instructions` | `none` | small note under the head |
| `fields` | `auto` | fields to fill in; default name and class |
| `points-table` | `true` | points per exercise, total, empty score row |
| `grade` | `false` | grade column in the points table |
| `solutions` | `auto` | `auto` reads `--input solutions=true` |
| `numbering` | `"1"` | exercise numbers: `"1"`, `"A"`, `"a"`, `"I"`, … |
| `answer-style` | `"lines"` | space left by `solution`: `"lines"` or `"squares"` (maths) |
| `tokens`, `accent` | | |

---

## Building blocks

Small pieces for your own layouts (with `swiss new blank`) or for additions
inside any template. They all follow the design of the surrounding
document: colours, sizes and grid.

The most important one is `span-row`: it puts content side by side on the
12-column grid. `span-row((8, [Text]), (4, [Note]))` gives the text 8
columns and the note the remaining 4.

| Function | |
|---|---|
| `span-row((3, a), (9, b))` | one grid row; cells as `(columns, content)` or `(x: 4, span: 9, body: ..)` |
| `columns-from(4, to: 12)[..]` | restrict content to columns 4–12 |
| `label-row[Label][Content]` | label in 1–3, content in 4–12 (`split`, `label-style: "bold" \| "muted" \| "accent" \| "plain"`) |
| `meta-list(("City", [Zurich]), ..)` | several compact label rows |
| `hrule(strength: "hair" \| "regular" \| "heavy")` | full-width rule |
| `callout(title: ..)[..]` | box with an accent bar |
| `stat("48", [label])` | key figure: large accent number with a label |
| `split(6)[a][b]` | two columns: 6 grid columns, then the rest |
| `sidenote[..]`, `margin-note[..]`, `todo[..]`, `wide[..]`, `abbr("KEY")` | long-form helpers (`report`, `thesis`) |
| `exercise`, `solution`, `blank`, `choice`, `lines(n)`, `squares(h)` | worksheet helpers |
| `type-size("large")[..]` | text in one of the four token sizes |
| `muted[..]`, `accent[..]`, `marker()`, `tag-line(("a", "b"))` | small highlights |
| `vu(2)` | vertical space of 2u |
| `cv-section`, `cv-entry` | CV sections by hand |
| `appendix` | `#show: appendix` |
| `grid-overlay()` | column and baseline grid overlay: the lines are where body text sits |
| `make-tokens(..)`, `merge(a, b)`, `scale-tokens(t, k)`, `defaults`, `theme` | tokens |
| `format-date(t, datetime)` | localised date |

---

## The design

The **Swiss Style** (also International Typographic Style) comes from
Swiss graphic design of the 1950s and 60s: posters, signage and books
built on a strict grid, with one sans-serif typeface, flush-left text and
very few colours. It is calm, readable and easy to scan, which is exactly
what CVs, reports and slides need.

The library turns these ideas into rules every template follows:

- **Grid:** the page has 12 columns. Everything is placed in whole
  columns, never at arbitrary positions
  (`span-row((3, [Label]), (9, [Content]))`).
- **Baseline grid:** all vertical spacing is a multiple of one unit
  (4 mm), so lines of text sit at the same heights across the page. In the
  CV every baseline sits on this grid (or half-way, 2 mm, between entries):
  the large name and profile, the small contact labels and the photo are
  fitted to it, and a test checks every line.
- **Type:** one typeface ([Inter](https://rsms.me/inter/)), Regular and
  Bold only, four sizes. Emphasis uses the accent colour (or bold)
  instead of italics, also in bibliographies. Code and equations are the
  only exceptions: they need a monospace and a maths font.
- **Setting:** flush left, ragged right, never centred, never justified.
- **Colour:** black and grey, plus a single accent colour (red by default).
- **Margins:** deliberately asymmetric, wider on the left.
- **Lines:** three weights only, hair (grey), regular and heavy.

Every template checks its tokens against these rules: five sizes, sizes
that do not grow, equal left and right margins, a grid other than 12
columns or an unknown option stop the build with a message that says what
to change. To break a rule on purpose, add `strict: false` to the tokens.

### Tokens

All of these values live in one place, [`src/tokens.typ`](src/tokens.typ),
as *tokens*. Change a token and every element that uses it follows.

| Token | Default | Meaning |
|---|---|---|
| `unit` | `4mm` | base unit u; all vertical spacing is a multiple of it |
| `paper` | `"a4"` | paper size |
| `margin` | `(left: 24mm, right: 12mm, top: 16mm, bottom: 24mm)` | asymmetric margins (6u / 3u / 4u / 6u) |
| `columns` | `12` | grid columns |
| `gutter` | `4mm` | column gutter |
| `font` | `("Inter",)` | the one typeface (ships in `fonts/`) |
| `mono` | `("DejaVu Sans Mono",)` | code (built into Typst) |
| `math` | `("New Computer Modern Math",)` | equations (built into Typst) |
| `cap` | `0.727` | cap height of the font in em (for the baseline grid) |
| `size` | `(small: 7.5pt, body: 9pt, large: 13pt, display: 28pt)` | the four type sizes |
| `pitch` | `(small: 0.875, body: 1, large: 1.5, display: 2.75)` | line pitch per size, in u |
| `ink` / `gray` / `rule` / `tint` | `#111111` / `#6e6e6e` / `#c4c4c4` / `#f2f2f2` | text, secondary text, rules, fills |
| `accent` | `#e2001a` (red) | the one accent colour |
| `lang` / `region` | `"en"` / `none` | language: hyphenation, quotes, generated labels (`en`, `de`, `fr`, `it`) |
| `hyphenate` | `true` | hyphenation in ragged-right text |
| `stroke` | `(hair: 0.5pt, regular: 0.75pt, heavy: 2pt)` | the three line weights; every rule and table line uses one |
| `figures` | `"proportional"` | `"tabular"`: all digits the same width, so numbers line up |
| `emphasis` | `"accent"` | how `_text_` is set: `"accent"` (colour) or `"bold"` |
| `links` | `"plain"` | how links look: `"plain"`, `"accent"` or `"underline"` |
| `marker` | `"–"` | bullet of `-` lists, in the accent colour |
| `strict` | `true` | check the tokens against the rules above; `false` turns it off |

### Overriding tokens per document

Every template accepts `tokens:` (deep-merged over the defaults, so you
only list what changes) and `accent:` as a shortcut:

```typst
#show: report.with(
  title: "…",
  accent: rgb("#0055a4"),
  tokens: (
    size: (body: 9.5pt),            // the other sizes stay
    font: ("Helvetica Neue",), cap: 0.717,  // another face, with its cap height
    margin: (left: 30mm),           // top/right/bottom stay
    lang: "de", region: "ch",       // Swiss German labels and «quotes»
    figures: "tabular",             // numbers line up in tables
    links: "underline",
  ),
)
```

To share one look across several documents, define your own token set:

```typst
// house-style.typ
#import "@local/swiss:0.1.0": make-tokens
#let house = make-tokens(accent: rgb("#007a5e"), unit: 3.5mm)

// main.typ
#import "@local/swiss:0.1.0": *
#import "house-style.typ": house
#show: letter.with(tokens: house, …)
```

### Showing the grid

```typst
#set page(background: grid-overlay())   // before the #show line!
#show: cv.with(…)
```

In the free document `swiss` it is an option: `show-grid: true`.

Without touching the file, every template draws the grid when it is
compiled with an input, which is what the Grid button in `swiss ui` does:

```sh
typst compile --input swiss-grid=true main.typ grid.pdf
```

---

## The `swiss` command

```text
swiss new [<template>] [<dir>]   start a document (asks when arguments are missing)
swiss apply <company> [--cv ..]  job application dossier from your CV data (see dossier)
swiss edit [file|dir]            small editor with swiss completion, builds on save
swiss ui [dir|file]              editor in the browser with forms and a live preview
swiss build [file|dir] [args]    compile to PDF (default: main.typ)
swiss watch [file|dir] [args]    recompile on every change (--open shows the PDF)
swiss png [file|dir] [args]      export every page as PNG
swiss open [file|dir]            open the PDF (builds it first if it is missing or old)
swiss list                       available templates

swiss install [--no-bin]         link the repo as @local/swiss (+ CLI into ~/.local/bin)
swiss uninstall                  remove the links again
swiss update                     git pull the library, relink if the version changed
swiss fonts [install|uninstall]  copy Inter into your font folder for plain typst, or remove it
swiss doctor                     check typst, fonts, package and CLI (exit 1 on problems)
swiss completions [zsh|bash]     tab completion for your shell
swiss examples                   rebuild examples/ and the docs/ screenshots
swiss help [command]             overview, or details on one command
```

```sh
swiss new                        # pick a template from a menu, Tab completes the folder
swiss new cv ~/Documents/cv
swiss new blank ~/Documents/flyer   # no fixed structure, build your own layout
cd ~/Documents/cv
swiss watch --open               # opens the PDF and updates it on every save
```

Extra arguments are passed straight to Typst, e.g.
`swiss build main.typ out.pdf --pages 1` or `swiss png --ppi 300`.

Useful ones:

- `swiss build --pdf-standard a-2b` — archival PDF/A, often required when
  submitting a thesis.
- `swiss build --pdf-standard ua-1` — accessible, tagged PDF/UA. Typst then
  insists on alt text for every image (`image(.., alt: "…")`) and equation
  (`math.equation(alt: "…", block: true, $ … $)`).
- `swiss build main.typ solutions.pdf --input solutions=true` — the
  solution sheet of a `worksheet`.

`swiss new` copies the scaffold from [`scaffolds/`](scaffolds), pins the
import to the current version, and checks everything before it writes: it
refuses unknown templates (with a "did you mean"), non-empty folders, files
in the way and folders inside the library repo. Typos in commands get a
suggestion too, and every command checks for Typst 0.15 or newer.

### Tab completion

Add one line to your shell profile:

```sh
eval "$(swiss completions zsh)"     # ~/.zshrc
eval "$(swiss completions bash)"    # ~/.bashrc
```

Tab then completes commands, template names after `swiss new`, `.typ`
files and folders, and common Typst flags (`--open`, `--pages`, `--input`,
`--pdf-standard`, …).

### `swiss ui` — editor in the browser

```sh
swiss ui                 # the document in the current folder
swiss ui ~/Documents/cv  # or any document folder
swiss ui ~/Documents/new # a new folder: choose a template first
```

![swiss ui with a report: settings on the left, the text with coloured headings in the middle, the title page on the right](docs/screens/swiss-ui-text.jpg)

The CV form with the grid shown is at the [top of this page](#typst-swiss).

- **Settings** (left): every setting of the template in plain words,
  grouped into Content, Look, Page & layout, Structure and Advanced, with
  a search field. Few choices are buttons, longer lists a menu, on/off a
  switch; dates have a date picker, the accent colour has swatches and a
  picker, and the language is one click. Files like a photo or logo have a
  "Choose…" button or can be dropped on the field (the file is copied into
  the document folder). A red mark shows what is set in the file; "Reset"
  goes back to the default. **Design** edits the [tokens](#tokens) as a
  form: the four type sizes, base unit, gutter, margins, grey, rule
  weights (Light, Regular, Strong or your own), hyphenation, figures,
  emphasis, links and the list marker. Values that break the rules
  (sizes that do not grow, equal left and right margins) are not saved
  and say why.
- **Text** (middle): the content, coloured as you type (headings, bold,
  accent, functions, comments), with buttons for headings, bold, accent,
  lists, links, images, footnotes and page breaks, and an "Insert" menu
  with a search over all [building blocks](#building-blocks). Drop or paste
  an image to add it as a figure. Errors appear below the text and are
  underlined in it; click one to jump there.
- **CV data**: for the CV, `data.yaml` as a form. Sections and entries fold
  to one line each (date, title, organisation), bullet points are a list
  (Enter adds the next one), entries move up and down.
- **Preview** (right): the pages, rebuilt less than a second after you
  stop typing, with page arrows and zoom. **Grid** draws the document's 12
  columns and baseline grid over the pages, so you can see what lines up;
  the PDF stays without it. "Open PDF" opens `main.pdf` in your viewer.

The panes can be resized by dragging the lines between them. In a narrow
window, Settings, Write and Preview become tabs at the top. The editor
takes on the accent colour of your document.

There is no save button: every change is written to the files straight
away, and `main.pdf` is kept up to date. `swiss ui` changes only the
settings you touch, so the comments and layout of `main.typ` stay as they
are. One thing to know: saving the CV form rewrites `data.yaml` without its
`# comments`. You can keep editing the same files in another editor at the
same time; the page follows those changes.

The editor runs on your computer only (at `127.0.0.1`, not reachable from
the network) and stops with `Ctrl+C` in the terminal. Options:
`--port 8080` for a fixed address, `--no-open` to not open the browser.

### `swiss edit` — editor with completion

A small terminal editor in the spirit of nano, made for these documents.
You do not need it: any text editor works, `swiss edit` just knows the
templates and their settings.

```sh
swiss edit              # main.typ in the current folder
swiss edit data.yaml    # the CV's data
```

```text
 swiss edit  main.typ *                                            Ln 22, Col 5
14    examiners: ("First Last",),
15    place: "City",
16    date: auto,
17    // logo: path("logo.svg"),
18     footnotes   "margin"             param  thesis.],
19     focus       focus(body)       function  Deutsch.]),
20     format-date format-date(t, d) function
21     footnote    footnote[body]       typst
22    fo
 ✓ main.pdf  0.1 s
 footnotes: "margin" (default) | "page"
^S Save ^Q Quit Tab Complete ^F Find ^G Line ^Z Undo ^K Cut ^U Paste ^O PDF
```

- **Tab completes what fits at the cursor**: functions after `#`
  (`#side` → `#sidenote[]`; `#thes` → `#show: thesis.with(…)`), the
  parameters of the call you are in (already used ones are left out), their
  allowed values (`footnotes:` → `"margin"`, `"page"`), design tokens inside
  `tokens: ( … )`, the import line, and the keys of a CV `data.yaml`
  (`sections`, `entries`, `bullets`, …).
- The line above the shortcuts describes the function or parameter under
  the cursor. Everything is read from the library source and its `///`
  comments, so new templates and parameters show up without changes to the
  editor.
- **Every save builds the PDF**; errors are marked in the margin, `Ctrl+N`
  jumps to them, `Ctrl+O` opens the PDF.
- Keys: `Ctrl+S` save · `Ctrl+Q` quit · `Ctrl+Z`/`Ctrl+Y` undo/redo ·
  `Ctrl+F` find · `Ctrl+G` go to line · `Ctrl+K`/`Ctrl+U` cut/paste lines ·
  `Ctrl+D` duplicate line · `F1` all keys. Pasting keeps indentation as is.

Needs `python3` 3.9 or newer (macOS ships it); no packages to install.

### Autocomplete in other editors

For VS Code, Zed, Neovim, Helix and others, use the Typst language server [Tinymist](https://github.com/Myriad-Dreamin/tinymist)
(extensions for VS Code, Zed, Neovim, Helix and others). It reads the
installed `@local/swiss` package, so typing `#show: thesis.with(` suggests its
parameters and shows the documentation comments. Add the fonts in its
settings (`tinymist.fontPaths`: the repo's `fonts/` folder), or run
`swiss fonts install`, to get the same output as `swiss build`.

---

## Installation in detail

Requirements: [Typst](https://typst.app) **0.15** or newer, bash (macOS or
Linux), and for `swiss edit` and `swiss ui` Python 3.9 or newer (macOS
ships it; no packages to install).

`swiss install` does two things:

1. It **symlinks** the repo into Typst's local package directory, which
   makes `#import "@local/swiss:0.1.0": *` work in any folder:
   - macOS: `~/Library/Application Support/typst/packages/local/swiss/0.1.0`
   - Linux: `${XDG_DATA_HOME:-~/.local/share}/typst/packages/local/swiss/0.1.0`
   - If `TYPST_PACKAGE_PATH` is set, that path is used instead.
2. It links the CLI to `~/.local/bin/swiss` (skip with
   `swiss install --no-bin`). If `~/.local/bin` is not on your `PATH`, it
   tells you what to add to your shell profile.

Running it again is safe. `swiss uninstall` removes both links (only if
they point to this repo).

### Updating

```sh
swiss update
```

This pulls the latest library version. Because the package is a symlink,
every document uses it immediately. If an update raises the version in
`typst.toml` (e.g. to `0.2.0`), `swiss update` relinks and tells you;
bump the import line in your documents when you are ready. The old version
link stays and also points to the repo, i.e. to the new code. To freeze a
document on an old release, copy a checkout of that tag into the package
directory instead.

### Fonts

Inter (Regular and Bold) ships in [`fonts/`](fonts) with its
[OFL licence](fonts/OFL.txt). `swiss build`, `watch`, `png`, `edit` and
`ui` add it automatically. A plain `typst compile`, Tinymist or another
editor only finds it when it is installed:

```sh
swiss fonts install     # copies it into ~/Library/Fonts (Linux: ~/.local/share/fonts)
swiss fonts             # shows whether plain typst finds it
swiss fonts uninstall   # removes those copies again (an Inter from elsewhere stays)
```

Without Inter, Typst warns `unknown font family: inter` and sets the text
in its default serif. Instead of installing, you can also pass
`--font-path ~/projects/typst-swiss/fonts` or set `TYPST_FONT_PATHS`. To use another face,
set `tokens: (font: ("Helvetica Neue",), cap: 0.717)`.

### The Typst web app

The web editor at typst.app cannot see `@local` packages. Upload
`lib.typ`, the `src/` folder and the fonts into your project there and
import `#import "lib.typ": *` instead.

---

## Troubleshooting

**`swiss: command not found`**
`~/.local/bin` is not on your `PATH`. Run
`~/projects/typst-swiss/bin/swiss install` again: it prints the line to
add to `~/.zshrc` or `~/.bashrc`. Then open a new terminal.

**`error: package not found (searched for @local/swiss:0.1.0)`**
The library is not installed for Typst, or the version in the import line
does not match. Run `swiss install`, then `swiss doctor`, and compare the
version it shows with your import line.

**`cv: pass the photo as path("photo.jpg") …`**
Files given to a template must be written as `path("photo.jpg")`, not
`"photo.jpg"` (see [Settings](#settings-values-you-will-see)).

**`error: file not found (searched at …/photo.jpg)`**
The file is not where the path says. Paths are relative to the `.typ`
file in which `path(..)` is written.

**``error: label `<example.ch>` does not exist in the document``**
An e-mail address in your text: in markup, `@` starts a reference. Write
`name\@example.com`. A value that is only an address (like the CV
contact `Email: max@example.ch`) works as it is.

**The PDF does not update.** Is `swiss watch` still running? Typst errors
appear in that terminal; the PDF keeps the last good version until the
error is fixed. `swiss edit` marks errors in the margin.

**The fonts look different from the screenshots.** You probably called
`typst` directly without the bundled fonts. Use `swiss build`, or see
[Fonts](#fonts).

**Something else.** `swiss doctor` checks Typst, the fonts, the package
link and the CLI, and says what to do for each problem.

---

## For contributors

### Repo structure

```text
typst-swiss/
├── typst.toml            package manifest (@local/swiss)
├── lib.typ               entry point: exports tokens, building blocks, templates
├── src/
│   ├── tokens.typ        design tokens, merge, baseline metrics
│   ├── grid.typ          12-column grid, margin column, overlay
│   ├── components.typ    base setup, rules, label rows, header/footer
│   ├── i18n.typ          labels, declarations, date format (en/de/fr/it)
│   ├── longform.typ      sidenotes, floats, running heads, two-sided, draft
│   └── templates/        swiss (free), cv, letter, onepager, poster,
│                         report, slides, summary, thesis, worksheet
├── scaffolds/            starter files per template (for swiss new)
├── examples/             examples with fictional data + rendered PDFs
├── docs/                 README images: hero.typ banner, page screenshots (swiss examples)
├── fonts/                Inter + OFL licence
├── bin/swiss             CLI
├── bin/swiss_edit.py     swiss edit (terminal editor)
├── bin/swiss_ui.py       swiss ui (local web server)
├── ui/                   swiss ui page: index.html, app.js, style.css
├── tests/                CLI, template option, editor and ui tests
└── .github/workflows/    CI: shellcheck, tests, example builds
```

The examples import the library relatively (`../../lib.typ`) so they build
without installation; `swiss examples` rebuilds them, the page
screenshots, and the banner at the top of this README (`docs/hero.typ`,
set from the example PDFs). The `swiss ui` screenshots in `docs/screens/`
are taken by hand, at 1440 × 820 and 2× pixel density.
Documents of your own always use `@local/swiss:<version>`.

### Adding a template

1. `src/templates/<name>.typ` with `#let <name>(…, tokens: (:), accent: auto, body)`.
   Document it with `///` comments: the first line is the summary, then
   one `- param: …` line per parameter. Allowed values come first, as
   `"a" (default) | "b"`, so `swiss edit` and `swiss ui` can offer them.
2. Export it in `lib.typ`.
3. `scaffolds/<name>/main.typ` whose first line is
   `// swiss:<name> — short description` (shown by `swiss list`).
4. `examples/<name>/main.typ` with fictional data, then `swiss examples`.
5. A `tests/options/<name>.typ` that uses the options, and a section in
   this README.

### Tests

```sh
tests/cli.sh                                                # every command, in a temporary HOME
python3 -m unittest discover -s tests -p '*_test.py'        # editor, swiss ui, pages, baselines
python3 tests/visual_test.py --update                       # after an intended design change
```

- **Visual tests** (`tests/visual_test.py`) render every page of every
  example and option test and compare it with the reference in
  `tests/visual/`. A changed page writes `tests/visual/diff/<page>.png`:
  the old page, the changes in red, the new page. After an intended change,
  `--update` replaces the references; look at them in the git diff before
  committing.
- **Baseline test** (`tests/baseline_test.py`) checks that every line of the
  single-column CV sits on the baseline grid.

CI runs all of them, `shellcheck` and a build of all examples on Linux and
macOS for every push; when pages differ it keeps the diff images as a
download of the run.

## Licence

Code: MIT (see [`LICENSE`](LICENSE)). Inter: SIL Open Font License 1.1
(see [`fonts/OFL.txt`](fonts/OFL.txt)).
