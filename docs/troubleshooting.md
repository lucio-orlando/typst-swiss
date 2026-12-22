[typst-swiss](../README.md) › [Docs](README.md)

# Troubleshooting

**`swiss: command not found`**
`~/.local/bin` is not on your `PATH`. Run
`~/projects/typst-swiss/bin/swiss install` again: it prints the line to
add to `~/.zshrc` or `~/.bashrc`. Then open a new terminal.

**`error: package not found (searched for @local/swiss:0.1.0)`**
The library is not installed for Typst, or the version in the import line
does not match. Run `swiss install`, then `swiss doctor`, and compare the
version it shows with your import line.

**`cv: pass the photo as path("photo.jpg") …`**
Files given to a template must be written as `path("photo.jpg")`, not
`"photo.jpg"` (see [Settings](../README.md#settings-values-you-will-see)).

**`error: file not found (searched at …/photo.jpg)`**
The file is not where the path says. Paths are relative to the `.typ`
file in which `path(..)` is written.

**``error: label `<example.ch>` does not exist in the document``**
An e-mail address in your text: in markup, `@` starts a reference. Write
`name\@example.com`. A value that is only an address (like the CV
contact `Email: max@example.ch`) works as it is.

**The PDF does not update.** Is `swiss watch` still running? Typst errors
appear in that terminal; the PDF keeps the last good version until the
error is fixed. `swiss edit` marks errors in the margin.

**The fonts look different from the screenshots.** You probably called
`typst` directly without the bundled fonts. Use `swiss build`, or see
[Fonts](install.md#fonts).

**Something else.** `swiss doctor` checks Typst, the fonts, the package
link and the CLI, and says what to do for each problem.
