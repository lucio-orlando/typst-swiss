[typst-swiss](../README.md) › [Docs](README.md)

# For contributors

## Repo structure

```text
typst-swiss/
├── typst.toml            package manifest (@local/swiss)
├── lib.typ               entry point: exports tokens, building blocks, templates
├── src/
│   ├── tokens.typ        design tokens, merge, baseline metrics
│   ├── grid.typ          12-column grid, margin column, overlay
│   ├── components.typ    base setup, rules, label rows, small elements
│   ├── band.typ          headers and footers: slots, logo, page numbers
│   ├── i18n.typ          labels, declarations, date format (en/de/fr/it/es)
│   ├── longform.typ      sidenotes, floats, running heads, two-sided, draft
│   └── templates/        swiss (free), cv, dossier, letter, onepager, poster,
│                         report, slides, summary, thesis, worksheet
├── scaffolds/            starter files per template (for swiss new)
├── examples/             examples with fictional data + rendered PDFs
├── docs/                 reference pages (templates/, cli, design …), the README
│                         banners (hero.typ, banners.typ), page screenshots
├── fonts/                Inter + OFL licence
├── bin/swiss             CLI
├── bin/swiss_edit.py     swiss edit (terminal editor)
├── bin/swiss_ui.py       swiss ui (local web server)
├── bin/swiss_png.py      page comparison (swiss upgrade, visual tests)
├── ui/                   swiss ui page: index.html, app.js, style.css
├── site/                 the documentation site: build.py, page.html, style.css, site.js
├── universe/             the package for Typst Universe: build.py and its README
├── tests/                CLI, option, editor, ui, visual and baseline tests
└── .github/workflows/    CI: shellcheck, tests, example builds
```

The examples import the library relatively (`../../lib.typ`) so they build
without installation; `swiss examples` rebuilds them, the page
screenshots, and the banners of the README (`docs/hero.typ` at the top,
`docs/banners.typ` further down: how it works, the CV, long documents,
letters and invoices), set from the example PDFs. The `swiss ui` screenshots in `docs/screens/`
are taken by hand, at 1440 × 820 and 2× pixel density.
Documents of your own always use `@local/swiss:<version>`.

## Adding a template

1. `src/templates/<name>.typ` with `#let <name>(…, tokens: (:), accent: auto, body)`.
   Document it with `///` comments: the first line is the summary, then
   one `- param: …` line per parameter. Allowed values come first, as
   `"a" (default) | "b"`, so `swiss edit` and `swiss ui` can offer them.
2. Export it in `lib.typ`.
3. `scaffolds/<name>/main.typ` whose first line is
   `// swiss:<name> — short description` (shown by `swiss list`).
4. `examples/<name>/main.typ` with fictional data, then `swiss examples`.
5. A `tests/options/<name>.typ` that uses the options, then
   `python3 tests/visual_test.py --update` for its reference pages.
6. `docs/templates/<name>.md` with all its settings, a row in the template
   tables of the README and `docs/README.md`, and a screenshot in the
   README gallery.

## Adding a block

A function people write in their text (a callout, a timeline, an
exercise) gets a `///` comment like a template: a summary sentence first,
then its parameters. Its last line, `/// Example: #name(..)`, is what the
insert menu of `swiss ui` puts into the text: a whole call that builds as
it is, with short sample text. A function without an `Example:` line
(tokens, measures, helpers for code) stays out of the menu. Blocks in a
template's file are offered only in that template. `tests/ui_test.py`
builds every example.

## The documentation site

The site is made from the same Markdown files: `README.md` becomes the
start page, `docs/` the reference, `CHANGELOG.md` the changelog. It is set
like the templates: Inter, the 12-column grid, red for the section labels
(press G to see the grid). `site/build.py` needs no packages:

```sh
python3 site/build.py --serve     # build into _site/ and open http://127.0.0.1:8000
```

A new page goes into `NAV` in `site/build.py`. Links between the Markdown
files become links between the pages, links to other files point to
GitHub, and a broken link or anchor stops the build. Every row of a
`| Setting |` table gets its own anchor (`#setting-photo`) and its own
search entry.

### Versions

