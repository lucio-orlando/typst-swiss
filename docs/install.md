[typst-swiss](../README.md) › [Docs](README.md)

# Installation in detail

Requirements: [Typst](https://typst.app) **0.15** or newer, bash (macOS or
Linux), and for `swiss edit` and `swiss ui` Python 3.9 or newer (macOS
ships it; no packages to install).

`swiss install` does three things, in Typst's local package directory
(macOS: `~/Library/Application Support/typst/packages/local/swiss/`, Linux:
`${XDG_DATA_HOME:-~/.local/share}/typst/packages/local/swiss/`, or
`TYPST_PACKAGE_PATH` if it is set):

1. It installs every **release** (a git tag such as `v0.10.0`) as a frozen
   copy in `0.10.0/`. A document that imports `@local/swiss:0.10.0` keeps
   exactly that look, whatever changes in the repo later.
2. It **symlinks** the repo itself as the **development version**, the one
   in `typst.toml` (for example `0.10.0/`). Changes in the repo show up in
   every document that imports it at once.
3. It links the CLI to `~/.local/bin/swiss` (skip with
   `swiss install --no-bin`). If `~/.local/bin` is not on your `PATH`, it
   tells you what to add to your shell profile.

`swiss new`, `swiss apply` and `swiss ui` start new documents on the newest
release, with that release's own starter files. Pass `--dev` (or set
`SWISS_DEV=1`) to start one on the development version instead.

Running it again is safe. `swiss uninstall` removes the links (only if
they point to this repo) and the installed releases.

## Updating

```sh
swiss update
```

This pulls the library and its release tags, and installs new releases.
Your documents keep the version in their import line: a CV made with
`0.1.0` stays as it is. To move a document to a newer release, run
`swiss upgrade` in its folder: it changes the import line and shows which
pages look different (`--check` first, to only look). The changes between
releases are in the [changelog](../CHANGELOG.md).

## Fonts

Inter (Regular and Bold) ships in [`fonts/`](../fonts) with its
[OFL licence](../fonts/OFL.txt), and so does Liberation Sans, the font of
the payment part of a [QR-bill](templates/invoice.md#swiss-qr-bill), with
[its licence](../fonts/LICENSE-Liberation.txt) (GPL 2 with the font
exception: a PDF that embeds it stays yours). `swiss build`, `watch`, `png`, `edit` and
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

## The Typst web app

The web editor at typst.app cannot see `@local` packages. Upload
`lib.typ`, the `src/` folder and the fonts into your project there and
import `#import "lib.typ": *` instead.
