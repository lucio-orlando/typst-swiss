# typst-swiss: rules for working in this repo

Swiss Style templates for Typst. The design is the product: these rules
are binding for every change. Background: `docs/design.md`; repo layout,
release steps and tests: `docs/contributing.md`.

## Design rules

Never break them, and never add an option that lets a document break them.

- **Grid:** 12 columns; content sits in whole columns.
- **Rhythm:** every vertical space is a multiple of the unit (`u(t, n)`,
  `line-gap`); body text sits on the baseline grid.
- **Type:** one sans-serif family, Regular and Bold only, never italic.
  The only exceptions: the mono font for code, the maths font for equations.
- **Sizes:** only the four tokens `small`, `body`, `large`, `display`.
- **Setting:** flush left, ragged right; never centred, never justified.
- **Colour:** black (`ink`), grey (`gray`, `rule`, `tint`) and one accent.
  No semantic colours: no green, yellow or blue for meaning.
- **Lines:** only the three strokes `hair`, `regular`, `heavy`.
- **Margins:** asymmetric.
- **No decoration:** no shadows, gradients, rounded corners, decorative
  icons or emoji.
- **Tokens only:** every colour, size, stroke and space comes from the
  tokens (`src/tokens.typ`); nothing hard-coded.
- **Never** set `strict: false` to make something work.
- **Conflicts:** when a feature collides with a rule, the rule wins. Find a
  typographic answer (weight, position, a rule, white space). If there is
  none, stop and ask.

## Definition of done

Every feature, before it counts as finished:

- Existing documents look the same unless they use the new option.
  Intended changes are marked `**Look** (templates):` in `CHANGELOG.md`.
- `///` doc comments in the existing format (summary line, one
  `- name: "a" (default) | "b". …` line per setting), so `swiss ui` and
  `swiss edit` offer it.
- Invalid values stop the build with a clear message (`one-of`).
- New labels exist in en, de, fr, it and es (`src/i18n.typ`).
- A test in `tests/options/`, an entry in the docs and in the changelog.
- One name per setting across all templates; reuse existing names.
- Render the changed pages to PNG and look at them, also with the grid
  overlay (`--input swiss-grid=true`), and check them against the rules.
- All tests pass. Never run `python3 tests/visual_test.py --update` just
  to make a test pass: look at every diff first and explain why it is
  intended.
- One commit per feature. Never push or tag without asking.

## Commands

```sh
bash tests/cli.sh                                         # CLI and option tests
python3 -m unittest discover -s tests -p '*_test.py'      # also on /usr/bin/python3 (3.9)
python3 tests/visual_test.py                              # page diffs in tests/visual/diff/
shellcheck -S warning bin/swiss tests/cli.sh
node --check ui/app.js site/site.js
bin/swiss examples                                        # example PDFs and docs PNGs
python3 site/build.py                                     # documentation site
```

`bin/swiss` must run on bash 3.2.

## Writing and commits

- Everything in the repo is in English; German, French, Italian and
  Spanish only in the i18n tables.
- Commit messages: one short line, `type(scope): description`, no
  `Co-Authored-By` or other trailer.
