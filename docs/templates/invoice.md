[typst-swiss](../../README.md) › [Docs](../README.md) › Templates

# `invoice` — invoice, Swiss format

An invoice for a Swiss window envelope: the letterhead, the window and the
reference line come from the [letter](letter.md), then the items, the VAT
per rate, a discount and the total, exact to the cent.

**Layout.** Sender, recipient and the reference line sit as in the letter
(invoice number, your references, the date to pay by, the date). The
items take all 12 columns; the numbers in them are right-aligned and in
tabular figures, so the digits stand under each other. The sums stand in
columns 7–12 under the table, the total bold under a rule. A text after
the settings runs in columns 1–9 below the total. With `qr-bill`, the
payment part with receipt fills the bottom of the last page.

| Invoice with a QR-bill |
|---|
| ![an invoice: items, VAT per rate, the total and the payment part with the QR code](../invoice-1.png) |

- **Start one:** `swiss new invoice ~/Documents/invoice`, then `swiss watch --open` in that folder.
- **Settings:** all optional but `items`, listed under [Settings](#settings). Colour, type sizes and
  language work the same in every template: [Colour, type and spacing](../look.md) and [Language and dates](../language.md).
- **Everyday tasks:** [How do I …?](../how-to.md#write-an-invoice)

## Example

```typst
#show: invoice.with(
  sender: (
    name: "Studio Raster GmbH",
    address: ("Hardturmstrasse 120", "8005 Zurich"),
    contact: (Phone: "+41 44 000 00 00", Email: "hello@studio-raster.example"),
    vat-number: "CHE-123.456.789 MWST",
  ),
  recipient: ("Beispiel AG", "Ms Erika Beispiel", "Bahnhofstrasse 99", "3000 Bern"),
  number: "2027-014",
  date: datetime(year: 2027, month: 2, day: 12),
  items: (
    (description: "Concept and design", quantity: 18, unit: "h", price: 140),
    (description: "Pictograms, 24 pieces", price: "1680.00"),
    (description: "Reference book", price: 48.50, vat: 2.6),
  ),
  qr-bill: (iban: "CH44 3199 9123 0008 8901 2"),
  tokens: (region: "ch"),
)
```

## Settings

| Setting | Default | What it does |
|---|---|---|
| `sender` | `(:)` | as for the [letter](letter.md#settings): `(name:, address:, contact:)`, plus `vat-number`, which joins the contact details |
| `recipient` | `()` | lines as a list, a string with `\n` or content |
| `number` | `none` | the invoice number, text or a whole number, e.g. `"2027-014"`; in the subject, the reference line and the QR-bill |
| `date` | `auto` | the invoice date; `auto` is today |
| `due` | `30` | the date to pay by: a number of days after `date` (which must then be a `datetime`), a `datetime`, text, or `none` |
| `place` | `none` | before the date: "Zurich, 12 February 2027" |
| `subject` | `auto` | "Invoice" and the number; your own text instead |
| `references` | `()` | more fields for the reference line, e.g. `(Customer: "K-204")` |
| `items` | `()` | the items, see below; at least one |
| `currency` | `"CHF"` | `"CHF"` or `"EUR"` |
| `vat-rate` | `8.1` | the VAT in per cent for every item without its own; `none` when you charge no VAT |
| `prices` | `"net"` | `"net"`: prices without VAT, the VAT is added; `"gross"`: prices with VAT, the VAT they include is shown under the total |
| `discount` | `none` | a share such as `5%` or an amount such as `50`, taken off the subtotal |
| `rounding` | `auto` | the step of the total: `0.05` or `0.01`; `auto` is 5 Rappen for CHF and the cent for EUR |
| `qr-bill` | `none` | a [Swiss QR-bill](#swiss-qr-bill) at the bottom of the last page: `(iban: "CH..")` and more |
| `window`, `window-geometry`, `return-address`, `fold-marks`, `logo` | | as for the [letter](letter.md#settings) |
| `header`, `footer` | `auto` | as for the letter; `none`, or [slots](../header-footer.md) |
| `tokens`, `accent` | | colour, sizes, margins: [Colour, type and spacing](../look.md) |

### Items

Each item is `(description:, quantity:, unit:, price:, vat:)`:

| Key | Default | What it is |
|---|---|---|
| `description` | | what was done or delivered; text or content |
| `quantity` | `1` | a number, e.g. `18` or `2.5` |
| `unit` | `none` | after the quantity, e.g. `"h"` or `"pcs"` |
| `price` | | the price of one unit, e.g. `140`, `86.40` or `"1680.00"`; shown with two decimals, or more when it has them (`0.125`) |
| `vat` | `vat-rate` | the VAT rate of this item, e.g. `2.6`; `0` for an item at 0 %, `none` for one outside VAT (shown as "–") |

When the items have more than one rate, a VAT column says which item has
which.

## How the sums are made

Every sum is computed with decimal numbers, never with floating point, and
rounded half away from zero ("commercial rounding"):

1. Each line is quantity × price, rounded to the cent.
2. The lines are added up per VAT rate, in the order the rates first
   appear.
3. A discount as a share is taken off each rate, rounded to the cent. A
   discount as an amount is split in proportion to the rates; the last
   rate takes what rounding leaves, so the parts add up to the amount.
4. The VAT of each rate is rounded to the cent: rate × base / 100 for net
   prices, rate × base / (100 + rate) for gross prices.
5. The total is rounded to the step of `rounding`; the difference shows as
   its own line, "Rounding".

The amounts can be used in the text too: the template leaves the total in
a `metadata` labelled `<swiss-invoice>`, `(total:, currency:)`.

The checks for this arithmetic, rounding included, are in
`tests/options/invoice-sums.typ`. They are no tax advice: what VAT rate
applies to what, and how the VAT number is written, is for you or your
accountant to know.

## Swiss QR-bill

`qr-bill: (iban: "CH..")` adds the payment part with receipt at the bottom
edge of the last page, the way Swiss banks and post offices read it. If
the text leaves no room for it, it goes on a page of its own.

> **Test it with your banking app before you send a real bill.** The
> template follows the standard and checks what it can (below), but only a
> scan with the app of your bank shows that the code reads as you intend:
> the account, the amount, the reference. Scan the PDF on the screen and a
> print of it.

It follows the *Swiss Implementation Guidelines for the QR-bill* of SIX,
version 2.4 (valid from 14 November 2026), and the *Style Guide QR-bill*,
version 1.1: the payment part is 148 × 105 mm with the receipt of
62 × 105 mm to its left; the code is 46 × 46 mm with error correction
level M and the Swiss cross of 7 × 7 mm; the headings and values are in
Liberation Sans, 6 to 11 pt, black. A line above and between receipt and
payment part, with "Separate before paying in" above it, says where to cut
(`lines: false` for paper that is already perforated). Inside the payment
part the standard wins over the design rules of this library; outside it,
nothing changes ([the design](../design.md)).

| Key | Default | What it does |
|---|---|---|
| `iban` | | the account, an IBAN or QR-IBAN of Switzerland or Liechtenstein, with or without spaces |
| `reference` | `auto` | with a QR-IBAN: a QR reference (27 digits); `auto` makes one from the digits of the invoice number, which may then hold only digits, spaces, `-`, `.` and `/` (letters would let two numbers give the same reference). With an IBAN: a Creditor Reference (`"RF.."`), or `auto`/`none` for none |
| `message` | `auto` | the "Additional information", at most 140 characters; `auto` is "Invoice" and the number, `none` leaves it out |
| `amount` | `auto` | `auto` is the total of the invoice; `none` leaves a field for the payer to fill in |
| `creditor` | `auto` | who is paid: `auto` reads it from `sender` (name, then the address lines); or `(name:, street:, building:, postcode:, town:, country:)` |
| `debtor` | `auto` | who pays: `auto` reads it from `recipient` (name first, street and number, postcode and town last); the same dictionary instead; `none` leaves a field to fill in by hand |
| `font` | `"Liberation Sans"` | `"Arial"`, `"Helvetica"` or `"Frutiger"`, the others the standard allows |
| `lines` | `true` | `false`: no lines to cut along |

An address read from lines needs the postcode and town on the last line,
such as `"8005 Zurich"`, `"9490 Vaduz"` or `"DE-79539 Lörrach"`; the
street and number on the line before, the name on the first. Lines in
between, such as a contact person, are left out of the code. Four digits
are Switzerland, or Liechtenstein for 9485 to 9498; other countries need
their code before the postcode, as ISO (`DE-`, `AT-`) or the old letters
(`D-`, `A-`, `F-`, `I-`, `FL-`), which become the ISO code. When the lines
say it otherwise (a country on a line of its own, a PO box), give the
dictionary.

**What is checked.** The build stops with a message when:

- the IBAN is not one of Switzerland or Liechtenstein, or its check digits
  are wrong (modulo 97);
- a QR-IBAN (institution 30000 to 31999) comes without a QR reference, in
  EUR, or with a Creditor Reference; an IBAN comes with a QR reference;
- the check digit of a QR reference (modulo 10, recursive) or of a
  Creditor Reference (ISO 11649, modulo 97) is wrong;
- a name, street, postcode, town or the message is longer than the
  standard allows, or holds a character the code may not hold (only Latin
  letters, digits and punctuation, and €);
- the amount is not between 0.01 and 999 999 999.99;
- the information does not fit its section of the payment part or the
  receipt.

**The font.** Liberation Sans ships in `fonts/` and `swiss build` adds it;
with plain `typst compile` it must be installed (`swiss fonts install`),
or choose `font: "Arial"` or `"Helvetica"`, which come with macOS and
Windows. A font that is missing shows as boxes and a warning, never as
another font.

The checks are tested in `tests/options/qr-bill-data.typ`, against the
samples in the guidelines; the code's content of their example 1 is
compared line by line.
