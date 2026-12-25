[typst-swiss](../../README.md) › [Docs](../README.md) › Templates

# `dossier` — job application

In Switzerland you usually send an application as one PDF: the cover
letter, the CV, then your references (Arbeitszeugnisse) and diplomas. The
`dossier` template builds exactly that from the `data.yaml` of your CV:

1. **Cover letter**: the `letter` template. Your name, address, phone and
   e-mail come from the CV data; the place defaults to the town in your
   address; the subject reads "Application as …"; the enclosures list itself.
2. **Contents**: "Application as … at …", every part with its page number
   (the numbers are links), your name and contact at the foot.
3. **CV**: the `cv` template, with the same data.
4. **Documents**: every page of every PDF you list, at full size.

Every page carries its number at the bottom right, where the letter and
the CV have it, so the numbers on the contents page can be checked on
paper. On the documents it sits on a small white field over the scan.

Every part is a bookmark in the PDF, and nothing is hyphenated, because job
portals read the whole file.


| Cover letter | Contents | CV |
|---|---|---|
| ![job application: the cover letter](../dossier-1.png) | ![job application: the contents page](../dossier-2.png) | ![job application: the CV](../dossier-3.png) |

- **Start one:** `swiss apply "Company"` in your CV folder (see [Start an application](#start-an-application)).
- **Settings:** all optional, listed under [Settings](#settings). Colour, type sizes and
  language work the same in every template: [Colour, type and spacing](../look.md) and [Language and dates](../language.md).
- **Everyday tasks:** [How do I …?](../how-to.md#job-applications)

## Start an application

One folder per application, from your CV folder:

```sh
cd ~/Documents/cv
swiss apply "Beispiel AG" --position "Interaction Designer"
#   ./application-beispiel-ag/  main.typ, data.yaml, photo, documents/
swiss apply "Beispiel AG" --cv data-de.yaml     # German: from data-de.yaml
```

`swiss apply` copies the CV data and the photo, so each application keeps
the version you sent. Put your references and diplomas into `documents/`,
list them in `main.typ`, write the letter below the settings and run
`swiss watch --open`.

```typst
#import "@local/swiss:0.10.0": *
#let data = yaml("data.yaml")

#show: dossier.with(
  data: data,
  photo: path(data.photo),
  company: "Beispiel AG",
  position: "Interaction Designer",
  recipient: ("Beispiel AG", "Ms Erika Beispiel", "Bahnhofstrasse 99", "3000 Bern"),
  documents: (
    (title: "Reference Muster AG", file: path("documents/reference.pdf")),
    (title: "Bachelor diploma", file: path("documents/diploma.pdf")),
  ),
)

Dear Ms Beispiel

The text of your letter.
```

**Signature.** Put a `signature.png` (or `.jpg`, `.svg`) next to your CV
data: `swiss apply` copies it and sets it under the letter.

## Before you send it

`swiss build` checks what a job portal will see:

- **File size.** Above 5 MB it names the largest documents, because many
  portals accept no more. Scan at 150–200 dpi in greyscale, or compress the
  scans first. Set another limit with `SWISS_MAX_MB=10 swiss build`.
- **Scans without text.** A scanned reference is an image: portals that read
  the text get nothing from it. `swiss build` lists such documents; run them
  through OCR (for example [ocrmypdf](https://ocrmypdf.readthedocs.io)) if it
  matters. The check uses `pdftotext`, or PDFKit on macOS.

## Page counts

Typst cannot tell how many pages a PDF has. `swiss build`,
`watch`, `ui` and `edit` count them for you. With a plain `typst compile`,
give the number yourself: `pages: 2`, or `pages: (1, 3)` for single pages.

## Settings

| Setting | Default | What it does |
|---|---|---|
| `data`, `photo` | | the CV data and photo, as for `cv` |
| `company`, `position` | `none` | for the subject and the contents page |
| `recipient` | `()` | address lines of the letter |
| `sender` | `auto` | name, address, phone and e-mail from `data.contact`, or a `letter` sender |
| `place` | `auto` | the town of your address, without the postcode |
| `date`, `closing`, `signature`, `window` | | as in `letter`; `closing: auto` is the usual greeting in the document language |
| `subject` | `auto` | "Application as <position>" |
| `enclosures` | `auto` | the CV and the documents; an array or `()` |
| `documents` | `()` | `(title:, file: path(..), pages: auto \| n \| (1, 3))` each |
| `contents` | `true` | the contents page after the letter |
| `cv-options` | `(:)` | options for `cv`, e.g. `(dates: "inline")` for job portals |
| `header`, `footer` | `auto`, `auto` | the letter's follow-up header and the CV's footer, and the page number on every page, where the contents page points; `none` (no footers, no numbers), or [slots](../header-footer.md) for both |
| `tokens`, `accent` | | colour, sizes, margins: [Colour, type and spacing](../look.md); for all parts |
