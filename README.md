# typst-swiss

A Typst library and templates for documents in the **Swiss Style**
(International Typographic Style): a 12-column grid, a baseline grid, one
sans-serif typeface, flush-left ragged-right text, black and grey plus a
single accent colour.

This repo contains **no personal content**. Your documents live in their
own folders or repos and import the library:

```typst
#import "@local/swiss:0.1.0": *
```

| CV (`cv`) | Report (`report`) | | Letter (`letter`) | Summary (`summary`) |
|---|---|---|---|---|
| ![cv](docs/cv-1.png) | ![report](docs/report-1.png) | ![report](docs/report-3.png) | ![letter](docs/letter-1.png) | ![summary](docs/summary-1.png) |

| Thesis (`thesis`) | | | Poster (`poster`) | One-pager (`onepager`) | Worksheet (`worksheet`) |
|---|---|---|---|---|---|
| ![thesis](docs/thesis-1.png) | ![thesis](docs/thesis-5.png) | ![thesis](docs/thesis-7.png) | ![poster](docs/poster-1.png) | ![onepager](docs/onepager-1.png) | ![worksheet](docs/worksheet-1.png) |

| Slides (`slides`) | | | | Free document (`swiss`) |
|---|---|---|---|---|
| ![slides](docs/slides-1.png) | ![slides](docs/slides-4.png) | ![slides](docs/slides-6.png) | ![slides](docs/slides-7.png) | ![blank](docs/blank-1.png) |

All examples use fictional data (Max Muster, Lorem Ipsum). The PDFs are in
[`examples/`](examples).

---

## Installation

