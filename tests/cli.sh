#!/usr/bin/env bash
# Tests for bin/swiss. Runs in a throw-away HOME and package path, so the
# real installation is never touched.   Usage: tests/cli.sh

set -uo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
SWISS="$REPO/bin/swiss"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/swiss-test.XXXXXX")"
TMP="$(cd -P "$TMP" && pwd)"
trap 'rm -rf "$TMP"' EXIT

export HOME="$TMP/home"
export TYPST_PACKAGE_PATH="$TMP/packages"
export PATH="$HOME/.local/bin:$PATH"
export NO_COLOR=1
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
run ui --bogus;                 expect_fail "ui rejects unknown options"
run ui nowhere/main.typ;        expect_fail "ui refuses a missing file"
"$SWISS" ui "$TMP/docs/cv" --no-open > "$TMP/ui.log" 2>&1 < /dev/null &
UIPID=$!
for _ in $(seq 1 100); do grep -q "http://" "$TMP/ui.log" && break; sleep 0.1; done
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
for f in "$REPO"/tests/options/*.typ; do
  OUT="$(typst compile --root "$REPO" --font-path "$REPO/fonts" "$f" "$TMP/options.pdf" 2>&1)"; CODE=$?
  expect_ok "options: $(basename "$f" .typ)"
  check "options: $(basename "$f" .typ) has no warnings" '[ -z "$OUT" ]'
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
  check "ats: label and text on one line" 'printf "%s\n" "$OUT" | grep -qF "Expert Typesetting"'
  check "ats: no hyphenated line ends" '! printf "%s\n" "$OUT" | grep -q "[a-z]-$"'
fi

bad() { # bad <name> <template call>: an invalid option must fail with a message
  printf '#import "%s/lib.typ": *\n#show: %s\nText\n' "$REPO" "$2" > "$TMP/bad.typ"
  OUT="$(typst compile --root / --font-path "$REPO/fonts" "$TMP/bad.typ" "$TMP/bad.pdf" 2>&1)"; CODE=$?
  expect_fail "rejects $1"
}
bad "cv sidebar side"        'cv.with(data: (name: "X", sidebar: ((title: "A"),)), sidebar: "top")'
bad "cv profile size"        'cv.with(data: (name: "X"), profile-size: "huge")'
bad "cv label columns"       'cv.with(data: (name: "X"), label-columns: 7)'
bad "cv dates"               'cv.with(data: (name: "X"), dates: "left")'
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
cp "$REPO/examples/worksheet/worksheet.pdf" "$D/documents/diploma.pdf"
sed 's#^    // (title: "Diploma"#    (title: "Diploma"#' "$D/main.typ" > "$D/main.tmp" && mv "$D/main.tmp" "$D/main.typ"
run build "$D";             expect_ok "dossier builds with counted pages"
check "no warnings for a small dossier with text" '! printf "%s" "$OUT" | grep -q "note:"'
OUT="$(SWISS_MAX_MB=0 "$SWISS" build "$D" 2>&1)"; CODE=$?
expect_out "dossier warns about the file size" "many job portals accept only 0 MB"
expect_out "and names the largest document" "documents/diploma.pdf"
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

echo ""
echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
