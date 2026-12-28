[typst-swiss](../../README.md) › [Docs](../README.md) › Templates

# `cv` — curriculum vitae

Your CV from one simple data file: a photo, your contact details and as
many sections as you need, on one page or several. Short sections can go
into a narrow column, and a second version reads well in job portals.

**Layout.** A heavy rule runs across the top. Below it the photo sits in columns 1–3;
beside it the name (bold) and the role (grey), both large, start at the
photo's top edge, and the contact details, label over value in cells of
three columns, end at its bottom edge. A value too wide for its cell breaks
at its commas or takes six columns, on a new row when the rest of the row is
too narrow; links count as they are shown, without `https://`. The sections follow on three edges: titles in columns 1–3,
dates in columns 4–5, entries from column 6, which keeps lines near 70
characters. One or more pages; from two pages on, a footer with
name and page number appears.

| One column | With a sidebar |
|---|---|
| ![one column](../cv-1.png) | ![with a sidebar](../cv-sidebar-1.png) |

- **Start one:** `swiss new cv ~/Documents/cv`, then `swiss watch --open` in that folder.
- **Settings:** all optional, listed under [Settings](#settings). Colour, type sizes and
  language work the same in every template: [Colour, type and spacing](../look.md) and [Language and dates](../language.md).
- **Everyday tasks:** [How do I …?](../how-to.md#cv)

## Example

```typst
#let data = yaml("data.yaml")
#show: cv.with(data: data, photo: path(data.photo))

// optional: more sections directly in Typst
#cv-section("Interests")[
  #cv-entry(label: "Sports", text: "Running, climbing")
]
```

Without additional content you can also use the function form
`#cv(data: data)`. Its page settings only apply to the call itself, so use
the show form if content follows.

**Two columns.** Put sections under `sidebar:` instead of `sections:` in
`data.yaml` and they go into a narrow column, together with the photo and
the contact details. Both columns stay on the page grid: the sidebar takes
columns 1–3 (column 4 stays empty), the main part 5–12 with dates in its first two columns.

```yaml
sections:            # wide column
  - title: Experience
    entries: [...]
sidebar:             # narrow column
  - title: Languages
    entries:
      - label: German
        text: Native
  - title: Hobbies
    entries:
      - text: Diving, football, tennis
```


## Settings

| Setting | Default | What it does |
|---|---|---|
| `data` | `(:)` | dictionary, usually `yaml("data.yaml")` |
| `photo` | `none` | `path("photo.jpg")`, `image(..)` or bytes; 4:5 aspect ratio, columns 1–3 |
| `sidebar-side` | `"left"` | side of the narrow column when the data has `sidebar` sections: `"left"`, `"right"`, or `none` to list them after the others in one column |
| `sidebar-columns` | `4` | width of the narrow column in grid columns, including the empty columns of `sidebar-gap` (4–8) |
| `sidebar-gap` | `1` | empty grid columns between the sidebar and the main part (0, 1 or 2); they count in `sidebar-columns` |
| `label-columns` | `auto` | grid columns for dates and labels (`auto`: 2, or 3 when the widest date does not fit in 2, like "September 2021–today"); or a number 1–4 |
| `dates` | `"column"` | `"inline"` sets each date on the grey line under its title and label rows as one line, in one column, for upload forms (see below) |
| `profile-size` | `"large"` | `"large"` or `"body"` for a longer profile |
| `anonymous` | `false` | `true` leaves out the photo, the name and the contact details, for an [anonymous application](#anonymous-applications) |
| `skills-style` | `"text"` | how an entry's `level` shows: `"text"` leaves it out, `"squares"` sets five small squares, as many black as the level |
| `one-page` | `false` | `true` stops the build when the CV takes more than one page |
| `footer` | `auto` | name, role and page number, from two pages on; `none`, or [slots](../header-footer.md) such as `(left: [Text])` |
| `header` | `none` | [slots](../header-footer.md), from page 2; a logo comes from `tokens: (logo: path(..))` |
| `tokens`, `accent` | | colour, sizes, margins: [Colour, type and spacing](../look.md) |

## The data file

The fields of `data.yaml`:

```yaml
name: Max Muster
role: Interaction Designer
photo: photo.jpg                # only used via path(data.photo)
contact:                        # dictionary (order is kept) …
  Email: max@example.ch         #   emails/URLs/+41… become links
  Phone: +41 79 000 00 00
  Address: Street 1, 8000 Zurich #   too wide for its cell: one line per comma
# contact: [{label: Email, value: …}]   # … or a list
profile: Short profile, set large.
profile-title: Profile          # optional, default depends on lang
sections:
  - title: Experience
    text: optional intro text
    entries:
      - date: 2021–present      # left column (alias: label)
        title: Position         # bold
        org: Company            # grey, combined with location
        location: Zurich
        text: paragraph
        bullets: [point, point]
        tags: [A, B, C]         # "A · B · C"
  - title: Languages
    entries:
      - label: German
        text: Native
        level: 5                # 1–5, shown with skills-style: "squares"
```

Entries with a `title` or `bullets` get one empty line of space, plain
label/value rows half a line.

## Skill levels

An entry can carry a `level` from 1 to 5. With `skills-style: "squares"`
it shows as five small squares in two grid columns, as many black as the
level and the rest grey, before the entry's text; without a text the
squares stand alone. There are no bars and no percentages: five steps
are as precise as such a self-assessment is. With `"text"`, the default,
the level is not shown, so the text says it ("Native", "Fluent"). The
squares are no text: job portals that read the PDF do not see them.

## Anonymous applications

`anonymous: true` leaves out what identifies you at first sight: the
photo, the name and the contact details, also in the footer and the PDF's
metadata. The role takes the name's place (without a role: "Curriculum
vitae"). What the entries and the profile say is left as it is: check them
for names, places and dates that give you away.

## One page

`one-page: true` stops the build with a message when the CV runs onto a
second page, so a CV that must be one page never leaves your computer as
two. Shorten it, or try `profile-size: "body"` or a sidebar.

## Upload forms (ATS)

Many job portals read the text out of your PDF to
fill in their form. Most of them read by position, and a date column next
to the entries looks to them like a separate column of text: the dates can
end up detached from their jobs. The PDF is tagged, which helps the ones
that read tags, but for upload forms build a second copy with
`dates: "inline"`: every date then sits on the grey line under its title
("Company, 08/2023 – 07/2025") and label rows read as one line. The CV
never hyphenates, so no keyword is split across two lines.

```typst
#show: cv.with(data: data, photo: path(data.photo), dates: "inline")
```
