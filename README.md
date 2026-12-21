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
swiss install [--no-bin]     link the repo as @local/swiss (+ CLI into ~/.local/bin)
swiss uninstall              remove the links again
swiss new <template> <dir>   start a new document from a template
swiss build [file] [args]    compile to PDF (default: main.typ)
swiss watch [file] [args]    recompile on every change
swiss png [file] [args]      export every page as PNG
swiss list                   available templates
swiss examples               rebuild examples/ and the docs/ screenshots
swiss doctor                 check paths and installation
swiss help
```

Extra arguments are passed straight to Typst, e.g.
`swiss build main.typ out.pdf --pages 1` or `swiss png --ppi 300`.

```sh
swiss new cv ~/Documents/cv
cd ~/Documents/cv
swiss watch          # main.pdf updates on every save
```

`swiss new` copies the scaffold from [`scaffolds/`](scaffolds), pins the
import to the current version and refuses to write into non-empty folders
or into the library repo itself.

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
| `lang` / `region` | `"en"` / `none` | language: hyphenation, quotes, generated labels (`en`, `de`, `fr`) |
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

---

## Templates

All templates work as a show rule (`#show: xyz.with(...)`, followed by the
content). Strings from YAML or parameters are read as Typst markup
(`*bold*`, `_accent_`, `#link(...)`).

**Paths** (photo, logo, bibliography) must always be passed as
`path("…")` from your own document, not as plain strings: a string would
be resolved *inside the package*, `path()` relative to the file it is
written in.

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

| Parameter | Default | |
|---|---|---|
| `data` | `(:)` | dictionary, usually `yaml("data.yaml")` |
| `photo` | `none` | `path("photo.jpg")`, `image(..)` or bytes; 4:5 aspect ratio, columns 1–3 |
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

### `report` — report, thesis, project paper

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
| `title-page` | `true` | |
| `toc`, `toc-depth` | `true`, `2` | table of contents |
| `figures-list`, `tables-list` | `false` | list of figures / tables |
| `numbering` | `"1.1"` | heading numbering |
| `bibliography` | `none` | `path("refs.bib")` (BibTeX or Hayagriva YAML) or `bibliography(..)` |
| `citation-style` | `"ieee"` | any Typst style (`"apa"`, `"chicago-author-date"`, `"mla"`, `"harvard-cite-them-right"`, …) or `path("style.csl")` |
| `appendix` | `none` | content after the bibliography, numbered A, A.1, … |
| `hang` | `4` | width of the margin column in grid columns |
| `chapter-pagebreak` | `false` | start every chapter on a new page |

The appendix can also be switched on manually: `#show: appendix` anywhere
in the document.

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
| `signer` | `auto` | name below the closing (default: `sender.name`) |
| `enclosures` | `()` | enclosures |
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
| `tokens`, `accent` | | merged over the compact defaults |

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
| `type-size("large")[..]` | text in one of the four token sizes |
| `muted[..]`, `accent[..]`, `marker()`, `tag-line(("a", "b"))` | small highlights |
| `vu(2)` | vertical space of 2u |
| `cv-section`, `cv-entry` | CV sections by hand |
| `appendix` | `#show: appendix` |
| `grid-overlay()` | column and baseline grid overlay |
| `make-tokens(..)`, `merge(a, b)`, `defaults`, `theme` | tokens |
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
│   ├── i18n.typ          labels and date format (en/de/fr)
│   └── templates/        cv, report, letter, summary
├── scaffolds/            starter files per template (for swiss new)
├── examples/             examples with fictional data + rendered PDFs
├── docs/                 README screenshots (swiss examples)
├── fonts/                Inter + OFL licence
└── bin/swiss             CLI
```

The examples import the library relatively (`../../lib.typ`) so they build
without installation; `swiss examples` handles this with `--root`. Your own
documents always use `@local/swiss:<version>`.

## Licence

Code: MIT (see [`LICENSE`](LICENSE)). Inter: SIL Open Font License 1.1
(see [`fonts/OFL.txt`](fonts/OFL.txt)).