The published site has every release, with a version switch beside the
name:

```sh
python3 site/build.py --all --serve   # every release, as GitHub Pages shows it
```

The newest release (the highest tag `vX.Y.Z`) is the start of the site,
every older release has a folder of its own (`0.7.0/`), and the working
tree is in `dev/` while its docs differ from the newest release. Each
version is built from the Markdown of its tag with today's `build.py`, so
a change to the site reaches every version; the switch leads to the same
page in another version, or to its start page where that page did not
exist yet. Older versions and `dev/` say so above the page and are kept
out of search engines. A missing anchor in an older release is a warning,
not an error: it was checked when it was made.

On every push to `main` that changes the docs, the `pages` workflow
builds the site with `--all`, with every release tag, and publishes it on
GitHub Pages (once: Settings › Pages › Source: GitHub Actions). Push a
release with its branch (`git push --follow-tags`): a tag pushed on its
own starts no build, as only `main` may deploy to Pages. So the docs
readers find first are those of the release they get, and the changes on
`main` wait in `dev/` until the next tag.

## Releasing

The repo is the development version: `typst.toml` holds the version that
comes next. A release freezes it.

1. In [`CHANGELOG.md`](../CHANGELOG.md), turn `## Unreleased` into
   `## X.Y.Z — <date>`, and mark changes that alter how existing documents
   look with **Look**, followed by the templates they concern:
   `- **Look** (letter, dossier): …` (no list: every template).
   `swiss upgrade` shows each document the entries for its template. Make sure `typst.toml` says `X.Y.Z`, then commit
   (`chore(release): X.Y.Z`).
2. Tag it: `git tag -a vX.Y.Z -m X.Y.Z`, and push the tag with the branch
   (`git push --follow-tags`).
3. Set `typst.toml` to the next version (`X.Y+1.0`), add an empty
   `## Unreleased` section, commit, and run `swiss install`: the tag becomes
   a frozen package, the repo is linked as the new development version.

Users get the release with `swiss update`; their documents stay on the
version in their import line until they change it.

### On Typst Universe

The same release goes to [Typst Universe](https://typst.app/universe) as
`@preview/swiss`, with the CV as its starter template. Build it from the
release commit (step 1, before step 3 changes the version):

```sh
python3 universe/build.py --out ~/typst-packages   # a clone of typst/packages
```

It writes `packages/preview/swiss/X.Y.Z/`: the library, the CV with the
example data as `template/`, its thumbnail, `universe/README.md` with the
version filled in, and the licences (MIT, the template MIT-0). Fonts are
not allowed in a package, so the README says where to get Inter. The
build stops when something breaks a Universe rule it can see, and
`tests/universe_test.py` starts a project with `typst init` and compiles
every example in that README. Then run the linter Typst Universe runs on
every submission, with Docker:

```sh
docker run --rm -v ~/typst-packages/packages/preview/swiss/X.Y.Z:/data:ro \
  ghcr.io/typst/package-check check
```

It should end with `0 errors, 0 warnings`. Private helpers start with an
underscore (`_title-page`); the manifest allows them in its
`[tool.package-check.lints]` table. Commit the folder in the clone and open
a pull request to `typst/packages`; a published version can no longer be
changed.

## Tests

```sh
tests/cli.sh                                                # every command, in a temporary HOME
python3 -m unittest discover -s tests -p '*_test.py'        # editor, swiss ui, pages, baselines
python3 tests/visual_test.py --update                       # after an intended design change
```

- **Visual tests** (`tests/visual_test.py`) render every page of every
  example and option test and compare it with the reference in
  `tests/visual/`. A changed page writes `tests/visual/diff/<page>.png`:
  the old page, the changes in red, the new page. After an intended change,
  `--update` replaces the references; look at them in the git diff before
  committing.
- **Site test** (`tests/site_test.py`) builds the documentation site and
  checks its links, anchors and search entries.
- **Baseline test** (`tests/baseline_test.py`) checks that every line of the
  single-column CV sits on the baseline grid.

CI runs all of them, `shellcheck` and a build of all examples on Linux and
macOS for every push; when pages differ it keeps the diff images as a
download of the run.
