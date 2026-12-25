[typst-swiss](../README.md) › [Docs](README.md)

# How a document works

Five minutes to understand the file you write in. After that, the rest of
the documentation reads easily.

## The three parts of main.typ

Every document is a folder with a `main.typ` file (and sometimes a few
more, like `data.yaml` for the CV or a photo). A `main.typ` has three
parts:

```typst
#import "@local/swiss:0.10.0": *        // 1. load the library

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

## Writing text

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

## Values you will see in settings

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

## The version in the import line

`@local/swiss:0.10.0` names the version of typst-swiss the document uses.
That version never changes, so the document keeps its look when the
library moves on. To use a newer one, run `swiss upgrade` in the
document's folder: it changes the number, builds the PDF before and after,
and shows the pages that look different (see
[Updates and versions](how-to.md#updates-and-versions)).

## When something is wrong

A typo or a wrong value stops the build with a message that names the file,
the line and what to change, for example
``cv: pass the photo as path("photo.jpg")``. The PDF keeps the last good
version until it is fixed. `swiss watch` prints the message in the
terminal, `swiss ui` shows it under the text and underlines the line, and
`swiss edit` marks it in the margin. More in
[Troubleshooting](troubleshooting.md).

## Where to go from here

- [How do I …?](how-to.md): short answers for everyday tasks.
- [Change a setting](configure.md): what you can change, and where.
- [What it can do](features.md): every feature, one line each.
- [Templates](README.md): every setting of every template.
