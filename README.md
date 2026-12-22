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
6. [Templates](#templates)
7. [The `swiss` command](#the-swiss-command)
8. [More](#more): every setting, building blocks, the design, the editors,
   installation, troubleshooting, contributing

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
| `blank` (`swiss`) | anything else: programmes, invitations, price lists, notes | the design without a fixed structure; you arrange the page from [building blocks](docs/building-blocks.md) |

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
  package   @local/swiss:0.2.0 -> ~/projects/typst-swiss (development)
  releases  0.1.0 (new documents use 0.1.0)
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
lets you pick a template first. See [`swiss ui`](docs/cli.md#swiss-ui--editor-in-the-browser).

### 4. Next steps

- Read [How a document works](#how-a-document-works) to understand the
  file you just edited (five minutes).
- Uncomment the options in the starter file: every template lists its
  most useful settings there as `// comments`.
- Look up a template in the [template reference](docs/README.md#templates) for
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
`data.yaml`. See [`cv`](docs/templates/cv.md).

**Something no template covers**

```sh
swiss new blank ~/Documents/programme
```

This gives you the page, fonts and headings without a fixed structure. You
arrange the content with [building blocks](docs/building-blocks.md) such as
`span-row((8, [text]), (4, [note]))`: 8 grid columns for the text, 4 for
the note. Add `show-grid: true` to see the columns while you work. See
[`swiss`](docs/templates/swiss.md).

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
[Overriding tokens](docs/design.md#overriding-tokens-per-document).

**A PDF for archiving or submission** (PDF/A, often required for theses):

```sh
swiss build --pdf-standard a-2b
```

**Images of the pages** (e.g. for a website): `swiss png --ppi 200`.

**The solution sheet of a worksheet**:
`swiss build main.typ solutions.pdf --input solutions=true`.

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
| `letter` | letter, Swiss format | [all settings](docs/templates/letter.md) |
| `summary` | exam summary | [all settings](docs/templates/summary.md) |
| `slides` | presentation, 16:9 or 4:3 | [all settings](docs/templates/slides.md) |
| `poster` | A3 to A0 | [all settings](docs/templates/poster.md) |
| `onepager` | fact sheet, project summary | [all settings](docs/templates/onepager.md) |
| `worksheet` | worksheet, exam | [all settings](docs/templates/worksheet.md) |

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
swiss list                       available templates

swiss install [--no-bin]         link the repo as @local/swiss, install releases (+ CLI)
swiss uninstall                  remove the links again
swiss update                     git pull the library, install new releases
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

Extra arguments go straight to Typst (`swiss build main.typ out.pdf --pages 1`).
Everything about the command and the two editors is in [the CLI reference](docs/cli.md).

---

## More

- [Templates](docs/README.md#templates): every setting of every template
- [Building blocks](docs/building-blocks.md): `span-row`, rules, callouts, key figures … for your own layouts
- [The design](docs/design.md): the rules, the tokens, and how to change them for all your documents
- [The `swiss` command](docs/cli.md): every command, `swiss ui`, `swiss edit`, completion in other editors
- [Installation in detail](docs/install.md): updating, fonts, the Typst web app
- [Troubleshooting](docs/troubleshooting.md)
- [For contributors](docs/contributing.md): repo structure, adding a template, tests
- [Changelog](CHANGELOG.md): what changed in each release

---

## Licence

Code: MIT (see [`LICENSE`](LICENSE)). Inter: SIL Open Font License 1.1
(see [`fonts/OFL.txt`](fonts/OFL.txt)).
