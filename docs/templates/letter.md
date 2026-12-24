[typst-swiss](../../README.md) › [Docs](../README.md) › Templates

# `letter` — letter, Swiss format

A letter that fits a Swiss window envelope: your name and contact details
at the top, the recipient in the window, then place and date, subject,
text, closing and signature where they belong.

**Layout.** For C5/C6 window envelopes following SN 010 130. The address snaps to the
grid column that lies inside the window (right: column 7 ≈ 113 mm, left:
column 1 = 24 mm). Your name sits under a short accent bar at the top; your
address and contact details stand beside the window, level with the return
address. The letter body runs in columns 1–9.

| Right window | Page 2: the follow-up header |
|---|---|
| ![a letter for a right window envelope](../letter-1.png) | ![the second page, with recipient, date and page number in its header](../letter-2.png) |

- **Start one:** `swiss new letter ~/Documents/letter`, then `swiss watch --open` in that folder.
- **Settings:** all optional, listed under [Settings](#settings). Colour, type sizes and
  language work the same in every template: [Colour, type and spacing](../look.md) and [Language and dates](../language.md).
- **Everyday tasks:** [How do I …?](../how-to.md#letters)

## Example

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

## Settings

### Sender and recipient

| Setting | Default | What it does |
|---|---|---|
| `sender` | `(:)` | `(name:, address:, contact:)`; `address` as a list or a string with line breaks |
| `recipient` | `()` | lines as a list, a string with `\n` or content |
| `logo` | `none` | replaces the name in the letterhead; also `logo` in a header or footer |
| `return-address` | `auto` | return address line in the window; `none` or custom content |

### The letter

| Setting | Default | What it does |
|---|---|---|
| `place`, `date` | `none`, `auto` | gives "Zurich, 14 March 2026" |
| `references` | `()` | reference line above the subject: `("Your reference": "AB 12", "Our reference": "MM")`; the date joins it |
| `subject` | `none` | bold |
| `closing` | `none` | e.g. "Kind regards"; `auto` writes the usual closing of the document language |
| `signature` | `none` | e.g. `image("signature.png", height: 12mm)` |
| `signer` | `auto` | name below the closing (default: `sender.name`); a list for several signers side by side, with `signature` as a list too |
| `enclosures` | `()` | enclosures; one alone may be a string |
| `cc` | `()` | who gets a copy, listed after the enclosures; one alone may be a string |

### Envelope and paper

| Setting | Default | What it does |
|---|---|---|
| `window` | `"right"` | `"right"` or `"left"` |
| `window-geometry` | `(:)` | overrides `top`, `left`, `width`, `height`, `ref`, `column` |
| `fold-marks` | `true` | fold marks at 105 and 210 mm |
| `header` | `auto` | the follow-up pages: recipient, date and page number, from page 2; `none`, or [slots](../header-footer.md) such as `(left: logo)` |
| `footer` | `auto` | name and subject, from two pages on; `none`, or [slots](../header-footer.md), e.g. your address |
| `tokens`, `accent` | | colour, sizes, margins: [Colour, type and spacing](../look.md) |

## Window geometry

Geometry (from the top-left corner of the sheet, after KOMA-Script
SN/SNleft):

| Window | address field top | left | width × height | place/date line |
|---|---|---|---|---|
| right | 45 mm | 112 mm | 90 × 45 mm | 98.5 mm |
| left | 35.5 mm | 20 mm | 100 × 45 mm | 89 mm |
