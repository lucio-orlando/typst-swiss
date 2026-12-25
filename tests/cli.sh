#!/usr/bin/env bash
# Tests for bin/swiss. Runs in a throw-away HOME and package path, so the
# real installation is never touched.   Usage: tests/cli.sh

set -uo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
SWISS="$REPO/bin/swiss"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/swiss-test.XXXXXX")"
TMP="$(cd -P "$TMP" && pwd)"
trap 'rm -rf "$TMP"' EXIT

# Packages from Typst Universe (tiaoma for qr-code) come from the real
# cache, so a test run downloads them once, not on every run.
if [ -z "${TYPST_PACKAGE_CACHE_PATH:-}" ]; then
  if [ "$(uname)" = Darwin ]; then TYPST_PACKAGE_CACHE_PATH="$HOME/Library/Caches/typst/packages"
  else TYPST_PACKAGE_CACHE_PATH="${XDG_CACHE_HOME:-$HOME/.cache}/typst/packages"; fi
  export TYPST_PACKAGE_CACHE_PATH
fi
export HOME="$TMP/home"
export TYPST_PACKAGE_PATH="$TMP/packages"
export PATH="$HOME/.local/bin:$PATH"
export NO_COLOR=1
# New documents use this repo's code, not its releases (tested on their own).
export SWISS_DEV=1
mkdir -p "$HOME"
VERSION="$(sed -n 's/^version *= *"\(.*\)"/\1/p' "$REPO/typst.toml")"
# Used inside the check '…' conditions, which shellcheck cannot see.
# shellcheck disable=SC2034
PKG="$TYPST_PACKAGE_PATH/local/swiss/$VERSION"

pass=0
fail=0
OUT=""
CODE=0

run() { # run <args…>: capture output and exit code, never stdin from a tty
  OUT="$("$SWISS" "$@" 2>&1 < /dev/null)"
  CODE=$?
}
ok() {
  pass=$((pass + 1))
  printf '  ok    %s\n' "$1"
}
no() {
  fail=$((fail + 1))
  printf '  FAIL  %s\n' "$1"
  printf '%s\n' "$OUT" | sed 's/^/        | /' | head -n 12
}
expect_ok()   { if [ "$CODE" -eq 0 ]; then ok "$1"; else no "$1 (exit $CODE)"; fi; }
expect_fail() { if [ "$CODE" -ne 0 ]; then ok "$1"; else no "$1 (expected failure)"; fi; }
expect_out()  { case "$OUT" in *"$2"*) ok "$1" ;; *) no "$1 (missing: $2)" ;; esac; }
check()       { if eval "$2"; then ok "$1"; else no "$1"; fi; }
# typst output without its progress lines when it fetches a package (the
# QR code's tiaoma on a fresh machine): they are no warning.
no_downloads() { printf '%s\n' "$1" | tr '\r' '\n' | grep -v -e '^downloading @' -e 'ETA:' -e '^[[:space:]]*$'; }

echo "help and errors"
run;                    expect_ok "no arguments shows help";        expect_out "help lists new" "swiss new"
run help build;         expect_ok "help for one command";            expect_out "help build mentions --open" "--open"
run help completions;   check "help completions is short" '[ "$(printf "%s\n" "$OUT" | wc -l)" -lt 8 ]'
run --version;          expect_out "version" "swiss $VERSION"
run biuld;              expect_fail "unknown command fails";         expect_out "typo suggestion" "did you mean 'build'"
run help nope;          expect_fail "help for unknown command fails"
run list extra;         expect_fail "list rejects arguments"
run install --nobin;    expect_fail "install rejects unknown option"; expect_out "install names the option" "--nobin"

echo "install"
run install --no-bin;   expect_ok "install --no-bin"
check "package link points to repo" '[ "$(readlink "$PKG")" = "$REPO" ]'
check "no CLI link with --no-bin" '[ ! -e "$HOME/.local/bin/swiss" ]'
run install;            expect_ok "install again (idempotent) with CLI"
check "CLI link created" '[ -L "$HOME/.local/bin/swiss" ]'
run doctor;             expect_ok "doctor is happy";                  expect_out "doctor shows package" "@local/swiss:$VERSION"

echo "fonts"
export SWISS_FONT_DIR="$TMP/fonts"
run fonts;              expect_ok "fonts status";                     expect_out "fonts status lists missing files" "missing"
run fonts install;      expect_ok "fonts install"
check "fonts copied" '[ -f "$SWISS_FONT_DIR/Inter-Regular.ttf" ] && [ -f "$SWISS_FONT_DIR/Inter-Bold.ttf" ]'
run fonts install;      expect_ok "fonts install again";              expect_out "fonts install is idempotent" "already installed"
OUT="$(TYPST_FONT_PATHS="$SWISS_FONT_DIR" "$SWISS" fonts status 2>&1)"; CODE=$?
expect_out "typst finds the installed fonts" "Plain typst finds Inter."
printf 'x' > "$SWISS_FONT_DIR/Inter-Bold.ttf"
run fonts uninstall;    expect_ok "fonts uninstall"
check "own copy removed" '[ ! -e "$SWISS_FONT_DIR/Inter-Regular.ttf" ]'
check "other file kept" '[ -f "$SWISS_FONT_DIR/Inter-Bold.ttf" ]'
run fonts nope;         expect_fail "fonts rejects unknown action"
run fonts install now;  expect_fail "fonts rejects extra arguments"
mkdir -p "$TMP/other-packages/local/swiss/$VERSION"
OUT="$(TYPST_PACKAGE_PATH="$TMP/other-packages" "$SWISS" install --no-bin 2>&1)"; CODE=$?
expect_fail "install refuses a real folder in the way"

echo "new"
for t in $("$SWISS" __templates | cut -d: -f1); do
  run new "$t" "$TMP/docs/$t"
  if [ "$CODE" -ne 0 ]; then no "new $t"; continue; fi
  if (cd "$TMP/docs/$t" && "$SWISS" build >/dev/null 2>&1); then ok "new + build $t"; else OUT="$(cd "$TMP/docs/$t" && "$SWISS" build 2>&1)"; no "new + build $t"; fi
done
check "import pinned to version" 'grep -q "@local/swiss:$VERSION" "$TMP/docs/cv/main.typ"'
run new cvv "$TMP/docs/x";       expect_fail "unknown template fails";      expect_out "template suggestion" "did you mean 'cv'"
run new ../examples "$TMP/docs/y"; expect_fail "path-like template is rejected"
check "nothing created for rejected template" '[ ! -e "$TMP/docs/y" ]'
run new cv "$TMP/docs/cv";       expect_fail "non-empty folder is refused"
run new cv "$REPO/scratch-test"; expect_fail "folder inside the repo is refused"
check "no folder left inside the repo" '[ ! -e "$REPO/scratch-test" ]'
rm -rf "$REPO/scratch-test"
# .. after a folder that does not exist yet still leads into the repo
UP="$(python3 -c 'import os, sys; print(os.path.relpath(sys.argv[1], sys.argv[2]))' "$REPO" "$TMP/docs")"
(cd "$TMP/docs" && "$SWISS" new letter "nonexist/../$UP/inner/deep" >/dev/null 2>&1); CODE=$?
expect_fail "a path through a missing folder into the repo is refused"
check "and leaves no folder behind" '[ ! -e "$REPO/inner" ] && [ ! -e "$TMP/docs/nonexist" ]'
rm -rf "$REPO/inner" "$TMP/docs/nonexist"
touch "$TMP/docs/afile"
run new cv "$TMP/docs/afile";    expect_fail "file in the way is refused"
run new cv;                      expect_fail "missing folder without a terminal fails"
run new;                         expect_fail "missing template without a terminal fails"
run new cv "$TMP/a" "$TMP/b";    expect_fail "too many arguments"
run new cv "$TMP/docs/with space"; expect_ok "folder with a space"
run new letter "$TMP/docs/deep/er/path"; expect_ok "nested folder is created"

