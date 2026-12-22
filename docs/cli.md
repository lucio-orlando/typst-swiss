[typst-swiss](../README.md) › [Docs](README.md)

# The `swiss` command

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
swiss style [--accent ..]        your colour, logo and language for every new document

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

`swiss new` copies the scaffold from [`scaffolds/`](../scaffolds), pins the
import to the current version, and checks everything before it writes: it
refuses unknown templates (with a "did you mean"), non-empty folders, files
in the way and folders inside the library repo. Typos in commands get a
suggestion too, and every command checks for Typst 0.15 or newer.

## `swiss style` — your house style

Your colour, logo and language, set once for every new document:

```sh
swiss style --accent "#007a5e" --logo ~/logo.svg --lang de --region ch
swiss style                      # show it
swiss style --edit               # any other token: sizes, margins, font …
swiss style --no-logo            # take the logo out again
swiss style --remove             # delete it
```

`swiss new` and `swiss apply` then add two lines to the new `main.typ`:

```typst
#import "@local/house-style:1.0.0": house
#show: letter.with(
  tokens: house, // your house style (swiss style)
```

The logo goes wherever the template has a place for it (letterhead, title
page, title slide) and into any header or footer slot as `logo`. Change the
style later, and every document that uses it follows at the next build.
`swiss new --no-style` starts one without it; `tokens: house + (size:
(body: 10pt))` adds to it in one document.

The style is a small Typst package next to the library
(`@local/house-style:1.0.0`, in the folder `swiss help style` shows), so
documents anywhere on your computer find it, and its logo with it. Each
change is checked against the templates first: a value they would refuse
changes nothing and says why. `swiss uninstall` leaves the style alone;
after `swiss style --remove`, documents that import it no longer build
until you take out the two lines.

## Tab completion

Add one line to your shell profile:

```sh
eval "$(swiss completions zsh)"     # ~/.zshrc
eval "$(swiss completions bash)"    # ~/.bashrc
```

Tab then completes commands, template names after `swiss new`, `.typ`
files and folders, and common Typst flags (`--open`, `--pages`, `--input`,
`--pdf-standard`, …).

## `swiss ui` — editor in the browser

```sh
swiss ui                 # the document in the current folder
swiss ui ~/Documents/cv  # or any document folder
swiss ui ~/Documents/new # a new folder: choose a template first
```

![swiss ui with a report: settings on the left, the text with coloured headings in the middle, the title page on the right](screens/swiss-ui-text.jpg)

The CV form with the grid shown is at the [top of the README](../README.md).

- **Settings** (left): every setting of the template in plain words,
  grouped into Content, Look, Page & layout, Structure and Advanced, with
  a search field. Few choices are buttons, longer lists a menu, on/off a
  switch; dates have a date picker, the accent colour has swatches and a
  picker, and the language is one click. Files like a photo or logo have a
  "Choose…" button or can be dropped on the field (the file is copied into
  the document folder). Header and footer are three fields (left, middle,
  right) with buttons that insert the logo, the page number, the chapter,
  the title or the date, a switch for the first page, and "Empty" to leave
  a slot blank. A red mark shows what is set in the file; "Reset"
  goes back to the default. **Design** edits the [tokens](configure.md#all-tokens) as a
  form: the four type sizes, base unit, gutter, margins, grey, rule
  weights (Light, Regular, Strong or your own), hyphenation, figures,
  emphasis, links and the list marker. Values that break the rules
  (sizes that do not grow, equal left and right margins) are not saved
  and say why.
- **Text** (middle): the content, coloured as you type (headings, bold,
  accent, functions, comments), with buttons for headings, bold, accent,
  lists, links, images, footnotes and page breaks, and an "Insert" menu
  with a search over all [building blocks](building-blocks.md). Drop or paste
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

## `swiss edit` — editor with completion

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

## Autocomplete in other editors

For VS Code, Zed, Neovim, Helix and others, use the Typst language server [Tinymist](https://github.com/Myriad-Dreamin/tinymist)
(extensions for VS Code, Zed, Neovim, Helix and others). It reads the
installed `@local/swiss` package, so typing `#show: thesis.with(` suggests its
parameters and shows the documentation comments. Add the fonts in its
settings (`tinymist.fontPaths`: the repo's `fonts/` folder), or run
`swiss fonts install`, to get the same output as `swiss build`.
