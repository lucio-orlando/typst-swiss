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
the settings runs in columns 1–9 below the total.

| Invoice |
|---|
| ![an invoice: items, discount, VAT per rate and the total](../invoice-1.png) |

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
  discount: 5%,
  tokens: (region: "ch"),
)

Thank you for the work together.
```

## Settings

| Setting | Default | What it does |
|---|---|---|
| `sender` | `(:)` | as for the [letter](letter.md#settings): `(name:, address:, contact:)`, plus `vat-number`, which joins the contact details |
| `recipient` | `()` | lines as a list, a string with `\n` or content |
| `number` | `none` | the invoice number, in the subject and the reference line |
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
| `price` | | the price of one unit, e.g. `140`, `86.40` or `"1680.00"` |
| `vat` | `vat-rate` | the VAT rate of this item, e.g. `2.6`; `0` for an item without VAT |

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