echo "build, png, open"
cd "$TMP/docs/worksheet" || exit 1
run build;                               expect_ok "build in folder";    check "main.pdf written" '[ -f main.pdf ]'
run build main.typ sol.pdf --input solutions=true; expect_ok "build passes typst args"; check "sol.pdf written" '[ -f sol.pdf ]'
cd "$TMP/docs" || exit 1
run build cv;                            expect_ok "build with a folder argument"
check "cv/main.pdf written" '[ -f cv/main.pdf ]'
run build nothere.typ;                   expect_fail "missing file fails"
run build "with space";                  expect_ok "build folder with a space"
run png cv --pages 1;                    expect_ok "png";                check "png written" '[ -f cv/main-1.png ]'
run open cv extra;                       expect_fail "open rejects extra arguments"
run build cvv;                           expect_fail "a mistyped folder fails"; expect_out "and says so" "no folder or .typ file 'cvv'"
# open rebuilds when a file of the document is newer than the PDF
mkdir -p "$TMP/stub"; printf '#!/bin/sh\nexit 0\n' > "$TMP/stub/open"; cp "$TMP/stub/open" "$TMP/stub/xdg-open"
chmod +x "$TMP/stub/open" "$TMP/stub/xdg-open"
touch -t 202001010000 cv/main.pdf
OUT="$(PATH="$TMP/stub:$PATH" "$SWISS" open cv 2>&1 < /dev/null)"; CODE=$?
expect_ok "open with an old PDF"; check "rebuilds it after a data change" '[ cv/main.pdf -nt cv/data.yaml ]'
# Todos that draft: false hides: build counts them, todos: "error" stops it.
mkdir -p "$TMP/docs/todos"
todo_doc() { printf '#import "%s/lib.typ": *\n#show: report.with(title: "T", toc: false, title-page: false%s)\nA #todo[x]\n#pagebreak()\nB #todo[y] #todo[z]\n' "$REPO" "$1" > "$TMP/docs/todos/main.typ"; }
todo_doc ""
run build todos --root /;                expect_ok "build with hidden todos"
expect_out "build counts hidden todos" "3 todos are hidden"; expect_out "build names their pages" "pages 1, 2 of the PDF"
todo_doc ", draft: true"
run build todos --root /;                expect_ok "build in draft"
check "no todo note in the draft" '! printf "%s" "$OUT" | grep -q "hidden"'
todo_doc ', todos: "error"'
run build todos --root /;                expect_fail "todos: error stops the build"
expect_out "the error counts the todos" "3 todos are left, on pages 1, 2 of the PDF"
todo_doc ', status: "final"'
run build todos --root /;                expect_fail "a final document stops at its todos"
expect_out "the final error counts the todos" "3 todos are left"
expect_out "the final error points to review" 'set status: "review"'
todo_doc ', status: "review"'
run build todos --root /;                expect_ok "build in review"
check "review shows the todos" '! printf "%s" "$OUT" | grep -q "hidden"'
todo_doc ', status: "final", todos: "hide"'
run build todos --root /;                expect_ok "final with todos: hide builds"
run build cv;                            check "no todo note without todos" '! printf "%s" "$OUT" | grep -q "todo"'

# swiss count: the main text of a report, without code, todos and removed text.
mkdir -p "$TMP/docs/count"
printf '#import "%s/lib.typ": *\n#show: report.with(title: "Not counted", abstract: [Not counted either])\n= One two\nThree four five. #todo[not] #removed[gone] #added[six]\n```\ncode not counted\n```\n- seven\n' "$REPO" > "$TMP/docs/count/main.typ"
run count "$TMP/docs/count" --root /;   expect_ok "count a report"
expect_out "count gives the words" "7 words"; expect_out "count says what it counts" "the main text"
expect_out "count gives the reading time" "about 1 min to read"
printf '#import "%s/lib.typ": *\n#show: swiss.with(title: "T")\nOne two, three.\n' "$REPO" > "$TMP/docs/count/main.typ"
run count "$TMP/docs/count" --root /;   expect_out "count a free document" "3 words · 15 characters (13 without spaces)"
printf 'Just text.\n' > "$TMP/docs/count/main.typ"
run count "$TMP/docs/count";             expect_fail "count needs a template"; expect_out "and says so" "uses no swiss template"
printf '#let x = \n' > "$TMP/docs/count/main.typ"
run count "$TMP/docs/count";             expect_fail "count of a broken document fails"; expect_out "and says so" "does not build"
run count cv;                            expect_ok "count a CV"; expect_out "counts the CV data" "the text of the CV's data"

# chapter-pagebreak: every chapter on a new page.
printf '#import "%s/lib.typ": *\n#show: report.with(title: "T", title-page: false, toc: false, chapter-pagebreak: true)\n= A\nText\n= B\nText\n' "$REPO" > "$TMP/chapters.typ"
OUT="$(typst eval --root / --font-path "$REPO/fonts" 'query(heading).map(h => h.location().page())' --in "$TMP/chapters.typ" 2>&1)"; CODE=$?
check "chapter-pagebreak starts chapters on new pages" '[ "$OUT" = "[1,2]" ]'

# hang: 0 has no margin column: a sidenote is a footnote, counted once.
printf '#import "%s/lib.typ": *\n#show: report.with(title: "T", title-page: false, toc: false, hang: 0)\n= A\nOne.#sidenote[a] Two.#sidenote[b]\n' "$REPO" > "$TMP/notes.typ"
OUT="$(typst eval --root / --font-path "$REPO/fonts" 'query(footnote).map(f => counter(footnote).at(f.location()).first())' --in "$TMP/notes.typ" 2>&1)"; CODE=$?
check "sidenotes without margin count once" '[ "$OUT" = "[1,2]" ]'

# Generated lists are left out while empty: no heading, no page.
printf '#import "%s/lib.typ": *\n#show: report.with(title: "T", title-page: false, toc: false, index: true, glossary: (:), symbols: ())\n= A\nText\n' "$REPO" > "$TMP/empty.typ"
OUT="$(typst eval --root / --font-path "$REPO/fonts" 'query(heading).map(h => h.body.text)' --in "$TMP/empty.typ" 2>&1)"; CODE=$?
check "empty lists leave no heading" '[ "$OUT" = "[\"A\"]" ]'

echo "edit"
run edit notes.txt;            expect_fail "edit refuses other file types"
run edit cv/main.typ;          expect_fail "edit needs a terminal";   expect_out "edit explains why" "terminal"
run edit a.typ b.typ;          expect_fail "edit takes one file"
run edit nowhere/main.typ;     expect_fail "edit refuses a missing folder"

echo "ui"
run ui --help;                  expect_ok "ui help";                  expect_out "ui help text" "browser"
run ui notes.txt;               expect_fail "ui refuses a missing file with an extension"
touch "$TMP/notes.txt"
run ui "$TMP/notes.txt";        expect_fail "ui refuses other file types"
run ui a b;                     expect_fail "ui takes one target"
run ui --port abc;              expect_fail "ui rejects a bad port"
run ui --port 99999;            expect_fail "ui rejects a port above 65535"; expect_out "with a message" "1 to 65535"
run ui --bogus;                 expect_fail "ui rejects unknown options"
run ui nowhere/main.typ;        expect_fail "ui refuses a missing file"
"$SWISS" ui "$TMP/docs/cv" --no-open > "$TMP/ui.log" 2>&1 < /dev/null &
UIPID=$!
# a slow CI machine gets time; here it takes a fraction of a second
for _ in $(seq 1 300); do grep -q "http://" "$TMP/ui.log" && break; sleep 0.1; done
# Used inside the check '…' conditions, which shellcheck cannot see.
# shellcheck disable=SC2034
URL="$(grep -o 'http://[^ ]*' "$TMP/ui.log" | head -n1)"
OUT="$(cat "$TMP/ui.log")"
check "ui starts and prints its address" '[ -n "$URL" ]'
check "ui serves the page" 'curl -fs "$URL" | grep -q swiss-token'
check "ui api needs the token" '[ "$(curl -s -o /dev/null -w "%{http_code}" "${URL}api/state")" = 403 ]'
kill "$UIPID" 2>/dev/null; wait "$UIPID" 2>/dev/null
check "ui stops cleanly" 'grep -q stopped "$TMP/ui.log"'

