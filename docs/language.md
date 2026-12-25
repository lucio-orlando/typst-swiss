[typst-swiss](../README.md) › [Docs](README.md)

# Language and dates

<!-- search: german, deutsch, french, italian, spanish, español, swiss quotes, guillemets, date format, hyphenation, translation, labels -->

Every template writes English, German, French, Italian or Spanish. The language
changes everything the template generates; your own text stays as you
write it.

```typst
#show: letter.with(…, tokens: (lang: "de", region: "ch"))
```

## The document language

`tokens: (lang: "de")` (or `"fr"`, `"it"`, `"es"`; `"en"` is the default) changes:

| | `en` | `de` | `fr` | `it` | `es` |
|---|---|---|---|---|---|
| labels | Contents, Page, Enclosures | Inhalt, Seite, Beilagen | Table des matières, Page, Annexes | Indice, Pagina, Allegati | Índice, Página, Anexos |
| dates | 14 March 2026 | 14. März 2026 | 14 mars 2026 | 14 marzo 2026 | 14 de marzo de 2026 |

and the quotation marks and the hyphenation. Add `region: "ch"` for Swiss
quotes («…»).

For every new document at once, set the language in your
[house style](house-style.md): `swiss style --lang de --region ch`.
`swiss apply` takes it from the data file's name (`data-de.yaml`,
`data-fr.yaml`, `data-it.yaml`, `data-es.yaml`) or `--lang`. A German version of a CV: [Make a German version of my
CV](how-to.md#make-a-german-version-of-my-cv).

## Dates

Dates are `auto` (today) in most templates. Give a fixed one as
`datetime(year: 2026, month: 3, day: 14)`, which is written in the
document's language, as text (`"Spring 2026"`), or switch it off with
`none`.
