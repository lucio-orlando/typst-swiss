[typst-swiss](../README.md) › [Docs](README.md)

# Change a setting

Everything you can change in a document sits in one of these places:

| You want to change | Where | Example | More |
|---|---|---|---|
| **what is on the page**: title, authors, photo, contents, page numbers, … | the template's settings, in the `#show:` line | `title: "Grids and Legibility"` | [below](#template-settings), and every setting on the [template's page](README.md#templates) |
| **the header and footer**: logo, company, page numbers | `header:` and `footer:`, in the `#show:` line | `header: (left: logo)` | [Header and footer](header-footer.md) |
| **how it looks**: colour, type sizes, margins, font | `accent:` and `tokens:`, in the `#show:` line, the same for every template | `accent: rgb("#0055a4")` | [Colour, type and spacing](look.md) |
| **the language** of labels, dates and quotes | `tokens: (lang: …)` | `tokens: (lang: "de")` | [Language and dates](language.md) |
| **the look of every new document** at once | `swiss style` | `swiss style --accent "#007a5e"` | [House style](house-style.md) |
| **the content of a CV** | `data.yaml` next to `main.typ` | `role: Interaction Designer` | [CV](templates/cv.md) |

## Three ways to change a setting

- **In `main.typ`**, by hand. The starter file lists the most useful
  settings as `// comments`: remove the `//` to switch one on, change the
  value, save.
- **In `swiss ui`**, as a form: every setting of the template in plain
  words, grouped (Content, Look, Page & layout, Structure, Advanced), with
  a search field, colour swatches and a date picker. **Design** edits the
  tokens. Changes are written into `main.typ` at once.
- **In `swiss edit`** (or VS Code with Tinymist): Tab completes the setting
  names and their allowed values, and a line at the bottom explains the
  setting under the cursor.

## Template settings

Each template has its own settings, listed on its page with defaults and
allowed values: [Templates](README.md). Some examples:

```typst
#show: report.with(
  title: "Grids and Legibility",     // text
  authors: ("Max Muster",),          // a list (note the comma with one item)
  toc: false,                        // on / off
  date: auto,                        // let the template decide (today)
  logo: path("logo.svg"),            // a file in the document folder
)
```

Every setting is optional: leave out what you do not need, and the
template uses its default. What the values mean (`auto`, `none`, lists,
`path(..)`, colours, lengths) is in
[Values you will see in settings](basics.md#values-you-will-see-in-settings).