echo "template options"
# "// modes: one-sided two-sided hang-0" builds a test once per layout.
for f in "$REPO"/tests/options/*.typ; do
  modes="$(sed -n 's#^// modes: *##p' "$f" | head -n1)"
  for mode in ${modes:-default}; do
    name="$(basename "$f" .typ)"
    if [ "$mode" = default ]; then set -- ; else set -- --input "swiss-mode=$mode"; name="$name ($mode)"; fi
    OUT="$(typst compile --root "$REPO" --font-path "$REPO/fonts" "$@" "$f" "$TMP/options.pdf" 2>&1)"; CODE=$?
    expect_ok "options: $name"
    check "options: $name has no warnings" '[ -z "$(no_downloads "$OUT")" ]'
  done
done
# Reading order as text extraction (application tracking systems) sees it:
# pdftotext, or PDFKit on macOS; skipped when neither is there.
pdf_text() {
  if command -v pdftotext >/dev/null 2>&1; then pdftotext "$1" -
  elif command -v osascript >/dev/null 2>&1; then
    osascript -l JavaScript -e 'ObjC.import("PDFKit"); function run(a) {
      return $.PDFDocument.alloc.initWithURL($.NSURL.fileURLWithPath(a[0])).string.js }' "$1"
  fi
}
typst compile --root "$REPO" --font-path "$REPO/fonts" "$REPO/tests/options/cv-ats.typ" "$TMP/ats.pdf" 2>/dev/null
OUT="$(pdf_text "$TMP/ats.pdf" 2>/dev/null)"
if [ -z "$OUT" ]; then
  printf '  skip  ats: no pdftotext or PDFKit\n'
else
  for e in "First title:First Company, 08/2023 – 07/2025" "Second title:Second Company, 01/2020 – 07/2023" "Third title:2024"; do
    check "ats: ${e%%:*} is followed by its date" 'printf "%s\n" "$OUT" | grep -A1 -F "${e%%:*}" | grep -qF "${e#*:}"'
  done
  typst compile --root "$REPO" --font-path "$REPO/fonts" "$REPO/tests/options/worksheet-variant-head.typ" "$TMP/head.pdf" 2>/dev/null
  check "worksheet: a long head puts the variant whole on a line of its own" 'pdf_text "$TMP/head.pdf" | grep -qx "Variant B"'
  check "ats: label and text on one line" 'printf "%s\n" "$OUT" | grep -qF "Expert Typesetting"'
  check "ats: no hyphenated line ends" '! printf "%s\n" "$OUT" | grep -q "[a-z]-$"'
fi

bad() { # bad <name> <template call>: an invalid option must fail with a message
  printf '#import "%s/lib.typ": *\n#show: %s\nText\n' "$REPO" "$2" > "$TMP/bad.typ"
  OUT="$(typst compile --root / --font-path "$REPO/fonts" "$TMP/bad.typ" "$TMP/bad.pdf" 2>&1)"; CODE=$?
  expect_fail "rejects $1"
}
bad "cv sidebar side"        'cv.with(data: (name: "X", sidebar: ((title: "A"),)), sidebar-side: "top")'
bad "cv profile size"        'cv.with(data: (name: "X"), profile-size: "huge")'
bad "cv label columns"       'cv.with(data: (name: "X"), label-columns: 7)'
bad "cv dates"               'cv.with(data: (name: "X"), dates: "left")'
bad "cv sidebar gap"         'cv.with(data: (name: "X"), sidebar-gap: 3)'
bad "cv anonymous"           'cv.with(data: (name: "X"), anonymous: "yes")'
bad "cv skills-style"        'cv.with(data: (name: "X"), skills-style: "bars")'
bad "cv level"               'cv.with(data: (name: "X", sections: ((title: "S", entries: ((label: "Go", level: 7),)),)), skills-style: "squares")'; expect_out "names the entry" '"Go"'
bad "cv one-page value"      'cv.with(data: (name: "X"), one-page: 1)'
bad "cv one-page overflow"   'cv.with(data: (name: "X", sections: ((title: "S", entries: range(60).map(i => (date: "2020", title: "Job " + str(i), text: "Some text"))),)), one-page: true)'; expect_out "counts the pages" "the CV takes 4 pages"
bad "onepager sidebar gap"   'onepager.with(title: "T", sidebar: [x], sidebar-columns: 3, sidebar-gap: 2)'; expect_out "names the space left" "less than 2 of the 3"
bad "thesis declaration"     'thesis.with(title: "T", declaration: [x], declaration-position: "end")'
bad "thesis ai-tools no name" 'thesis.with(title: "T", ai-tools: ((purpose: "Editing"),))'
bad "report ai-tools field"   'report.with(title: "T", ai-tools: ((name: "X", use: "Editing"),))'
bad "report ai-tools string"  'report.with(title: "T", ai-tools: "ChatGPT")'
bad "report todos value"      'report.with(title: "T", todos: "warn")'
bad "code without raw"         'report.with(title: "T"); #code[text]'
bad "code line-numbers"        'report.with(title: "T"); #code(line-numbers: "yes", ```x```)'
bad "code highlight"           'report.with(title: "T"); #code(highlight: "2", ```x```)'
bad "report code-list"         'report.with(title: "T", code-list: "yes")'
bad "callout type"             'swiss.with(title: "T"); #callout(type: "danger")[x]'
bad "equation-numbering"       'swiss.with(title: "T", equation-numbering: "some")'
bad "slides equation-numbering" 'slides.with(title: "T", equation-numbering: false)'
bad "thesis equations-list"    'thesis.with(title: "T", equations-list: 1)'
bad "report figure-numbering"  'report.with(title: "T", figure-numbering: "section")'
bad "revision-history string"  'report.with(title: "T", revision-history: "1.0")'
bad "status value"             'report.with(title: "T", status: "done")'
bad "glossary list"            'report.with(title: "T", glossary: ("Grid",))'
bad "binding one-sided"        'report.with(title: "T", binding-offset: 8mm)'
bad "binding negative"         'thesis.with(title: "T", two-sided: true, binding-offset: -2mm)'
bad "binding number"           'report.with(title: "T", two-sided: true, binding-offset: 8)'
bad "binding em"               'thesis.with(title: "T", two-sided: true, binding-offset: 1em)'
bad "part title"               'report.with(title: "T"); #part(3)'
bad "mini-toc setting"         'thesis.with(title: "T", mini-toc: 2)'
bad "index setting"            'report.with(title: "T", index: "yes")'
bad "index term type"          'report.with(title: "T", index: true); #index(3)'
bad "index without term"       'thesis.with(title: "T", index: true); #index()'
bad "index named argument"     'report.with(title: "T"); #index("A", see: "B")'
bad "symbols without symbol"   'report.with(title: "T", symbols: ((unit: "m"),))'
bad "symbols field"            'thesis.with(title: "T", symbols: ((symbol: $v$, units: "m"),))'
bad "glossary entry"           'thesis.with(title: "T", glossary: (Grid: 3))'
bad "term not in glossary"     'report.with(title: "T", glossary: (Grid: [x])); #term("Gird")'
bad "abbreviations list"       'report.with(title: "T", abbreviations: ("UI",))'
bad "thesis status value"      'thesis.with(title: "T", status: true)'
bad "final with draft"         'report.with(title: "T", status: "final", draft: true)'
bad "draft value"              'thesis.with(title: "T", draft: "yes")'
bad "revision-history version" 'report.with(title: "T", revision-history: ((change: [x]),))'
bad "revision-history field"   'thesis.with(title: "T", revision-history: ((version: "1", note: [x]),))'
bad "subfigures empty"         'swiss.with(title: "T"); #subfigures(caption: [x])'
bad "subfigures columns"       'swiss.with(title: "T"); #subfigures(columns: (6,), subfigure[a], subfigure[b])'
bad "subfigures too wide"      'swiss.with(title: "T"); #subfigures(columns: (8, 6), subfigure[a], subfigure[b])'
bad "format-number value"      'swiss.with(title: "T"); #format-number("12")'
bad "format-number decimals"   'swiss.with(title: "T"); #format-number(12, decimals: -1)'
bad "quote-block style"        'swiss.with(title: "T"); #quote-block(style: "italic")[x]'
bad "quote-block indent"       'swiss.with(title: "T"); #quote-block(indent: 1.5)[x]'
bad "timeline entry"           'swiss.with(title: "T"); #timeline([2024])'
bad "steps entry"              'swiss.with(title: "T"); #steps(([a], [b], [c]))'
bad "checklist entry"          'swiss.with(title: "T"); #checklist(([a], "yes"))'
bad "terminal body"            'swiss.with(title: "T"); #terminal(42)'
bad "file-tree indent"         'swiss.with(title: "T"); #file-tree("a/\n      b")'
bad "api-endpoint method"      'swiss.with(title: "T"); #api-endpoint(none, "/x", [x])'
bad "qr-code width"            'swiss.with(title: "T"); #qr-code("x", width: "big")'
bad "thesis todos value"      'thesis.with(title: "T", todos: true)'
bad "report footnotes"       'report.with(title: "T", footnotes: "Margin")'
bad "report figures"         'report.with(title: "T", figure-placement: "top")'
bad "slides section fill"    'slides.with(title: "T", section-fill: "red")'
bad "onepager sidebar side"  'onepager.with(title: "T", sidebar-side: "top")'
bad "onepager sidebar fill"  'onepager.with(title: "T", sidebar: [x], sidebar-fill: "red")'
bad "poster head fill"       'poster.with(title: "T", head-fill: "red")'
bad "slides page numbers"    'slides.with(title: "T", page-numbers: "1 of 1")'
bad "minutes actions-list"   'minutes.with(actions-list: "yes")'
bad "minutes agenda"         'minutes.with(agenda: "Budget")'
bad "minutes numbering"      'minutes.with(numbering: 1)'
bad "minutes attendees"      'minutes.with(attendees: 3)'
bad "minutes meta"           'minutes.with(meta: ("Chair",))'
bad "action person"          'minutes.with(); #action(person: 3)[x]'
bad "action due"             'minutes.with(); #action(due: 2027)[x]'; expect_out "names a date" "datetime(year: 2027"
bad "article columns"        'article.with(title: "T", columns: 3)'
bad "article margin notes"   'article.with(title: "T", columns: 2, footnotes: "margin")'; expect_out "says why" "needs the margin column"
bad "article bibliography"   'article.with(title: "T", bibliography: "refs.bib")'
bad "article author name"    'article.with(title: "T", authors: ((affiliation: "X"),))'
bad "article author field"   'article.with(title: "T", authors: ((name: "A", role: "X"),))'
bad "article numbering"      'article.with(title: "T", numbering: 1)'
bad "article footnotes"      'article.with(title: "T", footnotes: "end")'
bad "worksheet variant"      'worksheet.with(title: "T", variant: "C")'
bad "worksheet variant nested" 'worksheet.with(title: "T", variant: "B"); #block[#exercise[a] #exercise[b]]'; expect_out "says why" "top level"
bad "invoice currency"       'invoice.with(sender: (name: "S"), items: ((description: "a", price: 1),), currency: "USD")'
bad "invoice prices"         'invoice.with(sender: (name: "S"), items: ((description: "a", price: 1),), prices: "brutto")'
bad "invoice rounding"       'invoice.with(sender: (name: "S"), items: ((description: "a", price: 1),), rounding: 0.1)'
bad "invoice item key"       'invoice.with(sender: (name: "S"), items: ((description: "a", price: 1, cost: 2),))'; expect_out "names the keys" '"quantity"'
bad "invoice item price"     'invoice.with(sender: (name: "S"), items: ((description: "a"),))'
bad "invoice price text"     'invoice.with(sender: (name: "S"), items: ((description: "a", price: "12,50"),))'; expect_out "shows a number" '"12.50"'
bad "invoice vat no rate"    'invoice.with(sender: (name: "S"), items: ((description: "a", price: 1, vat: 2.6),), vat-rate: none)'
bad "invoice vat rate"       'invoice.with(sender: (name: "S"), items: ((description: "a", price: 1),), vat-rate: 108)'
bad "invoice discount high"  'invoice.with(sender: (name: "S"), items: ((description: "a", price: 10),), discount: 20)'; expect_out "names the subtotal" "subtotal 10"
bad "invoice discount share" 'invoice.with(sender: (name: "S"), items: ((description: "a", price: 10),), discount: 120%)'
bad "invoice discount type"  'invoice.with(sender: (name: "S"), items: ((description: "a", price: 10),), discount: (5,))'
bad "invoice no items"       'invoice.with(sender: (name: "S"), items: ())'
bad "invoice due days"       'invoice.with(sender: (name: "S"), date: [today], items: ((description: "a", price: 1),), due: 30)'; expect_out "asks for a datetime" "datetime(year:"
bad "invoice due type"       'invoice.with(sender: (name: "S"), items: ((description: "a", price: 1),), due: 2.5)'
bad "invoice sender"         'invoice.with(sender: "S", items: ((description: "a", price: 1),))'
bad "qr-bill iban check"     'invoice.with(sender: (name: "S", address: ("Weg 1", "8000 Zug")), recipient: ("R", "Gasse 2", "3000 Bern"), number: "1", items: ((description: "a", price: 10),), qr-bill: (iban: "CH59 0079 1123 0008 8901 2"))'; expect_out "says check digits" "check digits"
bad "qr-bill iban country"   'invoice.with(sender: (name: "S", address: ("Weg 1", "8000 Zug")), recipient: ("R", "Gasse 2", "3000 Bern"), number: "1", items: ((description: "a", price: 10),), qr-bill: (iban: "DE89 3704 0044 0532 0130 00"))'
bad "qr-bill qr-iban eur"    'invoice.with(sender: (name: "S", address: ("Weg 1", "8000 Zug")), recipient: ("R", "Gasse 2", "3000 Bern"), number: "1", items: ((description: "a", price: 10),), currency: "EUR", qr-bill: (iban: "CH44 3199 9123 0008 8901 2"))'; expect_out "names CHF" "only be used for invoices in CHF"
bad "qr-bill qrr check"      'invoice.with(sender: (name: "S", address: ("Weg 1", "8000 Zug")), recipient: ("R", "Gasse 2", "3000 Bern"), number: "1", items: ((description: "a", price: 10),), qr-bill: (iban: "CH44 3199 9123 0008 8901 2", reference: "21 00000 00003 13947 14300 09018"))'
bad "qr-bill scor on qr-iban" 'invoice.with(sender: (name: "S", address: ("Weg 1", "8000 Zug")), recipient: ("R", "Gasse 2", "3000 Bern"), number: "1", items: ((description: "a", price: 10),), qr-bill: (iban: "CH44 3199 9123 0008 8901 2", reference: "RF18 5390 0754 7034"))'
bad "qr-bill qrr on iban"    'invoice.with(sender: (name: "S", address: ("Weg 1", "8000 Zug")), recipient: ("R", "Gasse 2", "3000 Bern"), number: "1", items: ((description: "a", price: 10),), qr-bill: (iban: "CH58 0079 1123 0008 8901 2", reference: "21 00000 00003 13947 14300 09017"))'; expect_out "asks for a QR-IBAN" "needs a QR-IBAN"
bad "qr-bill scor check"     'invoice.with(sender: (name: "S", address: ("Weg 1", "8000 Zug")), recipient: ("R", "Gasse 2", "3000 Bern"), number: "1", items: ((description: "a", price: 10),), qr-bill: (iban: "CH58 0079 1123 0008 8901 2", reference: "RF19 5390 0754 7034"))'
bad "qr-bill key"            'invoice.with(sender: (name: "S", address: ("Weg 1", "8000 Zug")), recipient: ("R", "Gasse 2", "3000 Bern"), number: "1", items: ((description: "a", price: 10),), qr-bill: (iban: "CH58 0079 1123 0008 8901 2", colour: "red"))'
bad "qr-bill font"           'invoice.with(sender: (name: "S", address: ("Weg 1", "8000 Zug")), recipient: ("R", "Gasse 2", "3000 Bern"), number: "1", items: ((description: "a", price: 10),), qr-bill: (iban: "CH58 0079 1123 0008 8901 2", font: "Inter"))'
bad "qr-bill character"      'invoice.with(sender: (name: "S", address: ("Weg 1", "8000 Zug")), recipient: ("R", "Gasse 2", "3000 Bern"), number: "1", items: ((description: "a", price: 10),), qr-bill: (iban: "CH58 0079 1123 0008 8901 2", message: "Привет"))'; expect_out "names the character" "may not hold"
bad "qr-bill message length" 'invoice.with(sender: (name: "S", address: ("Weg 1", "8000 Zug")), recipient: ("R", "Gasse 2", "3000 Bern"), number: "1", items: ((description: "a", price: 10),), qr-bill: (iban: "CH58 0079 1123 0008 8901 2", message: "x" * 141))'
bad "qr-bill debtor content" 'invoice.with(sender: (name: "S", address: ("Weg 1", "8000 Zug")), recipient: [R], items: ((description: "a", price: 10),), qr-bill: (iban: "CH58 0079 1123 0008 8901 2"))'; expect_out "offers debtor none" "debtor: none"
bad "qr-bill town"           'invoice.with(sender: (name: "S", address: ("Weg 1", "Zug")), recipient: ("R",), items: ((description: "a", price: 10),), qr-bill: (iban: "CH58 0079 1123 0008 8901 2", debtor: none))'
bad "qr-bill zero"           'invoice.with(sender: (name: "S", address: ("Weg 1", "8000 Zug")), recipient: ("R", "Gasse 2", "3000 Bern"), number: "1", items: ((description: "a", price: 10),), discount: 100%, qr-bill: (iban: "CH58 0079 1123 0008 8901 2"))'
bad "qr-bill not dict"       'invoice.with(sender: (name: "S", address: ("Weg 1", "8000 Zug")), recipient: ("R", "Gasse 2", "3000 Bern"), number: "1", items: ((description: "a", price: 10),), qr-bill: "CH58 0079 1123 0008 8901 2")'
bad "qr-bill number letters" 'invoice.with(sender: (name: "S", address: ("Weg 1", "8000 Zug")), recipient: ("R", "Gasse 2", "3000 Bern"), number: "A-1", items: ((description: "a", price: 10),), qr-bill: (iban: "CH44 3199 9123 0008 8901 2"))'; expect_out "names the letters" '"A-1" has letters'
bad "qr-bill reference int"  'invoice.with(sender: (name: "S", address: ("Weg 1", "8000 Zug")), recipient: ("R", "Gasse 2", "3000 Bern"), items: ((description: "a", price: 10),), qr-bill: (iban: "CH44 3199 9123 0008 8901 2", reference: 210000000003139471430009017))'; expect_out "asks for quotes" "text in quotes"
bad "qr-bill soft hyphen"    'invoice.with(sender: (name: "S", address: ("Weg 1", "8000 Zug")), recipient: ("R\u{AD}X", "Gasse 2", "3000 Bern"), items: ((description: "a", price: 10),), qr-bill: (iban: "CH58 0079 1123 0008 8901 2"))'
bad "qr-bill no country"     'invoice.with(sender: (name: "S", address: ("Weg 1", "8000 Zug")), recipient: ("R", "Gasse 2", "10115 Berlin"), items: ((description: "a", price: 10),), qr-bill: (iban: "CH58 0079 1123 0008 8901 2"))'; expect_out "suggests the prefix" "DE-10115"
bad "minutes agenda true"    'minutes.with(title: "M", agenda: true)'

# The old setting names went in 0.4.0: each one stops the build and names
# the new setting.
old() { # old <template call> <new name>
  printf '#import "%s/lib.typ": *\n#show: %s\nText\n' "$REPO" "$1" > "$TMP/old.typ"
  OUT="$(typst compile --root / --font-path "$REPO/fonts" "$TMP/old.typ" "$TMP/old.pdf" 2>&1)"; CODE=$?
  expect_fail "old name rejected: $1"
  expect_out "old name points to $2: $1" "is now \`$2"
}
old 'swiss.with(title: "T", author: "A")'              authors
old 'swiss.with(title: "T", flipped: true)'            landscape
old 'summary.with(title: "T", author: "A")'            authors
old 'summary.with(title: "T", flipped: true)'          landscape
old 'slides.with(title: "T", author: "A")'             authors
old 'slides.with(title: "T", slide-numbers: false)'    page-numbers
old 'poster.with(title: "T", affiliation: "U")'        institution
old 'poster.with(title: "T", band: true)'              head-fill
old 'onepager.with(title: "T", aside: [x])'            sidebar
old 'onepager.with(title: "T", aside-side: "right")'   sidebar-side
old 'onepager.with(title: "T", aside-span: 3)'         sidebar-columns
old 'onepager.with(title: "T", aside-fill: true)'      sidebar-fill
old 'onepager.with(title: "T", band: true)'            head-fill
old 'cv.with(data: (name: "X"), sidebar: "right")'     sidebar-side
bad "cv misspelt setting"         'cv.with(data: (name: "X"), lable-columns: 3)'
bad "margin side"            'report.with(title: "T", tokens: (margin: (side: 1mm)))'
bad "poster with columns 5"  'poster.with(title: "T", columns: 5)'
bad "dossier contents"       'dossier.with(data: (name: "X"), contents: "yes")'
bad "dossier cv options"     'dossier.with(data: (name: "X"), cv-options: "inline")'
bad "dossier unknown pages"  'dossier.with(data: (name: "X"), documents: ((title: "A", file: path("/nope.pdf")),))'
expect_out "unknown pages names swiss build" "swiss build"
bad "dossier string file"    'dossier.with(data: (name: "X"), documents: ((title: "A", file: "a.pdf"),))'
expect_out "string file asks for path()" 'path("a.pdf")'
bad "thesis chapter style"   'thesis.with(title: "X", chapter-style: "fancy")'
bad "slides aspect"          'slides.with(title: "X", aspect: "21-9")'
bad "worksheet answer style" 'worksheet.with(title: "X", answer-style: "dots")'
bad "swiss heading style"     'swiss.with(heading-style: "underline")'
bad "swiss page numbers"      'swiss.with(page-numbers: "i")'
bad "swiss columns"           'swiss.with(columns: 0)'
bad "tokens five sizes"      'swiss.with(tokens: (size: (huge: 40pt)))'
bad "tokens size order"      'swiss.with(tokens: (size: (body: 30pt)))'
bad "tokens symmetric margin" 'swiss.with(tokens: (margin: (left: 20mm, right: 20mm)))'
bad "tokens columns"         'swiss.with(tokens: (columns: 10))'
bad "tokens emphasis"        'swiss.with(tokens: (emphasis: "italic"))'
bad "tokens stroke order"    'swiss.with(tokens: (stroke: (hair: 3pt)))'
bad "tokens misspelt"        'swiss.with(tokens: (accnet: red))'
expect_out "misspelt token suggests the name" 'did you mean "accent"'
bad "header slot name"       'report.with(header: (rigth: [A]))'
expect_out "slot error names the slots" "use left, middle, right or first"
bad "footer value"           'letter.with(footer: 3)'
bad "logo as string"         'slides.with(title: "X", logo: "logo.svg")'
expect_out "logo error asks for path()" 'path("logo.svg")'
bad "token of the wrong kind" 'report.with(title: "T", tokens: (accent: "red"))';  expect_out "names the token" "accent must be a colour"
bad "tokens not a dictionary"  'report.with(title: "T", tokens: "x")'
bad "a size as a number"       'report.with(title: "T", tokens: (size: (body: 10)))'
bad "hang off the grid"        'report.with(title: "T", hang: 2.5)';             expect_out "says whole columns" "whole grid columns"
bad "thesis hang too wide"     'thesis.with(title: "T", hang: 11)'
bad "two-sided as text"        'report.with(title: "T", two-sided: "yes")'
bad "swiss columns off grid"   'swiss.with(title: "T", columns: 5)';             expect_out "lists the ones that fit" "1, 2, 3, 4, 6 or 12"
bad "summary columns off grid" 'summary.with(title: "T", columns: 5)'
bad "onepager columns off grid" 'onepager.with(title: "T", columns: 5)'
bad "worksheet solutions text" 'worksheet.with(title: "T", solutions: "true")'
bad "letter window-geometry"   'letter.with(window-geometry: (lft: 10mm))'
bad "hrule strength"           'swiss.with(title: "T"); #hrule(strength: "thin")'
bad "label-row style"          'swiss.with(title: "T"); #label-row(label-style: "grey")[a][b]'
bad "bibliography as string"  'report.with(title: "T", bibliography: "refs.bib")'; expect_out "asks for path()" 'path("refs.bib")'
bad "colour name"           'body => stat("1", [x], fill: "green")'; expect_out "lists the colour names" '"accent", "ink", "gray", "rule" or "tint"'
bad "free colour"           'body => hrule(color: rgb("#00ff00"))'; expect_out "points to the palette" 'palette: (name: rgb'
bad "palette needs strict"  'swiss.with(title: "T", tokens: (palette: (navy: rgb("#1d3a6e"))))'; expect_out "names the palette" 'the palette adds "navy"'
bad "palette name clash"    'swiss.with(title: "T", tokens: (strict: false, palette: (accent: blue)))'
bad "watermark"             'report.with(title: "T", watermark: 12)'; expect_out "says what a watermark is" "none, auto or a text"
bad "todos-list"            'thesis.with(title: "T", todos-list: "yes")'
bad "theorem-counter"       'summary.with(title: "T", theorem-counter: "per-kind")'
bad "placeholder height"    'body => placeholder(height: 0mm)'
bad "placeholder width"     'body => placeholder(width: "big")'
bad "comment author"        'body => comment(author: 5)[x]'
bad "theorem title"         'body => theorem(title: 5)[x]'
bad "contact entry"            'letter.with(sender: (name: "X", contact: ((label: "Phone"),)))'

echo "dossier"
mkdir -p "$TMP/pages/documents/.hidden" "$TMP/cv"
cp "$REPO/examples/worksheet/worksheet.pdf" "$TMP/pages/documents/two pages.pdf"
cp "$REPO/examples/worksheet/worksheet.pdf" "$TMP/pages/documents/.hidden/skip.pdf"
printf 'not a pdf' > "$TMP/pages/broken.pdf"
run __pages "$TMP/pages";   expect_ok "__pages"
expect_out "__pages counts pages" '"/documents/two pages.pdf": 2'
expect_out "__pages reports unreadable files" '"/broken.pdf": 0'
check "__pages skips hidden folders" '! printf "%s" "$OUT" | grep -q skip.pdf'
cat > "$TMP/cv/data-de.yaml" <<'YAML'
name: Test Person
role: Developer
photo: photo.svg
contact:
  Adresse: Strasse 1, 5000 Aarau
  Telefon: +41 00 000 00 00
sections:
  - title: Erfahrung
    entries:
      - {date: "2024", title: Job}
YAML
cp "$REPO/examples/cv/photo.svg" "$TMP/cv/photo.svg"
cp "$REPO/examples/cv/photo.svg" "$TMP/cv/signature.svg"
cd "$TMP" || exit 1
run apply;                  expect_fail "apply needs a company"
run apply "Nope AG" --cv "$TMP/missing";  expect_fail "apply needs CV data"
run apply "Müller & Co AG" --cv cv/data-de.yaml --position "Entwickler"
expect_ok "apply";          D="$TMP/application-mueller-co-ag"
check "apply folder named after the company" '[ -f "$D/main.typ" ] && [ -d "$D/documents" ]'
check "apply copies data and photo" '[ -f "$D/data.yaml" ] && [ -f "$D/photo.svg" ]'
check "apply fills in company, position and language" 'grep -q "company: \"Müller & Co AG\"" "$D/main.typ" && grep -q "position: \"Entwickler\"" "$D/main.typ" && grep -q "lang: \"de\"" "$D/main.typ"'
check "apply enables the photo" 'grep -q "^  photo: path(data.photo)," "$D/main.typ"'
check "apply copies and enables the signature" '[ -f "$D/signature.svg" ] && grep -q "^  signature: image(\"signature.svg\"" "$D/main.typ"'
run apply "Müller & Co AG" --cv cv/data-de.yaml; expect_fail "apply refuses an existing folder"
run apply "X" --cv cv/data-de.yaml --lang xx;     expect_fail "apply rejects an unknown language"
cp cv/data-de.yaml cv/data-es.yaml
run apply "Peñarol Ríos SA" --cv cv/data-es.yaml; expect_ok "apply with Spanish data"
check "apply names the folder without ñ and í" '[ -f "$TMP/application-penarol-rios-sa/main.typ" ]'
check "apply takes Spanish from data-es.yaml" 'grep -q "lang: \"es\"" "$TMP/application-penarol-rios-sa/main.typ"'
run build "$TMP/application-penarol-rios-sa"; expect_ok "a Spanish application builds"
cp "$REPO/examples/worksheet/worksheet.pdf" "$D/documents/diploma.pdf"
sed 's#^    // (title: "Diploma"#    (title: "Diploma"#' "$D/main.typ" > "$D/main.tmp" && mv "$D/main.tmp" "$D/main.typ"
run build "$D";             expect_ok "dossier builds with counted pages"
check "no warnings for a small dossier with text" '! printf "%s" "$OUT" | grep -q "note:"'
OUT="$(SWISS_MAX_MB=0 "$SWISS" build "$D" 2>&1)"; CODE=$?
expect_out "dossier warns about the file size" "many job portals accept only 0 MB"
expect_out "and names the largest document" "documents/diploma.pdf"
OUT="$(SWISS_MAX_MB=5.5 "$SWISS" build "$D" 2>&1)"; CODE=$?
expect_ok "a bad SWISS_MAX_MB does not fail the build"; expect_out "and is named" "SWISS_MAX_MB must be a whole number"
printf '#set page(margin: 0pt)\n#image("photo.svg", width: 100%%)\n' > "$D/scan.typ"
typst compile "$D/scan.typ" "$D/documents/scan.pdf" 2>/dev/null; rm -f "$D/scan.typ"
OUT="$("$SWISS" build "$D" 2>&1)"; CODE=$?
if [ -n "$(command -v pdftotext)" ] || [ "$(uname -s)" = Darwin ]; then
  expect_out "dossier warns about a document without text" "documents/scan.pdf has no text"
else
  printf '  skip  scan warning: no pdftotext\n'
fi
rm -f "$D/documents/scan.pdf"
run __pages "$D"
expect_out "dossier has letter, contents, CV and both diploma pages" '"/main.pdf": 5'
OUT="$(typst compile --font-path "$REPO/fonts" "$D/main.typ" "$TMP/plain.pdf" 2>&1)"; CODE=$?
expect_fail "plain typst without page counts fails";  expect_out "and says why" "swiss build"
cd "$REPO" || exit 1

echo "house style"
HS="$TYPST_PACKAGE_PATH/local/house-style/1.0.0"
run style;                                    expect_ok "style without one";   expect_out "style says how to make one" "swiss style --accent"
run style --accent red;                       expect_fail "style rejects a colour name"
run style --logo "$TMP/nope.svg";             expect_fail "style rejects a missing logo"
run style --lang xx;                          expect_fail "style rejects an unknown language"
run style --region "$(printf 'ch\nzz')";       expect_fail "style rejects a value with a line break"
check "nothing made by failed calls" '[ ! -e "$HS" ]'
run style --accent "#007A5E" --logo "$REPO/examples/poster/logo.svg" --lang de --region ch
expect_ok "style made";                       expect_out "style shows the accent" '#007a5e'
check "style package with logo" '[ -f "$HS/typst.toml" ] && [ -f "$HS/logo.svg" ] && grep -q "logo: path(\"logo.svg\")" "$HS/lib.typ"'
run new letter "$TMP/styled/letter";          expect_ok "new with the style"; expect_out "new names the style" "house style"
check "letter imports the style" 'grep -q "@local/house-style:1.0.0" "$TMP/styled/letter/main.typ" && grep -q "^  tokens: house," "$TMP/styled/letter/main.typ"'
run build "$TMP/styled/letter";               expect_ok "styled letter builds"
run new blank "$TMP/styled/blank";            expect_ok "new blank with the style"
check "commented tokens line becomes the style" '[ "$(grep -c "tokens:" "$TMP/styled/blank/main.typ")" = 1 ]'
run build "$TMP/styled/blank";                expect_ok "styled blank builds"
run new report "$TMP/styled/plain" --no-style
check "--no-style leaves it out" '! grep -q house "$TMP/styled/plain/main.typ"'
cp "$HS/lib.typ" "$TMP/style-before.typ"
printf '#let house = (\n  accnet: red,\n)\n' > "$HS/lib.typ"
run style --lang fr;                          expect_fail "style refuses what the templates refuse"
expect_out "and says why" 'did you mean "accent"'
cp "$TMP/style-before.typ" "$HS/lib.typ"
run style --no-logo --region none;            expect_ok "style drops logo and region"
check "logo and region gone" '[ ! -e "$HS/logo.svg" ] && ! grep -q "region\|logo" "$HS/lib.typ"'
run doctor;                                   expect_out "doctor shows the style" "house-style"
run style --accent "#00bbcc";                 run doctor; expect_out "doctor shows the accent whole" "#00bbcc"
cp "$HS/lib.typ" "$TMP/style-before.typ"
printf '#let house = (accent: rgb("#007a5e"))\n' > "$HS/lib.typ"
run style --lang it;                          expect_fail "style stops when it cannot add a key"
expect_out "and says how the file must look" "closing ) on a line of its own"
check "and puts the file back" 'grep -q "^#let house = (accent" "$HS/lib.typ"'
cp "$TMP/style-before.typ" "$HS/lib.typ"
cd "$TMP" || exit 1
run apply "Lang AG" --cv "$REPO/examples/cv"; expect_ok "apply with a house style"
check "apply takes the house style's language" 'grep -q "lang: \"de\"" "$TMP/application-lang-ag/main.typ"'
cd "$REPO" || exit 1
run style --remove;                           expect_ok "style removed"; expect_out "remove warns" "no longer build"
check "style package gone" '[ ! -e "$HS" ]'
run style --remove;                           expect_fail "nothing to remove"

echo "hardening"
H="$TMP/hard"; mkdir -p "$H/cv"; cp "$REPO/examples/cv/data.yaml" "$REPO/examples/cv/photo.svg" "$H/cv/"
cd "$H" || exit 1
run apply 'Café "Zum Löwen" \ AG' --position 'Dev "x"' --cv cv
expect_ok "apply with quotes and a backslash in the names"
check "the names are escaped Typst strings" 'grep -q "company: \"Café \\\\\"Zum Löwen\\\\\" \\\\\\\\ AG\"" "$H/application-cafe-zum-loewen-ag/main.typ"'
run build "$H/application-cafe-zum-loewen-ag"; expect_ok "and the application builds"
run apply "$(printf 'Two\nLines')" --cv cv; expect_fail "apply refuses a name with a line break"
check "and creates nothing" '[ ! -e "$H/application-two-lines" ]'
printf 'photo: ../secret.txt\n' > "$H/cv/data-x.yaml"; echo secret > "$H/secret.txt"
run apply "Photo AG" --cv cv/data-x.yaml; expect_out "apply leaves a photo outside the CV folder" "outside the CV"
cd "$REPO" || exit 1
check "and does not copy it" '[ ! -e "$H/application-photo-ag/secret.txt" ]'
run new letter "$H/linked"; echo keep > "$H/victim.txt"; ln -s ../victim.txt "$H/linked/main.pdf"
run build "$H/linked";  expect_fail "build refuses a main.pdf that is a link"
check "and leaves its target alone" '[ "$(cat "$H/victim.txt")" = keep ]'
ln -s ../victim.txt "$H/linked/out.pdf"
run build "$H/linked/main.typ" "$H/linked/out.pdf"; expect_fail "build refuses any output that is a link"
ln -s ../victim.txt "$H/linked/main-1.png"
run png "$H/linked";    expect_fail "png refuses a page file that is a link"
check "and the target stays" '[ "$(cat "$H/victim.txt")" = keep ]'
rm "$H/linked/out.pdf" "$H/linked/main-1.png"
(cd "$H/linked" && "$SWISS" upgrade "$H/nothere" --to "$VERSION" >/dev/null 2>&1); CODE=$?
expect_fail "upgrade of a mistyped path fails"
run upgrade "$H/linked" --to '1.0#x'; expect_fail "upgrade refuses a malformed version"
check "and the document is untouched" 'grep -q "@local/swiss:$VERSION" "$H/linked/main.typ"'
rm "$H/linked/main.pdf"
sed 's|^#import "@local/swiss:\([0-9.]*\)"|/* #import "@local/swiss:0.0.1": * */\n#import  "@local/swiss:\1"|' "$H/linked/main.typ" > "$H/x" && mv "$H/x" "$H/linked/main.typ"
run upgrade "$H/linked" --to "$VERSION"; expect_out "upgrade reads the real import, not a comment" "on $VERSION already"
mkdir -p "$H/scan/documents"; cp "$REPO/examples/dossier/documents/reference.pdf" "$H/scan/documents/SCAN.PDF"
run __pages "$H/scan"; expect_out "page counts include upper-case .PDF" '"/documents/SCAN.PDF": 1'

