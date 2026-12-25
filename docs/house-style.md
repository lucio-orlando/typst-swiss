[typst-swiss](../README.md) › [Docs](README.md)

# House style: one look for all your documents

<!-- search: one look, same look, all documents, brand, branding, corporate design, company colours, default colour, default logo, swiss style, corporate identity -->

Set your colour, logo and language once, and every document you start
from then on (`swiss new`, `swiss apply`, or a new document in `swiss ui`)
uses them:

```sh
swiss style --accent "#007a5e" --logo ~/logo.svg --lang de --region ch
```

`swiss style` alone shows the current style. All options:
[`swiss style`](cli.md#swiss-style--your-house-style).

## What a new document gets

Its `main.typ` begins with

```typst
#import "@local/swiss:0.10.0": *
#import "@local/house-style:1.0.0": house

#show: letter.with(
  tokens: house, // your house style (swiss style)
```

The colour and the language apply at once, and the logo appears in the
template's own place (the letterhead, the title page, the title slide)
and wherever you write `logo` in a [header or footer](header-footer.md).

## Change it

Run `swiss style` again with new values, or `swiss style --edit` for any
other [token](look.md#all-tokens) (sizes, margins, font). The documents
that use the style follow at their next build. `swiss style --no-logo`
takes the logo out. `swiss style --remove` deletes the style: documents
that import it then no longer build until you take out its two lines, and
`swiss new --no-style` starts a document without it.

To change it in one document only, add to it there:
`tokens: merge(house, (size: (body: 10pt)))`. `merge` keeps what the house
style sets in the same group; a `+` would drop its other sizes.

## In a document you started earlier

Add the two lines above: the `#import` of `house` and `tokens: house` in
the `#show:` line.

## Without the command

The same works with a file of your own, which can
also sit next to your documents in a shared folder:

```typst
// house-style.typ, next to logo.svg
#import "@local/swiss:0.10.0": make-tokens
#let house = make-tokens(accent: rgb("#007a5e"), logo: path("logo.svg"))

// main.typ
#import "@local/swiss:0.10.0": *
#import "../house-style.typ": house
#show: letter.with(tokens: house, …)
```

`path(..)` is read from the folder of `house-style.typ`. Typst only reads
files inside the project folder, though: build with `--root` set to a
folder that holds both, e.g. `swiss build --root ..`.
