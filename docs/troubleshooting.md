[typst-swiss](../README.md) › [Docs](README.md)

# Troubleshooting

Start with `swiss doctor`: it checks Typst, the fonts, the library and the
command, and says what to do for each problem. The most common messages
and their fixes follow; search (`/`) finds them by their wording.

## Installing

### `swiss: command not found`

`~/.local/bin` is not on your `PATH`. Run
`~/projects/typst-swiss/bin/swiss install` again: it prints the line to
add to `~/.zshrc` or `~/.bashrc`. Then open a new terminal.

### `package not found (searched for @local/swiss:0.10.0)`

The library is not installed for Typst, or not in the version your
document names in its first line. Run `swiss install`, then
`swiss doctor`: it lists the installed versions. Either install them, or
change the version in the import line to one that is installed (see
[Updates and versions](how-to.md#updates-and-versions)).

### `package manifest contains mismatched version`

A package folder holds another version than its name says, usually an old
link to the repo. `swiss install` replaces it.

## Building

### `cv: pass the photo as path("photo.jpg") …`

Files given to a template are written as `path("photo.jpg")`, not
`"photo.jpg"`: a plain string would be looked up inside the library (see
[Values you will see in settings](basics.md#values-you-will-see-in-settings)).

### `file not found (searched at …/photo.jpg)`

The file is not where the path says. Paths are relative to the `.typ` file
in which `path(..)` is written; check the spelling, including upper and
lower case.

### ``label `<example.ch>` does not exist in the document``

An e-mail address in your text: in markup, `@` starts a reference. Write
`name\@example.com`. A value that is only an address (like the CV contact
`Email: max@example.ch`) works as it is.

### `tokens: sizes must grow …` and other `tokens:` messages

A design value breaks one of the [design rules](design.md): sizes that do
not grow from small to display, equal left and right margins, a misspelt
token (`there is no token "accnet"; did you mean "accent"?`). The message
says what to change. To break the rule on purpose, add
`strict: false` to the tokens.

### `path "../house-style.typ" would escape the project root`

Typst only reads files inside the folder of the document. A house-style
file one folder up needs `swiss build --root ..` (or `swiss watch --root
..`). Simpler: `swiss style`, which works from every folder. See
[One look for all your documents](house-style.md).

### `report: header has no slot "…"`

`header:` and `footer:` take the slots `left`, `middle`, `right` and
`first`: `header: (left: logo, right: [Text])`. See
[Header and footer](header-footer.md).

### `letter: pass the logo as path("logo.svg") or image(..), not as a string`

Write the logo as `logo: path("logo.svg")`, like the photo of the CV: a
plain `"logo.svg"` would be looked up inside the library, not next to your
document.

### `dossier: the page count of "…" is unknown`

Typst cannot count the pages of a PDF itself. Build an application with
`swiss build` (or `watch`, `ui`, `edit`), which counts them, or give the
number in the document list: `pages: 2`.

### `report: 3 todos are left, on pages 4, 9 of the PDF`

The document is final (`status: "final"`, or `todos: "error"`), and a
`#todo[..]` is still in it, on the pages named. Finish them and delete the
todos, or set `status: "review"` to see them in the margin while you work.
[Status, draft and version](templates/report.md#status-draft-and-version).

### `report: a document with status: "final" has no draft aids`

`status: "final"` and `draft: true` together: a final document has no line
numbers or visible todos. Leave out `draft: true`, or set
`status: "review"` while the document is still being read.

### `term: "Gird" is not in the glossary`

`#term("..")` names a term that `glossary:` does not have, often a typo or
another capitalisation: the key must match exactly. Add the term to
`glossary: ("Grid": [..])` or correct the spelling.
[Glossary](how-to.md#define-terms-in-a-glossary).

### `thesis: binding-offset needs two-sided: true`

A binding offset adds to the inner margin, which only a two-sided document
has. Add `two-sided: true`, or in a one-sided document widen the left
margin: `tokens: (margin: (left: 30mm))`.

### `unexpected argument` or `unknown variable`

A setting name is misspelt, or belongs to another template. Each template
page lists its settings; `swiss edit` and `swiss ui` only offer the ones
that exist.

## The PDF

### The PDF does not update

Is `swiss watch` still running? Errors appear in that terminal; the PDF
keeps the last good version until the error is fixed. `swiss edit` marks
errors in the margin, `swiss ui` underlines them in the text.

### The fonts look different from the screenshots

You probably called `typst` directly, without the bundled fonts. Use
`swiss build`, or run `swiss fonts install` once so plain `typst` finds
Inter too (see [Fonts](install.md#fonts)).

### The application PDF is too large for the job portal

`swiss build` names the largest documents. Scan at 150–200 dpi in
greyscale, or compress the scans, before adding them (see
[Before you send it](templates/dossier.md#before-you-send-it)).

### A document changed its look after an update

It imports the development version. Move it to a release with
`swiss upgrade` (the newest) or `swiss upgrade --to 0.2.0`; the comparison
shows what the change does to each page.