Requirements: [Typst](https://typst.app) **0.15** or newer
(`brew install typst`) and bash (macOS or Linux).

```sh
git clone <repo-url> ~/projects/typst-swiss
~/projects/typst-swiss/bin/swiss install
```

`swiss install` does two things:

1. It **symlinks** the repo into Typst's local package directory:
   - macOS: `~/Library/Application Support/typst/packages/local/swiss/0.1.0`
   - Linux: `${XDG_DATA_HOME:-~/.local/share}/typst/packages/local/swiss/0.1.0`
   - If `TYPST_PACKAGE_PATH` is set, that path is used instead.
2. It links the CLI to `~/.local/bin/swiss` (skip with
   `swiss install --no-bin`). If `~/.local/bin` is not on your `PATH`, the
   script tells you what to add to your shell profile.

Check with `swiss doctor`. Remove with `swiss uninstall`.

### Updating

```sh
git -C ~/projects/typst-swiss pull
```

Because the package is a symlink, the update takes effect in every project
immediately. If an update raises the version in `typst.toml` (e.g. to
`0.2.0`), run `swiss install` once and bump the import in your documents.
The old link (`…/swiss/0.1.0`) stays in place and also points to the repo,
i.e. to the new code. To freeze a document on an old release, copy a
checkout of that tag into the package directory instead.

### Fonts

Inter (Regular, Bold, plus Italic for bibliographies) ships in
[`fonts/`](fonts) together with its [OFL licence](fonts/OFL.txt).
`swiss build` / `swiss watch` pass `--font-path` automatically. When calling
`typst` directly, add `--font-path ~/projects/typst-swiss/fonts`, set
`TYPST_FONT_PATHS`, or install Inter system-wide. Without Inter the library
falls back to Helvetica Neue → Helvetica → Arial.

---

## CLI `swiss`

```text
swiss new [<template>] [<dir>]   start a document (asks when arguments are missing)
swiss edit [file|dir]            small editor with swiss completion, builds on save
swiss build [file|dir] [args]    compile to PDF (default: main.typ)
swiss watch [file|dir] [args]    recompile on every change (--open shows the PDF)
swiss png [file|dir] [args]      export every page as PNG
swiss open [file|dir]            open the PDF (builds it first if it is missing or old)
swiss list                       available templates

swiss install [--no-bin]         link the repo as @local/swiss (+ CLI into ~/.local/bin)
swiss uninstall                  remove the links again
swiss update                     git pull the library, relink if the version changed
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

### `swiss edit` — editor with completion

A small terminal editor in the spirit of nano, made for these documents:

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
settings (`tinymist.fontPaths`: the repo's `fonts/` folder) to get the same
output as `swiss build`.

### Tests

```sh
tests/cli.sh                                                # every command, in a temporary HOME
python3 -m unittest discover -s tests -p 'editor_test.py'   # completion + typing into the editor
```

CI runs both, `shellcheck` and a build of all examples on Linux and macOS
for every push.

---

## Design rules and tokens

All design decisions live in [`src/tokens.typ`](src/tokens.typ):

| Token | Default | Meaning |
|---|---|---|
| `unit` | `4mm` | base unit u; all vertical spacing is a multiple of it |
| `paper` | `"a4"` | paper size |
| `margin` | `(left: 24mm, right: 12mm, top: 16mm, bottom: 24mm)` | asymmetric margins (6u / 3u / 4u / 6u) |
| `columns` | `12` | grid columns |
| `gutter` | `4mm` | column gutter |
| `font` | `("Inter", "Helvetica Neue", "Helvetica", "Arial")` | one sans-serif, with fallbacks |
| `mono` | `("DejaVu Sans Mono",)` | code (built into Typst) |
| `math` | `("New Computer Modern Math",)` | equations (built into Typst) |
| `cap` | `0.727` | cap height of the font in em (for the baseline grid) |
| `size` | `(small: 7.5pt, body: 9pt, large: 13pt, display: 28pt)` | the four type sizes |
| `pitch` | `(small: 0.875, body: 1, large: 1.5, display: 2.75)` | line pitch per size, in u |
| `ink` / `gray` / `rule` / `tint` | `#111111` / `#6e6e6e` / `#c4c4c4` / `#f2f2f2` | text, secondary text, rules, fills |
| `accent` | `#e2001a` (red) | the one accent colour |
| `lang` / `region` | `"en"` / `none` | language: hyphenation, quotes, generated labels (`en`, `de`, `fr`, `it`) |
| `hyphenate` | `true` | hyphenation in ragged-right text |

Rules the library enforces:

- **Grid:** placement is expressed in columns, never in lengths
  (`span-row((3, [Label]), (9, [Content]))`).
- **Baseline grid:** text hangs from its cap height (`top-edge:
  "cap-height"`); line spacing is `pitch × unit`, so baselines fall on
  multiples of u.
- **Type:** Regular and Bold only, at most four sizes. `_emphasis_` is set
  in the accent colour instead of italics. Italics only appear in
  bibliographies, where citation styles require them.
- **Setting:** flush left, ragged right, never centred, never justified.

### Overriding tokens per document

Every template accepts `tokens:` (deep-merged over the defaults, so you
only list what changes) and `accent:` as a shortcut:

```typst
#show: report.with(
  title: "…",
  accent: rgb("#0055a4"),
  tokens: (
    size: (body: 9.5pt),            // the other sizes stay
    font: ("Helvetica Neue",),
    margin: (left: 30mm),           // top/right/bottom stay
    lang: "de", region: "ch",       // Swiss German labels and «quotes»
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

---

## Templates

All templates work as a show rule (`#show: xyz.with(...)`, followed by the
content). Strings from YAML or parameters are read as Typst markup
(`*bold*`, `_accent_`, `#link(...)`).

**Paths** (photo, logo, bibliography) must always be passed as
`path("…")` from your own document, not as plain strings: a string would
be resolved *inside the package*, `path()` relative to the file it is
written in.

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

Labels in columns 1–3, content in 4–12. One or more pages; from two pages
on, a footer with name and page number appears.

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
| `sidebar-columns` | `4` | width of the narrow column in grid columns |
| `label-columns` | `auto` | grid columns for dates and labels: 3, or 2 next to a sidebar; 2 suits short dates |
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
column 1 = 24 mm). The letter body runs in columns 1–9.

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

For your own layouts or additions inside documents. All of them read the
tokens of the surrounding template.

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
| `grid-overlay()` | column and baseline grid overlay |
| `make-tokens(..)`, `merge(a, b)`, `scale-tokens(t, k)`, `defaults`, `theme` | tokens |
| `format-date(t, datetime)` | localised date |

---

## Repo structure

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
├── docs/                 README screenshots (swiss examples)
├── fonts/                Inter + OFL licence
├── bin/swiss             CLI
├── bin/swiss_edit.py     swiss edit (terminal editor)
├── tests/                CLI and editor tests
└── .github/workflows/    CI: shellcheck, tests, example builds
```

The examples import the library relatively (`../../lib.typ`) so they build
without installation; `swiss examples` handles this with `--root`. Your own
documents always use `@local/swiss:<version>`.

## Licence

Code: MIT (see [`LICENSE`](LICENSE)). Inter: SIL Open Font License 1.1
(see [`fonts/OFL.txt`](fonts/OFL.txt)).
