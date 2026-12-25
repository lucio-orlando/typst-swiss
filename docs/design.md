[typst-swiss](../README.md) › [Docs](README.md)

# The design

The **Swiss Style** (also International Typographic Style) comes from
Swiss graphic design of the 1950s and 60s: posters, signage and books
built on a strict grid, with one sans-serif typeface, flush-left text and
very few colours. It is calm, readable and easy to scan, which is exactly
what CVs, reports and slides need.

The library turns these ideas into rules every template follows:

- **Grid:** the page has 12 columns. Everything is placed in whole
  columns, never at arbitrary positions
  (`span-row((3, [Label]), (9, [Content]))`). In the text column of a
  report or thesis, which holds fewer columns, the cells move onto the
  page columns there: 3 + 9 becomes 2 + 6.
- **Baseline grid:** all vertical spacing is a multiple of one unit
  (4 mm), so lines of text sit at the same heights across the page. In the
  CV every baseline sits on this grid (or half-way, 2 mm, between entries):
  the large name and profile, the small contact labels and the photo are
  fitted to it, and a test checks every line.
- **Type:** one typeface ([Inter](https://rsms.me/inter/)), Regular and
  Bold only, four sizes. Emphasis uses the accent colour (or bold)
  instead of italics; in bibliographies, titles stay upright and plain. Code and equations are the
  only exceptions: they need a monospace and a maths font.
- **Setting:** flush left, ragged right, never centred, never justified.
- **Captions:** "Figure 1" in bold, the text in grey, in the small size; in
  reports and theses they stand in the margin column.
- **Colour:** black and grey, plus a single accent colour (red by default).
  Code follows the same rule: comments grey, keywords bold, strings and
  numbers in the accent colour, everything else black.
- **Margins:** deliberately asymmetric, wider on the left.
- **Lines:** three weights only, hair (grey), regular and heavy. A heavy
  rule in the accent colour opens every document, above its title (the
  letter's is a short bar over columns 1–3); black heavy rules divide, under
  a head or between parts.
- **Header and footer:** three slots on the grid (left: columns 1–6, or
  the margin column in reports and theses; middle: the rest; right: the
  last two), in the small size and grey, the title and page number
  bold, set off from the text by a hair rule. Every slot hangs from the
  same line; a logo is one unit tall, its top on the cap height of the text
  beside it. The right slot is set flush with the outer edge, everything
  else flush left.

**One exception: the payment part of the QR-bill.** A Swiss QR-bill is a
standard of the banks (SIX), and the standard wins: its measures are in
millimetres, not on the grid; its font is Liberation Sans (Arial,
Helvetica and Frutiger are the others it allows), in sizes from 6 to
11 pt, black only; its lines and corner marks are its own. The exception
ends at the edge of the payment part, 210 × 105 mm at the bottom of the
page: the invoice above it, and the note "Separate before paying in", keep
every rule. See [the invoice](templates/invoice.md#swiss-qr-bill).

Every template checks its tokens against these rules: more or fewer than
four sizes, sizes that do not grow, equal left and right margins, a grid other than 12
columns or an unknown option stop the build with a message that says what
to change. To break a rule on purpose, add `strict: false` to the tokens.

## Change it

Colour, type sizes, margins, font and language are *tokens*: values every
template reads. How to change them, and the list of all tokens, is in
[Colour, type and spacing](look.md).