echo "completions"
run completions zsh;   expect_ok "zsh completions"
check "zsh script parses" 'printf "%s\n" "$OUT" | zsh -n 2>/dev/null || ! command -v zsh >/dev/null'
run completions bash;  expect_ok "bash completions"
check "bash script parses" 'printf "%s\n" "$OUT" | bash -n'
check "bash completes templates" 'bash -c "eval \"\$(\"$SWISS\" completions bash)\"; COMP_WORDS=(swiss new c); COMP_CWORD=2; _swiss; printf \"%s \" \"\${COMPREPLY[@]}\"" | grep -q "cv"'
check "bash completes commands" 'bash -c "eval \"\$(\"$SWISS\" completions bash)\"; COMP_WORDS=(swiss bu); COMP_CWORD=1; _swiss; printf \"%s \" \"\${COMPREPLY[@]}\"" | grep -q "build"'
run completions fish;  expect_fail "unknown shell fails"

echo "uninstall"
ln -sfn /somewhere/else "$HOME/.local/bin/swiss"
run uninstall;         expect_ok "uninstall"
check "package link removed" '[ ! -e "$PKG" ] && [ ! -L "$PKG" ]'
check "foreign CLI link kept" '[ "$(readlink "$HOME/.local/bin/swiss")" = "/somewhere/else" ]'
run doctor;            expect_fail "doctor reports the missing package"

