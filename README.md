# typst-swiss

![typst-swiss: Swiss Style documents from plain text, with real pages of the CV, letter, report, thesis, slides, poster and other templates](docs/hero.png)

**Clean, consistent PDF documents in the Swiss Style, written as plain
text.** CVs, letters, reports, theses, slides, posters, fact sheets,
worksheets, exam summaries, or anything else, all in one design: a
12-column grid, one typeface, black and grey plus a single accent colour.

You write the content. The design and spacing are already done, and every
document you make looks like it belongs to the same family.

**[Documentation](https://lucio-orlando.github.io/typst-swiss/)** · [How it works](#how-it-works) ·
[Quick start](#quick-start) · [Templates](#what-you-can-make) ·
[Changelog](CHANGELOG.md)

> **Read the documentation at [lucio-orlando.github.io/typst-swiss](https://lucio-orlando.github.io/typst-swiss/).**
> Every template with every setting, short answers for everyday tasks,
> search on every page, and the docs of the release your document uses.
> The same pages are in [`docs/`](docs/README.md), as Markdown.

![swiss ui: the settings on the left, the CV as a form in the middle, and the page with its grid on the right](docs/screens/swiss-ui.jpg)

**`swiss ui`**, the editor in the browser: every setting a form field, the
CV as a form, and the pages next to it, updated as you type. Here with the
grid shown. Prefer a text editor? Every document is a plain `.typ` file.

**Contents**

1. [How it works](#how-it-works)
2. [What is this?](#what-is-this)
3. [What you can make](#what-you-can-make)
4. [Quick start](#quick-start)
5. [Find your way](#find-your-way)
6. [Templates](#templates)
7. [The `swiss` command](#the-swiss-command)
8. [More](#more): every setting, building blocks, the design, the editors,
   installation, troubleshooting, contributing

---

## How it works

![How it works: swiss new cv in the terminal, the data.yaml with name, contact and experience, and the CV page it makes](docs/banner-how.png)

1. **Start:** `swiss new cv ~/Documents/cv` makes a folder with a
   filled-in starter: a text file to change, never an empty page. There
   are [14 templates](#what-you-can-make), from a letter to a thesis.
2. **Write:** change the name, the dates and the text in any text editor.
   A CV keeps its content in `data.yaml`, the other documents in
   `main.typ`. Prefer forms? `swiss ui` shows every setting as a field.
3. **Read:** `swiss watch --open` opens the PDF and updates it each time
   you save. The grid, the type and the spacing are done for you.

Install it once in about ten minutes: [Quick start](#quick-start). Then
look up what you need in the [documentation](https://lucio-orlando.github.io/typst-swiss/): the
[template pages](docs/README.md#templates) list every setting, and
[How do I …?](docs/how-to.md) answers everyday tasks, from "change the
colour" to "hand in a PDF/A".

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
| `invoice` | invoices | the letter's window envelope; items, VAT per rate, a discount, totals exact to the cent and rounded to 5 Rappen |
| `report` | reports, project papers | title page, contents, numbered chapters, figures, tables, footnotes, bibliography, appendix; for long documents a revision history, status, glossary, symbols, index, parts and landscape pages |
| `article` | papers for journals, conferences, courses | a title block instead of a title page, abstract and keywords, one or two columns, bibliography |
| `thesis` | Bachelor, Master, Matura thesis | everything in `report`, plus abstracts in several languages, notes in the margin, a declaration of originality |
| `summary` | exam summaries, cheat sheets | small type in 2–3 columns, as much as possible on few pages |
| `slides` | presentations | 16:9 or 4:3, section slides, agenda, page numbers, progress bar |
| `poster` | conference posters | A3 to A0, the A4 design scaled up |
| `onepager` | fact sheets, project summaries, flyers | big title, key figures in a sidebar, one page |
| `worksheet` | worksheets, exams | numbered exercises with points, a points table that adds itself up, a solution sheet from the same file |
| `minutes` | minutes of meetings | attendees, an agenda that lists itself, decisions and action items, all action items in one table at the end |
| `blank` (`swiss`) | anything else: programmes, invitations, price lists, notes | the design without a fixed structure; you arrange the page from [building blocks](docs/building-blocks.md) |

All of them can be in **English, German, French, Italian or Spanish**. Labels like
"Contents", "Page" or "Enclosures", dates and hyphenation follow the
language you set.

![CV and job application: the CV from one data file, with a side column, and the application with cover letter, contents, CV and references](docs/banner-cv.png)

**[CV and job application](docs/templates/cv.md):** the CV from one data
file, with a photo, one or two columns, anonymous for job portals; with
[`swiss apply "Company"`](docs/templates/dossier.md) the same data makes
the whole application in one PDF.

![Reports and theses: title pages, contents, chapter openings, figures and the index of a thesis and a report](docs/banner-long.png)

**[Reports](docs/templates/report.md) and [theses](docs/templates/thesis.md):**
title page, contents, numbered chapters, figures, sources and appendix;
glossary, abbreviations, symbols and index; parts, landscape pages,
two-sided printing and a PDF/A to hand in
([everything for long documents](docs/how-to.md#reports-and-theses)).

![Letters, invoices, meetings: a letter, an invoice with its Swiss QR-bill, and minutes with action items](docs/banner-business.png)

**[Letters](docs/templates/letter.md), [invoices](docs/templates/invoice.md)
and [minutes](docs/templates/minutes.md):** for Swiss window envelopes,
with VAT per rate, totals exact to the cent and the
[Swiss QR-bill](docs/templates/invoice.md#swiss-qr-bill); minutes with
decisions and a table of every action item.

Every template, page by page:

| CV | Report | | Letter | Summary |
|---|---|---|---|---|
| ![CV: name, profile and experience on the grid](docs/cv-1.png) | ![report: title page](docs/report-1.png) | ![report: chapters with their numbers in the margin column](docs/report-3.png) | ![letter for a right window envelope](docs/letter-1.png) | ![exam summary: dense columns on one page](docs/summary-1.png) |

| Thesis | | | Poster | One-pager | Worksheet |
|---|---|---|---|---|---|
| ![thesis: title page](docs/thesis-1.png) | ![thesis: a chapter opening](docs/thesis-11.png) | ![thesis: a figure across the margin column](docs/thesis-14.png) | ![A1 poster](docs/poster-1.png) | ![one-pager: key figures beside the text](docs/onepager-1.png) | ![worksheet with exercises and answer space](docs/worksheet-1.png) |

| Application dossier | | | Article | Minutes | Invoice |
|---|---|---|---|---|---|
| ![job application: the cover letter](docs/dossier-1.png) | ![job application: the contents page](docs/dossier-2.png) | ![job application: the CV](docs/dossier-3.png) | ![article: title block, abstract and two columns](docs/article-1.png) | ![minutes: head, agenda, decisions and action items](docs/minutes-1.png) | ![an invoice: items, VAT per rate and the total](docs/invoice-1.png) |

| Slides | | | | Your own layout |
|---|---|---|---|---|
| ![slides: title slide](docs/slides-1.png) | ![slides: a content slide](docs/slides-4.png) | ![slides: a table slide](docs/slides-6.png) | ![slides: one statement in large type](docs/slides-7.png) | ![free layout: a blank page on the grid](docs/blank-1.png) |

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
  repo      ~/projects/typst-swiss (swiss 0.11.0)
  typst     0.15.1
  fonts     Inter (~/projects/typst-swiss/fonts)
            Inter installed, plain typst finds it too
  package   @local/swiss:0.11.0 -> ~/projects/typst-swiss (development)
  releases  0.1.0 0.2.0 0.3.0 0.4.0 0.5.0 0.6.0 0.7.0 0.8.0 0.9.0 0.10.0 0.10.1 (new documents use 0.10.1)
  style     none (optional: swiss style)
  cli       ~/.local/bin/swiss
  editor    swiss edit (Python 3.9)
```

Each line is a check: the folders and versions are yours, and a line that
needs a fix says what to run.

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
lets you pick a template first. See [`swiss ui`](docs/cli.md#swiss-ui--editor-in-the-browser).

### 4. Next steps

- Read [How a document works](docs/basics.md) to understand the file you
  just edited (five minutes).
- Uncomment the options in the starter file: every template lists its
  most useful settings there as `// comments`.
- Look for what you want to do in [How do I …?](docs/how-to.md), and for
  every setting of your template in the [template reference](docs/README.md#templates).

---

## Find your way

Where to look, by what you want to do. On the
[documentation site](https://lucio-orlando.github.io/typst-swiss/), press
`/` to search every page.

| You want to … | Read |
|---|---|
| see everything it can do | [What it can do](docs/features.md): every feature, one line each |
| understand the file you write in | [How a document works](docs/basics.md): five minutes |
| do something specific: change the colour, add a photo, cite sources, make a German CV, hand in a PDF/A … | [How do I …?](docs/how-to.md) |
| know what you can change, and where | [Change a setting](docs/configure.md) |
| put a logo, your company or page numbers in the header or footer | [Header and footer](docs/header-footer.md) |
| write in German, French, Italian or Spanish | [Language and dates](docs/language.md) |
| set your colour, logo and language once for every new document | [House style](docs/house-style.md) |
| move a document to a newer release | [`swiss upgrade`](docs/cli.md#swiss-upgrade--move-a-document-to-a-newer-version) |
| find the right template, or every setting of one | [Templates](docs/README.md#templates) |
| fix an error | [Troubleshooting](docs/troubleshooting.md) |

A few things people do first:

```typst
#show: cv.with(data: data, accent: rgb("#0055a4"))        // another accent colour
#show: letter.with(…, tokens: (lang: "de", region: "ch")) // German, Swiss quotes «…»
#show: report.with(…, tokens: (size: (body: 10pt)))       // larger text
```

---

## Templates

All templates work the same way: `#show: name.with(settings)`, then the
content. Every setting is optional. Strings from parameters or YAML are
read as Typst markup (`*bold*`, `_accent_`, `#link(...)`), and files are
passed as `path("…")`.

| Template | For | Reference |
|---|---|---|
| `swiss` | free document, from scratch | [all settings](docs/templates/swiss.md) |
| `cv` | curriculum vitae | [all settings](docs/templates/cv.md) |
| `dossier` | job application | [all settings](docs/templates/dossier.md) |
| `report` | report, project paper | [all settings](docs/templates/report.md) |
| `thesis` | Bachelor, Master or Matura thesis | [all settings](docs/templates/thesis.md) |
| `article` | article, paper | [all settings](docs/templates/article.md) |
| `letter` | letter, Swiss format | [all settings](docs/templates/letter.md) |
| `invoice` | invoice, Swiss format | [all settings](docs/templates/invoice.md) |
| `summary` | exam summary | [all settings](docs/templates/summary.md) |
| `slides` | presentation, 16:9 or 4:3 | [all settings](docs/templates/slides.md) |
| `poster` | A3 to A0 | [all settings](docs/templates/poster.md) |
| `onepager` | fact sheet, project summary | [all settings](docs/templates/onepager.md) |
| `worksheet` | worksheet, exam | [all settings](docs/templates/worksheet.md) |
| `minutes` | minutes of a meeting | [all settings](docs/templates/minutes.md) |

## The `swiss` command

```text
swiss new [<template>] [<dir>]   start a document with the newest release (--dev: development)
swiss apply <company> [--cv ..]  job application dossier from your CV data (see dossier)
swiss edit [file|dir]            small editor with swiss completion, builds on save
swiss ui [dir|file]              editor in the browser with forms and a live preview
swiss build [file|dir] [args]    compile to PDF (default: main.typ)
swiss watch [file|dir] [args]    recompile on every change (--open shows the PDF)
swiss png [file|dir] [args]      export every page as PNG
swiss open [file|dir]            open the PDF (builds it first if it is missing or old)
swiss count [file|dir]           words, characters and reading time
swiss list                       available templates
swiss style [--accent ..]        your colour, logo and language for every new document
swiss upgrade [file|dir]         move a document to the newest release, page by page

swiss install [--no-bin]         link the repo as @local/swiss, install releases (+ CLI)
swiss uninstall                  remove the links again
swiss update                     git pull the library, install new releases
swiss fonts [install|uninstall|status]  copy Inter into your font folder for plain typst, or remove it; alone it shows whether plain typst finds Inter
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

Extra arguments go straight to Typst (`swiss build main.typ out.pdf --pages 1`).
Everything about the command and the two editors is in [the CLI reference](docs/cli.md).

---

## More

- [How a document works](docs/basics.md): the file you write in, writing text, values
- [How do I …?](docs/how-to.md): short answers for everyday tasks
- [What it can do](docs/features.md): every feature, one line each
- [Change a setting](docs/configure.md): what you can change, and where
- [Colour, type and spacing](docs/look.md), [Header and footer](docs/header-footer.md), [Language and dates](docs/language.md), [House style](docs/house-style.md)
- [Templates](docs/README.md#templates): which one you need, and every setting of each
- [Building blocks](docs/building-blocks.md): `span-row`, rules, callouts, key figures … for your own layouts
- [The design](docs/design.md): the rules every template follows, and why
- [The `swiss` command](docs/cli.md): every command, `swiss ui`, `swiss edit`, completion in other editors
- [Installation in detail](docs/install.md): updating, fonts, the Typst web app
- [Troubleshooting](docs/troubleshooting.md)
- [For contributors](docs/contributing.md): repo structure, adding a template, tests
- [Changelog](CHANGELOG.md): what changed in each release

---

## Licence

Code: MIT (see [`LICENSE`](LICENSE)). Inter: SIL Open Font License 1.1
(see [`fonts/OFL.txt`](fonts/OFL.txt)). Liberation Sans, for the payment
part of a QR-bill: GPL 2 with the font exception, by Red Hat (see
[`fonts/LICENSE-Liberation.txt`](fonts/LICENSE-Liberation.txt)).
