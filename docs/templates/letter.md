[typst-swiss](../../README.md) › [Docs](../README.md) › Templates

# `letter` — letter, Swiss format

> All templates work the same way: `#show: name.with(settings)`, then the
> content. Every setting is optional. Strings from parameters or YAML are
> read as Typst markup (`*bold*`, `_accent_`, `#link(...)`), and files are
> passed as `path("…")`.

For C5/C6 window envelopes following SN 010 130. The address snaps to the
grid column that lies inside the window (right: column 7 ≈ 113 mm, left:
column 1 = 24 mm). Your name sits under a short accent bar at the top; your
address and contact details stand beside the window, level with the return
address. The letter body runs in columns 1–9.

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

| Parameter | Default | |
|---|---|---|
| `sender` | `(:)` | `(name:, address:, contact:)`; `address` as a list or a string with line breaks |
| `recipient` | `()` | lines as a list, a string with `\n` or content |
| `place`, `date` | `none`, `auto` | gives "Zurich, 14 March 2026" |
| `subject` | `none` | bold |
| `closing` | `none` | e.g. "Kind regards" |
| `signature` | `none` | e.g. `image("signature.png", height: 12mm)` |
| `signer` | `auto` | name below the closing (default: `sender.name`); a list for several signers side by side, with `signature` as a list too |
| `enclosures` | `()` | enclosures |
| `cc` | `()` | who gets a copy, listed after the enclosures |
| `references` | `()` | reference line above the subject: `("Your reference": "AB 12", "Our reference": "MM")`; the date joins it |
| `logo` | `none` | replaces the name in the letterhead |
| `window` | `"right"` | `"right"` or `"left"` |
| `window-geometry` | `(:)` | overrides `top`, `left`, `width`, `height`, `ref`, `column` |
| `return-address` | `auto` | return address line in the window; `none` or custom content |
| `fold-marks` | `true` | fold marks at 105 and 210 mm |

## Window geometry

Geometry (from the top-left corner of the sheet, after KOMA-Script
SN/SNleft):

| Window | address field top | left | width × height | place/date line |
|---|---|---|---|---|
| right | 45 mm | 112 mm | 90 × 45 mm | 98.5 mm |
| left | 35.5 mm | 20 mm | 100 × 45 mm | 89 mm |