echo "releases"
# A library of its own in git, so the tags are known: 1.0.0 released, then
# 1.1.0 in development with another accent colour.
# R is used inside the check '…' conditions.
L="$TMP/lib"; RP="$TMP/release-packages"
# shellcheck disable=SC2034
R="$RP/local/swiss"
mkdir -p "$L" "$TMP/rel"
cp -R "$REPO/bin" "$REPO/src" "$REPO/scaffolds" "$REPO/fonts" "$REPO/lib.typ" "$L/"
sed 's/^version = .*/version = "1.0.0"/' "$REPO/typst.toml" > "$L/typst.toml"
G() { git -C "$1" -c user.name=test -c user.email=test@example.com -c commit.gpgsign=false -c tag.gpgsign=false "${@:2}" >/dev/null 2>&1; }
run_l() { OUT="$(TYPST_PACKAGE_PATH="$RP" SWISS_DEV="" "$L/bin/swiss" "$@" 2>&1 < /dev/null)"; CODE=$?; }
G "$L" init -q && G "$L" add -A && G "$L" commit -q -m one
run_l install --no-bin;  expect_ok "install before the first release"
check "development link" '[ "$(readlink "$R/1.0.0")" = "$L" ]'
G "$L" tag v1.0.0
run_l install --no-bin;  expect_ok "install at the release";      expect_out "says the version is a release" "is a release"
check "the release replaces the development link" '[ -d "$R/1.0.0" ] && [ ! -L "$R/1.0.0" ] && [ -f "$R/1.0.0/.swiss-release" ]'
check "the release can be read by everyone" '[ "$(ls -ld "$R/1.0.0" | cut -c1-10)" = "drwxr-xr-x" ]'
check "the release has the library and starter files, not the tools" '[ -f "$R/1.0.0/lib.typ" ] && [ -f "$R/1.0.0/scaffolds/letter/main.typ" ] && [ ! -e "$R/1.0.0/bin" ] && [ ! -e "$R/1.0.0/fonts" ]'
sed 's/^version = .*/version = "1.1.0"/' "$L/typst.toml" > "$L/t" && mv "$L/t" "$L/typst.toml"
sed 's/accent: rgb("#e2001a")/accent: rgb("#0055a4")/' "$L/src/tokens.typ" > "$L/t" && mv "$L/t" "$L/src/tokens.typ"
printf '\n#let only-new = 1\n' >> "$L/lib.typ"
printf '# Changelog\n\n## Unreleased\n\n- **Look**: the accent is blue,\n  as in the sky.\n- **Look** (poster): posters get a wider margin.\n- A memo template.\n\n## 1.0.0 — 2026-01-01\n\n- **Look**: the first look.\n' > "$L/CHANGELOG.md"
cp -R "$L/scaffolds/letter" "$L/scaffolds/memo"
sed '1s#.*#// swiss:memo — a template that is not released yet#' "$L/scaffolds/letter/main.typ" > "$L/scaffolds/memo/main.typ"
G "$L" add -A && G "$L" commit -q -m two
run_l install --no-bin;  expect_ok "install after the version bump"
check "development link for the new version" '[ "$(readlink "$R/1.1.0")" = "$L" ]'
check "the release stays" '[ -f "$R/1.0.0/.swiss-release" ]'
run_l doctor;            expect_out "doctor lists the releases" "1.0.0 (new documents use 1.0.0)"
run_l new letter "$TMP/rel/letter";            expect_ok "new letter"
expect_out "new names the version" "@local/swiss:1.0.0"
check "new documents import the newest release" 'grep -q "@local/swiss:1.0.0" "$TMP/rel/letter/main.typ"'
run_l new --dev letter "$TMP/rel/letter-dev";  expect_ok "new --dev"
check "--dev imports the development version" 'grep -q "@local/swiss:1.1.0" "$TMP/rel/letter-dev/main.typ"'
OUT="$(TYPST_PACKAGE_PATH="$RP" SWISS_DEV=1 "$L/bin/swiss" new letter "$TMP/rel/letter-env" 2>&1)"
check "SWISS_DEV=1 does the same" 'grep -q "@local/swiss:1.1.0" "$TMP/rel/letter-env/main.typ"'
run_l new memo "$TMP/rel/memo";                expect_ok "new with a template the release does not have"
expect_out "says it uses the development version" "not in release 1.0.0"
check "and imports it" 'grep -q "@local/swiss:1.1.0" "$TMP/rel/memo/main.typ"'
run_l build "$TMP/rel/letter/main.typ" "$TMP/rel/letter.svg";         expect_ok "the release builds"
run_l build "$TMP/rel/letter-dev/main.typ" "$TMP/rel/letter-dev.svg"; expect_ok "the development version builds"
check "the release keeps the old look" 'grep -qi "e2001a" "$TMP/rel/letter.svg" && ! grep -qi "0055a4" "$TMP/rel/letter.svg"'
check "the development version has the new one" 'grep -qi "0055a4" "$TMP/rel/letter-dev.svg"'
# swiss upgrade: from the release to the development version and back.
export TMPDIR="$TMP/tmp"; mkdir -p "$TMPDIR"
# shellcheck disable=SC2034  # used in the check conditions
LT="$TMP/rel/letter/main.typ"
run_l upgrade "$TMP/rel/letter";               expect_ok "upgrade on the newest release"; expect_out "says so" "on 1.0.0 already"
run_l upgrade "$TMP/rel/letter" --dev --check; expect_ok "upgrade --check"
expect_out "names both versions" "on 1.1.0 instead of 1.0.0"
expect_out "finds the changed page" "changed: 1"
expect_out "lists the look change, lines joined" "the accent is blue, as in the sky"
check "leaves out other templates' look changes" '! printf "%s" "$OUT" | grep -q posters'
check "leaves out entries that are not Look" '! printf "%s" "$OUT" | grep -q memo'
check "--check leaves the file as it was" 'grep -q "@local/swiss:1.0.0" "$LT"'
# shellcheck disable=SC2034
CMPD="$(printf '%s\n' "$OUT" | sed -n 's/^  compare: \([^ ]*\).*/\1/p')"
check "writes a comparison image" '[ -f "$CMPD/page-1.png" ] || ! command -v python3 >/dev/null'
mkdir -p "$TMP/rel/letter/other"; cp "$LT" "$TMP/rel/letter/other/main.typ"
run_l upgrade "$TMP/rel/letter" --dev;         expect_ok "upgrade --dev"; expect_out "says what it did" "now imports @local/swiss:1.1.0"
check "the import line moved" 'grep -q "@local/swiss:1.1.0" "$LT"'
check "a document in a subfolder keeps its version" 'grep -q "@local/swiss:1.0.0" "$TMP/rel/letter/other/main.typ"'
rm -rf "$TMP/rel/letter/other"
run_l build "$TMP/rel/letter";                 expect_ok "the upgraded letter builds"
run_l upgrade "$TMP/rel/letter" --to v1.0.0;   expect_ok "upgrade back with --to"; expect_out "names the undone look" "Look changes undone"
check "back on the release" 'grep -q "@local/swiss:1.0.0" "$LT"'
run_l upgrade "$TMP/rel/letter" --to 9.9.9;    expect_fail "upgrade to a version that is not installed"; expect_out "lists the installed ones" "installed: 1.0.0 1.1.0"
run_l upgrade "$TMP/rel/letter" --to 1.0.0 --dev; expect_fail "--to and --dev together"
run_l upgrade "$TMP/rel/letter-dev";           expect_ok "upgrade a document newer than the release"; expect_out "leaves it" "nothing to upgrade"
printf '\n#only-new\n' >> "$TMP/rel/letter-dev/main.typ"
cp "$TMP/rel/letter-dev/main.typ" "$TMP/rel/letter-dev.before"
run_l upgrade "$TMP/rel/letter-dev" --to 1.0.0; expect_fail "upgrade to a version the document does not build on"
expect_out "says where" "only-new"
check "and changes nothing" 'cmp -s "$TMP/rel/letter-dev/main.typ" "$TMP/rel/letter-dev.before"'
run_l upgrade "$TMP/rel/nothing";              expect_fail "upgrade without a document"
run_l completions bash
check "bash completes upgrade options" 'bash -c "eval \"\$(TYPST_PACKAGE_PATH=\"$RP\" \"$L/bin/swiss\" completions bash)\"; COMP_WORDS=(swiss upgrade --c); COMP_CWORD=2; _swiss; printf \"%s \" \"\${COMPREPLY[@]}\"" | grep -q -- "--check"'

# swiss update in a clone: the next release arrives with the pull.
C="$TMP/clone"; RC="$TMP/clone-packages"
git clone -q "$L" "$C" 2>/dev/null
run_c() { OUT="$(TYPST_PACKAGE_PATH="$RC" SWISS_DEV="" "$C/bin/swiss" "$@" 2>&1 < /dev/null)"; CODE=$?; }
run_c install --no-bin;  expect_ok "install in a clone"
G "$L" tag v1.1.0
sed 's/^version = .*/version = "1.2.0"/' "$L/typst.toml" > "$L/t" && mv "$L/t" "$L/typst.toml"
G "$L" commit -q -am three
run_c update;            expect_ok "update";                      expect_out "update installs the new release" "new release: 1.1.0"
check "the new release replaces its development link" '[ -f "$RC/local/swiss/1.1.0/.swiss-release" ] && [ "$(readlink "$RC/local/swiss/1.2.0")" = "$C" ]'
run_c update;            expect_out "update again: nothing new" "up to date"
run_l uninstall;         expect_ok "uninstall with releases"
check "uninstall removes the releases and the link" '[ -z "$(ls -A "$R")" ]'

echo ""
echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
