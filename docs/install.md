[typst-swiss](../README.md) › [Docs](README.md)

# Installation in detail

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

## Updating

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

## Fonts

Inter (Regular and Bold) ships in [`fonts/`](../fonts) with its
[OFL licence](../fonts/OFL.txt). `swiss build`, `watch`, `png`, `edit` and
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
