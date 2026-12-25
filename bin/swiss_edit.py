#!/usr/bin/env python3
"""swiss edit — a small terminal editor for typst-swiss documents.

Nano-style keys, Tab completion for the swiss templates, their parameters,
design tokens and the CV's data.yaml, and a build on every save with errors
shown at their line. The completion vocabulary is read from the library
source (lib.typ and the /// doc comments), so it never goes out of date.

Standard library only; works with Python 3.9+ on macOS and Linux.
"""

from __future__ import annotations

import argparse
import curses
import locale
import os
import re
import signal
import subprocess
import sys
import tempfile
import threading
import time
import unicodedata

IDENT = r"[A-Za-z_][\w-]*"
CURSOR = "\x00"  # cursor position inside an inserted snippet
TAB_WIDTH = 4


# ============================================================================
# Library model: functions, parameters and tokens read from the source
# ============================================================================

def skip_string(src: str, i: int) -> int:
    """src[i] == '"': index after the closing quote."""
    i += 1
    while i < len(src) and src[i] != '"':
        i += 2 if src[i] == "\\" else 1
    return i + 1


def skip_comment(src: str, i: int) -> int:
    """At '//' or '/*': index after the comment ('//' stops before the newline)."""
    if src.startswith("//", i):
        j = src.find("\n", i)
        return len(src) if j < 0 else j
    j = src.find("*/", i + 2)
    return len(src) if j < 0 else j + 2


def find_close(src: str, i: int) -> int:
    """Index of the bracket that closes src[i] ('(', '[' or '{').

    Code brackets skip strings and comments. A content block [..] is
    markup: quotes are text there, but '#name(' switches back to code.
    Returns -1 when the bracket is not closed.
    """
    closing = {"(": ")", "[": "]", "{": "}"}
    stack = [src[i]]
    j, n = i + 1, len(src)
    while j < n:
        c = src[j]
        if stack[-1] == "[":  # markup
            if c == "\\":
                j += 2
                continue
            if c == "`":  # raw text: brackets inside do not count
                run = len(src[j:]) - len(src[j:].lstrip("`"))
                end = src.find("`" * run, j + run)
                j = n if end < 0 else end + run
                continue
            if src.startswith("//", j) or src.startswith("/*", j):
                j = skip_comment(src, j)
                continue
            if c == "#":
                m = re.match(r"#[A-Za-z_][\w.-]*", src[j:])
                k = j + (m.end() if m else 1)
                if k < n and src[k] in "({":
                    stack.append(src[k])
                    j = k + 1
                    continue
                j = k
                continue
            if c == "[":
                stack.append("[")
            elif c == "]":
                stack.pop()
                if not stack:
                    return j
            j += 1
            continue
        # code
        if c == '"':
            j = skip_string(src, j)
            continue
        if src.startswith("//", j) or src.startswith("/*", j):
            j = skip_comment(src, j)
            continue
        if c in closing:
            stack.append(c)
        elif c in ")]}":
            stack.pop()
            if not stack:
                return j
        j += 1
    return -1


def matching_close(src: str, i: int) -> int:
    """Index of the bracket closing src[i] (strings and comments skipped)."""
    return find_close(src, i)


def split_top(s: str) -> list:
    """Split at commas that are not nested in brackets, strings or comments."""
    parts, cur, i = [], [], 0
    while i < len(s):
        c = s[i]
        if c == '"':
            j = skip_string(s, i)
            cur.append(s[i:j])
            i = j
            continue
        if s.startswith("//", i) or s.startswith("/*", i):
            i = skip_comment(s, i)
            continue
        if c in "([{":
            j = find_close(s, i)
            j = len(s) - 1 if j < 0 else j
            cur.append(s[i:j + 1])
            i = j + 1
            continue
        if c == ",":
            parts.append("".join(cur))
            cur = []
        else:
            cur.append(c)
        i += 1
    parts.append("".join(cur))
    return [p.strip() for p in parts if p.strip()]


VALUE_TOKEN = re.compile(r'\s*("[^"]*"|[\w.-]+%?(?:\([^)]*\))?)')
# Words in doc comments that name a type rather than a value to insert.
TYPE_WORDS = {"content", "datetime", "string", "str", "int", "float", "bool", "length", "array",
              "dictionary", "image", "color", "function", "markup", "path", "bytes",
              "ratio", "text", "number", "label", "name", "names", "slots"}
# The bare words Typst knows as values; any other word in a doc line describes one.
KNOWN_WORDS = {"none", "auto", "true", "false", "top", "bottom", "left", "right", "center",
               "horizon", "start", "end"}
# A part that begins with one of these describes a value ("a length"), it is none.
PROSE_WORDS = {"a", "an", "the", "any", "array", "list"}


def values_from_doc(desc: str) -> list:
    """`"margin" (default) | "page"` -> ['"margin"', '"page"']."""
    if "|" not in desc:
        return []
    out = []
    for part in desc.split("|"):
        m = VALUE_TOKEN.match(part)
        if not m:
            return []
        v = m.group(1).rstrip(".,;")  # end of a sentence
        if v in TYPE_WORDS or v in PROSE_WORDS or ".." in v:
            continue
        if re.fullmatch(IDENT, v) and v not in KNOWN_WORDS:
            continue  # a word of the description ("amount", "slots"), not a value
        out.append(v)
    return out if len(out) >= 2 else []


# Read once: os.umask() changes it for the whole process, and a build thread
# could start typst in between.
_UMASK = os.umask(0)
os.umask(_UMASK)


def write_file(path, text, newline=None):
    """Replace path with text in one step. The temporary file is new
    (O_EXCL), so a link someone left in the folder is never written
    through; the file keeps its permissions, a new one gets the usual."""
    d = os.path.dirname(os.path.abspath(path))
    os.makedirs(d, exist_ok=True)
    fd, tmp = tempfile.mkstemp(dir=d, prefix="." + os.path.basename(path) + ".", suffix=".tmp")
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline=newline) as f:
            f.write(text)
            f.flush()
            os.fsync(f.fileno())  # on disk before it replaces the file
        try:
            mode = os.stat(path).st_mode & 0o7777
        except OSError:
            mode = 0o666 & ~_UMASK
        os.chmod(tmp, mode)
        os.replace(tmp, path)
    except BaseException:
        try:
            os.unlink(tmp)
        except OSError:
            pass
        raise


class Param:
    def __init__(self, name, default=None, positional=False, variadic=False):
        self.name = name
        self.default = default
        self.positional = positional
        self.variadic = variadic
        self.doc = ""
        self.values = []

    def detail(self) -> str:
        return self.default if self.default is not None else ""


class Func:
    def __init__(self, name, params, doc_lines, module, is_template=False):
        self.name = name
        self.params = params
        self.module = module
        self.is_template = is_template
        self.summary = ""
        self.example = ""   # "/// Example: #name(..)": a call that builds as it is
        self._parse_doc(doc_lines)

    def _parse_doc(self, doc_lines):
        summary = []
        by_name = {p.name: p for p in self.params}
        last = []  # parameters of the previous "- name:" line, for continuation lines
        for raw in doc_lines:
            body = raw.strip()[3:]
            t = body.strip()
            if t.startswith("Example:"):
                self.example = t[len("Example:"):].strip()
                last = []
                continue
            m = re.match(r"^-\s+([\w\-, ]+?)(?::\s*(.*))?$", t)
            if m and all(re.fullmatch(IDENT, n.strip()) for n in m.group(1).split(",")):
                desc = (m.group(2) or "").strip()
                last = []
                for n in m.group(1).split(","):
                    p = by_name.get(n.strip())
                    if p is not None:
                        p.doc = desc
                        p.values = values_from_doc(desc)  # values: first line only
                        last.append(p)
            elif last and t and body.startswith("   "):
                for p in last:  # indented: the description goes on
                    p.doc = (p.doc + " " + t).strip()
            elif t and not t.startswith("#"):
                last = []
                summary.append(t)
        for p in self.params:
            if not p.values and p.default in ("true", "false"):
                p.values = ["true", "false"]
        # the first sentence; "e.g." and "i.e." do not end one
        text = re.sub(r"\b(e\.g|i\.e)\.", "\\1\x00", " ".join(summary))
        first = re.split(r"\.(?:\s|$)", text)[0]
        first = re.sub(r"[\s,:;]*\b(e\.g|i\.e)\x00.*$", "", first).replace("\x00", ".")
        # an example after a colon is the example's, not the summary's
        first = re.sub(r":\s*`(#|[\w-]+\().*$", "", first)
        self.summary = first.strip().rstrip(":").strip() if summary else ""

    @property
    def named(self):
        # settings for people: "(internal)" ones are for other templates,
        # "(old name)" ones only stop the build with the new name
        return [p for p in self.params if not p.positional and not p.variadic
                and not p.doc.startswith(("(internal)", "(old name)"))]

    @property
    def positional(self):
        return [p for p in self.params if p.positional]

    def signature(self) -> str:
        """thesis.with(title:, subtitle:, …)  /  stat(value, label, fill:)"""
        bits = []
        for p in self.params:
            if self.is_template and p.name == "body":
                continue
            if p.variadic:
                bits.append(".." + p.name)
            elif p.positional:
                bits.append(p.name)
        named = [p.name + ":" for p in self.named]
        bits += named[:4]
        if len(named) > 4:
            bits.append("…")
        return "%s%s(%s)" % (self.name, ".with" if self.is_template else "", ", ".join(bits))

    def snippet(self, in_markup: bool) -> str:
        """Text inserted after the function name is completed."""
        pos = [p.name for p in self.positional]
        if self.is_template:
            return self.name + ".with(\n  " + CURSOR + "\n)"
        if pos == ["body"] and not self.named:
            return self.name + "[" + CURSOR + "]"
        if pos == ["body"]:
            return self.name + "(" + CURSOR + ")[]"
        return self.name + "(" + CURSOR + ")"


# A few Typst built-ins that documents use all the time.
BUILTINS = {
    "figure": ("figure(body, caption:, placement:)", "Figure with a caption; floats with placement",
               {"caption": ("", []), "placement": ("auto | top | bottom", ["auto", "top", "bottom", "none"]),
                "kind": ("image | table | raw", ["image", "table", "raw"]), "supplement": ("", []), "gap": ("", [])},
               "figure(" + CURSOR + ", caption: [])"),
    "image": ("image(path, width:, height:, alt:)", "Picture from a file",
              {"width": ("", []), "height": ("", []), "fit": ("", ['"cover"', '"contain"', '"stretch"']),
               "alt": ("text for screen readers (needed for PDF/UA)", [])},
              'image("' + CURSOR + '")'),
    "table": ("table(columns:, ..cells)", "Table; header row with table.header[..]",
              {"columns": ("number or (1fr, auto, ..)", []), "align": ("", []), "inset": ("", []),
               "stroke": ("", []), "fill": ("", [])},
              "table(\n  columns: " + CURSOR + ",\n  table.header[][],\n)"),
    "link": ("link(url)[text]", "Hyperlink", {}, 'link("' + CURSOR + '")[]'),
    "footnote": ("footnote[body]", "Footnote (a sidenote with footnotes: \"margin\")", {}, "footnote[" + CURSOR + "]"),
    "lorem": ("lorem(words)", "Placeholder text", {}, "lorem(" + CURSOR + ")"),
    "pagebreak": ("pagebreak(weak:, to:)", "Start a new page",
                  {"weak": ("", ["true", "false"]), "to": ("", ['"odd"', '"even"'])}, "pagebreak()"),
    "v": ("v(amount)", "Vertical space, e.g. v(8mm); vu(2) uses grid units", {}, "v(" + CURSOR + ")"),
    "h": ("h(amount)", "Horizontal space", {}, "h(" + CURSOR + ")"),
    "grid": ("grid(columns:, ..cells)", "Layout grid; span-row(..) follows the 12 columns",
             {"columns": ("", []), "rows": ("", []), "gutter": ("", []), "column-gutter": ("", []),
              "row-gutter": ("", []), "align": ("", [])},
             "grid(\n  columns: " + CURSOR + ",\n)"),
    "text": ("text(size:, weight:, fill:)[body]", "Styled text",
             {"size": ("", []), "weight": ("", ['"regular"', '"bold"']), "fill": ("", []), "lang": ("", [])},
             "text(" + CURSOR + ")[]"),
    "datetime": ("datetime(year:, month:, day:)", "A date, e.g. for date:",
                 {"year": ("", []), "month": ("", []), "day": ("", [])},
                 "datetime(year: " + CURSOR + ", month: , day: )"),
    "path": ('path("file")', "File path relative to this file (photo, logo, bibliography)", {},
             'path("' + CURSOR + '")'),
    "include": ('include "file.typ"', "Insert another file", {}, 'include "' + CURSOR + '"'),
    "cite": ("cite(<key>)", "Citation; shorter: @key", {}, "cite(<" + CURSOR + ">)"),
    "outline": ("outline()", "Table of contents", {}, "outline()"),
    "emph": ("emph[body]", "Emphasis (accent colour in swiss)", {}, "emph[" + CURSOR + "]"),
    "strong": ("strong[body]", "Bold", {}, "strong[" + CURSOR + "]"),
    "linebreak": ("linebreak()", "Line break (or \\ in text)", {}, "linebreak()"),
}
KEYWORDS = {
    "show": ("show: template.with(..)", "Apply a template to the whole document", "show: "),
    "set": ("set element(..)", "Default settings, e.g. set text(lang: \"de\")", "set "),
    "let": ("let name = value", "Define a variable or function", "let "),
    "import": ('import "@local/swiss:…": *', "Load the swiss library", "import "),
}


def strip_line_comment(line: str) -> str:
    """The line up to a // comment (not one inside a string)."""
    i = 0
    while i < len(line):
        if line[i] == '"':
            i = skip_string(line, i)
            continue
        if line.startswith("//", i):
            return line[:i]
        i += 1
    return line


class Library:
    def __init__(self, repo: str):
        self.repo = repo
        self.funcs = {}
        self.tokens = {}       # key -> (default, doc, subkeys)
        self.version = "0.1.0"
        self.name = "swiss"
        self._load()
        self.languages = self._languages()

    def _languages(self):
        """The languages of this release, as its label tables have them:
        a release without Spanish labels does not offer "es"."""
        try:
            found = re.findall(r"(?m)^  ([a-z]{2}): \(", self._read(os.path.join("src", "i18n.typ")))
        except OSError:
            found = []
        return found or ["en", "de", "fr", "it"]

    def _read(self, rel):
        with open(os.path.join(self.repo, rel), encoding="utf-8") as f:
            return f.read()

    def _load(self):
        toml = self._read("typst.toml")
        m = re.search(r'^version\s*=\s*"([^"]+)"', toml, re.M)
        if m:
            self.version = m.group(1)
        m = re.search(r'^name\s*=\s*"([^"]+)"', toml, re.M)
        if m:
            self.name = m.group(1)
        # import lines only, not the example in the comment at the top
        lib = re.sub(r"(?m)^\s*//.*$", "", self._read("lib.typ"))
        for m in re.finditer(r'#import\s+"([^"]+)"\s*:\s*(\([^)]*\)|[^\n]+)', lib):
            module, names = m.group(1), m.group(2).strip("() \n")
            try:
                src = self._read(module)
            except OSError:
                continue
            stem = os.path.splitext(os.path.basename(module))[0]
            is_tpl_module = "/templates/" in module
            for item in names.split(","):
                item = item.strip()
                if not item:
                    continue
                parts = re.split(r"\s+as\s+", item)
                src_name, name = parts[0], parts[-1]
                f = self._parse_def(src, src_name, name, module)
                if f is not None:
                    f.is_template = is_tpl_module and name == stem
                    self.funcs[name] = f
        self._load_tokens()

    def _parse_def(self, src, src_name, name, module):
        m = re.search(r"^#let\s+" + re.escape(src_name) + r"\s*(\(|=)", src, re.M)
        if not m:
            return None
        lines_before = src[:m.start()].split("\n")[:-1]
        doc = []
        for line in reversed(lines_before):
            if line.strip().startswith("///"):
                doc.insert(0, line)
            else:
                break
        params = []
        if m.group(1) == "(":
            open_i = m.end() - 1
            close_i = matching_close(src, open_i)
            for p in split_top(src[open_i + 1:close_i]):
                p = strip_line_comment(p).strip()
                if not p:
                    continue
                if p.startswith(".."):
                    params.append(Param(p[2:], variadic=True))
                elif ":" in p and re.match(IDENT + r"\s*:", p):
                    key, default = p.split(":", 1)
                    params.append(Param(key.strip(), default=" ".join(default.split())))
                else:
                    params.append(Param(p, positional=True))
        elif not doc:
            return None  # plain values (state, dictionaries) without docs
        return Func(name, params, doc, module)

    def _load_tokens(self):
        try:
            src = self._read("src/tokens.typ")
        except OSError:
            return
        start = src.find("#let defaults = (")
        if start < 0:
            return
        end = matching_close(src, src.index("(", start))
        comment = []
        for line in src[start:end].split("\n")[1:]:
            s = line.strip()
            if s.startswith("//"):
                comment.append(s[2:].strip())
                continue
            m = re.match(r"^\s{2}(" + IDENT + r"):\s*(.*?),?\s*$", line)
            if m:
                key, value = m.group(1), m.group(2)
                sub = re.findall(r"(" + IDENT + r"):", value) if value.startswith("(") else []
                self.tokens[key] = (value, " ".join(comment), sub)
            if not s:
                comment = []
            elif m:
                comment = []

    @property
    def templates(self):
        return [f for f in self.funcs.values() if f.is_template]

    def for_document(self, src: str) -> "Library":
        """The library of the release the document imports: a document on
        swiss 0.3.0 gets the settings of 0.3.0, not those of this version
        (an older template may take unknown settings without a word). This
        library when the document imports it, no release or one that is not
        installed."""
        # an import line of its own: not one in a comment ("//   #import ..")
        m = re.search(r'(?m)^[ \t]*#import\s+"@local/%s:([0-9]+\.[0-9]+\.[0-9]+)"' % re.escape(self.name), src)
        if not m or m.group(1) == self.version:
            return self
        cache = self.__dict__.setdefault("_releases", {})
        if m.group(1) not in cache:
            path = os.path.join(package_dir(), "local", self.name, m.group(1))
            try:
                other = Library(path) if os.path.isfile(os.path.join(path, "lib.typ")) else self
            except (OSError, ValueError):
                other = self
            if other is not self and other.version != m.group(1):
                other = self
            cache[m.group(1)] = other
        return cache[m.group(1)]


def package_dir() -> str:
    """Where Typst keeps packages, as swiss install puts them there."""
    if os.environ.get("TYPST_PACKAGE_PATH"):
        return os.environ["TYPST_PACKAGE_PATH"]
    if sys.platform == "darwin":
        return os.path.expanduser("~/Library/Application Support/typst/packages")
    if os.name == "nt":
        return os.path.join(os.environ.get("APPDATA", ""), "typst", "packages")
    return os.path.join(os.environ.get("XDG_DATA_HOME") or os.path.expanduser("~/.local/share"),
                        "typst", "packages")


def newest_release(name: str):
    """The newest release installed as a frozen copy (the folders swiss
    install marks), the one swiss upgrade moves a document to; None if none."""
    root = os.path.join(package_dir(), "local", name)
    try:
        found = [v for v in os.listdir(root)
                 if re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", v)
                 and os.path.isfile(os.path.join(root, v, ".swiss-release"))]
    except OSError:
        return None
    return max(found, key=lambda v: tuple(int(x) for x in v.split("."))) if found else None


# Header and footer: their slots, and the values the library has for them.
BAND_SLOTS = [("left", "left slot: columns 1–3 (the margin column in report and thesis)"),
              ("middle", "middle slot: the columns between left and right"),
              ("right", "right slot: the outer edge, set flush right"),
              ("first", "true: also on the first page")]
BAND_VALUES = ["logo", "page-number", "page-count", "chapter", "doc-title", "today", "none"]

TOKEN_VALUES = {
    "lang": ['"en"', '"de"', '"fr"', '"it"', '"es"'],
    "region": ["none", '"ch"', '"de"', '"at"', '"fr"', '"it"'],
    "paper": ['"a4"', '"a5"', '"a3"', '"us-letter"'],
    "hyphenate": ["true", "false"],
    "accent": ['rgb("#e2001a")', 'rgb("#0057b8")', 'rgb("#007a5e")', 'rgb("#1b2033")'],
    "figures": ['"proportional"', '"tabular"'],
    "emphasis": ['"accent"', '"bold"'],
    "links": ['"plain"', '"accent"', '"underline"'],
    "marker": ['"–"', '"•"', '"▪"'],
    "strict": ["true", "false"],
}
MARGIN_KEYS = ["left", "right", "top", "bottom", "x", "y", "inside", "outside"]

# Schema of the CV's data.yaml (see docs/templates/cv.md).
YAML_TOP = [
    ("name", "Full name, set large"),
    ("role", "Job title under the name"),
    ("photo", "Image file; enable photo: path(data.photo) in main.typ"),
    ("contact", "Label: value pairs; emails and URLs become links"),
    ("profile", "Short profile, set large"),
    ("profile-title", "Heading of the profile (default depends on lang)"),
    ("sections", "List of sections with title and entries"),
    ("sidebar", "Sections for the narrow column (photo and contact move there too)"),
]
YAML_SECTION = [
    ("title", "Section title (left column)"),
    ("text", "Intro text under the title"),
    ("entries", "List of entries"),
]
YAML_ENTRY = [
    ("date", "Left column, e.g. 08/2021 – now"),
    ("label", "Left column (same as date)"),
    ("title", "Bold line: position, degree, …"),
    ("org", "Grey line: company, school, …"),
    ("location", "Joined to org with a comma"),
    ("level", "Skill level, a whole number from 1 to 5 (squares with skills-style: \"squares\")"),
    ("text", "Paragraph"),
    ("bullets", "List of points"),
    ("tags", "Short tags, joined with ·"),
]
YAML_CONTACT = [(k, "Contact line") for k in
                ("Email", "Phone", "Address", "City", "Web", "LinkedIn", "GitHub", "Languages", "Born",
                 "Nationality")]
YAML_LISTS = {"sections", "sidebar", "entries", "bullets", "tags"}


# ============================================================================
# Context analysis: where is the cursor, what fits there?
# ============================================================================

class Frame:
    def __init__(self, mode, open_, pos, callee=None, path=None):
        self.mode = mode          # "markup" | "code"
        self.open = open_         # None, "[", "(", "{", "line"
        self.pos = pos
        self.callee = callee      # e.g. "thesis.with", "show" for line frames
        self.path = path or []    # dictionary keys, e.g. ["tokens", "size"]
        self.seg_start = pos + 1  # start of the current argument
        self.used = set()         # named arguments already given


LINE_KEYWORDS = {"let", "set", "show", "import", "include", "if", "for", "while"}


def scan(text: str):
    """Bracket/mode stack at the end of `text` plus a state flag:
    None, "string" (index of the quote), "comment", "raw" or "math"."""
    stack = [Frame("markup", None, -1)]
    i, n = 0, len(text)
    state = None

    def push_call(j, name):
        """At text[j] (after '#name' or ')'), push '(' or '[' frames."""
        if j < n and text[j] == "(":
            stack.append(Frame("code", "(", j, callee=name))
            return j + 1
        if j < n and text[j] == "[":
            stack.append(Frame("markup", "[", j, callee=name))
            return j + 1
        return j

    while i < n:
        top = stack[-1]
        c = text[i]
        if top.mode == "markup":
            if c == "\\":
                i += 2
                continue
            if text.startswith("//", i) and (i == 0 or text[i - 1] != ":"):
                j = text.find("\n", i)
                if j < 0:
                    return stack, ("comment", i)
                i = j
                continue
            if text.startswith("/*", i):
                j = text.find("*/", i + 2)
                if j < 0:
                    return stack, ("comment", i)
                i = j + 2
                continue
            if c == "`":
                run = len(re.match(r"`+", text[i:]).group())
                j = text.find("`" * run, i + run)
                if j < 0:
                    return stack, ("raw", i)
                i = j + run
                continue
            if c == "$":
                j = i + 1
                while j < n and text[j] != "$":
                    j += 2 if text[j] == "\\" else 1
                if j >= n:
                    return stack, ("math", i)
                i = j + 1
                continue
            if c == "#":
                m = re.match(IDENT + r"(?:\." + IDENT + r")*", text[i + 1:])
                if m:
                    name = m.group()
                    j = i + 1 + len(name)
                    if name in LINE_KEYWORDS:
                        stack.append(Frame("code", "line", j - 1, callee=name))
                        i = j
                        continue
                    i = push_call(j, name)
                    continue
                nxt = text[i + 1] if i + 1 < n else ""
                if nxt == "{":
                    stack.append(Frame("code", "{", i + 1))
                    i += 2
                    continue
                if nxt in ("(", "["):
                    i = push_call(i + 1, None)
                    continue
                i += 1
                continue
            if c == "]" and top.open == "[":
                stack.pop()
                i += 1
                continue
            i += 1
            continue

        # ---- code mode
        if c == '"':
            j = i + 1
            while j < n and text[j] != '"':
                if text[j] == "\n":
                    break
                j += 2 if text[j] == "\\" else 1
            if j >= n:
                return stack, ("string", i)
            i = j + 1
            continue
        if text.startswith("//", i):
            j = text.find("\n", i)
            if j < 0:
                return stack, ("comment", i)
            i = j
            continue
        if text.startswith("/*", i):
            j = text.find("*/", i + 2)
            if j < 0:
                return stack, ("comment", i)
            i = j + 2
            continue
        if c == "(":
            before = text[max(0, i - 120):i]
            m = re.search(r"(" + IDENT + r"(?:\." + IDENT + r")*)$", before)
            if m:
                stack.append(Frame("code", "(", i, callee=m.group(1)))
            else:
                k = re.search(r"(" + IDENT + r")\s*:\s*$", before)
                path = top.path + [k.group(1)] if k else []
                stack.append(Frame("code", "(", i, path=path))
            i += 1
            continue
        if c == "{":
            stack.append(Frame("code", "{", i))
            i += 1
            continue
        if c == "[":
            m = re.search(r"(" + IDENT + r")$", text[max(0, i - 80):i])
            stack.append(Frame("markup", "[", i, callee=m.group(1) if m else None))
            i += 1
            continue
        if c in ")}":
            want = "(" if c == ")" else "{"
            if top.open == want:
                stack.pop()
                parent = stack[-1]
                if parent.mode == "markup" and i + 1 < n and text[i + 1] == "[":
                    stack.append(Frame("markup", "[", i + 1, callee=top.callee))
                    i += 2
                    continue
            i += 1
            continue
        if c == "," and top.open in ("(", "{"):
            top.seg_start = i + 1
        elif c == ":" and top.open == "(":
            m = re.fullmatch(r"\s*(" + IDENT + r")\s*", text[top.seg_start:i])
            if m:
                top.used.add(m.group(1))
        elif c == "\n" and top.open == "line":
            stack.pop()
        i += 1
    return stack, (None, -1)


def names_after(text: str) -> set:
    """Named arguments after the cursor, up to the end of the current call."""
    used, depth, i = set(), 0, 0
    seg = 0
    while i < len(text):
        c = text[i]
        if c == '"':
            i = skip_string(text, i)
            continue
        if text.startswith(("//", "/*"), i):
            j = skip_comment(text, i)
            if text[seg:i].strip() == "":
                seg = j  # a comment before the name is not part of it
            i = j
            continue
        if c in "([{":
            depth += 1
        elif c in ")]}":
            if depth == 0:
                break
            depth -= 1
        elif c == "," and depth == 0:
            seg = i + 1
        elif c == ":" and depth == 0:
            m = re.fullmatch(r"\s*(" + IDENT + r")\s*", text[seg:i])
            if m:
                used.add(m.group(1))
        i += 1
    return used


class Item:
    def __init__(self, label, insert, kind, detail="", doc="", chain=False):
        self.label = label
        self.insert = insert      # may contain CURSOR
        self.kind = kind          # template, function, param, value, token, key, keyword
        self.detail = detail
        self.doc = doc
        self.chain = chain        # open the value list right after inserting


class Context:
    def __init__(self, kind, prefix="", start=0, func=None, items=None, info=""):
        self.kind = kind
        self.prefix = prefix
        self.start = start        # column where the replaced text starts
        self.func = func
        self.items = items or []
        self.info = info


def callee_func(lib: Library, callee):
    if not callee:
        return None, None
    parts = callee.split(".")
    if parts[-1] == "with" and len(parts) > 1:
        parts = parts[:-1]
    name = parts[-1]
    if name in lib.funcs:
        return name, lib.funcs[name]
    return name, None


def func_items(lib: Library, in_markup: bool, templates_only=False):
    items = []
    for f in sorted(lib.funcs.values(), key=lambda f: (not f.is_template, f.name)):
        if templates_only and not f.is_template:
            continue
        if f.is_template and in_markup:
            ins = "show: " + f.snippet(in_markup)
        else:
            ins = f.snippet(in_markup)
        kind = "template" if f.is_template else "function"
        items.append(Item(f.name, ins, kind, f.signature(), f.summary))
    if not templates_only:
        for name, (sig, doc, _params, snip) in sorted(BUILTINS.items()):
            items.append(Item(name, snip, "typst", sig, doc))
        if in_markup:
            for name, (sig, doc, snip) in KEYWORDS.items():
                items.append(Item(name, snip, "keyword", sig, doc))
    return items


def param_items(lib, fname, func, used, add_comma):
    items = []
    tail = "," if add_comma else ""
    if func is not None:
        for p in func.named:
            if p.name in used:
                continue
            items.append(Item(p.name, p.name + ": " + CURSOR + tail, "param", p.detail(), p.doc,
                              chain=bool(p.values)))
    elif fname in BUILTINS:
        for name, (doc, values) in BUILTINS[fname][2].items():
            if name not in used:
                items.append(Item(name, name + ": " + CURSOR + tail, "param", "", doc, chain=bool(values)))
    return items


def value_items(lib, fname, func, pname, path):
    values, doc = [], ""
    if func is not None:
        for p in func.params:
            if p.name == pname:
                values, doc = p.values, p.doc
    elif fname in BUILTINS and pname in BUILTINS[fname][2]:
        doc, values = BUILTINS[fname][2][pname]
    if path == ["tokens"]:
        values = TOKEN_VALUES.get(pname, [])
        if pname == "lang":
            values = ['"%s"' % lang for lang in lib.languages]
        doc = lib.tokens.get(pname, ("", "", []))[1]
    if path in (["header"], ["footer"]):
        values = ["true", "false"] if pname == "first" else BAND_VALUES
        doc = dict(BAND_SLOTS).get(pname, "")
    return [Item(v, v, "value", "", doc) for v in values]


def token_items(lib, path, used, add_comma):
    tail = "," if add_comma else ""
    if path in (["header"], ["footer"]):
        return [Item(k, k + ": " + CURSOR + tail, "token", "", doc, chain=True)
                for k, doc in BAND_SLOTS if k not in used]
    if path == ["tokens"]:
        out = []
        for key, (default, doc, sub) in lib.tokens.items():
            if key in used:
                continue
            if sub:
                out.append(Item(key, key + ": (" + CURSOR + ")" + tail, "token", default, doc))
            else:
                out.append(Item(key, key + ": " + CURSOR + tail, "token", default, doc,
                                chain=key in TOKEN_VALUES))
        return out
    if len(path) == 2 and path[0] == "tokens":
        key = path[1]
        if key == "margin":
            subs = MARGIN_KEYS
        else:
            subs = lib.tokens.get(key, ("", "", []))[2]
        return [Item(s, s + ": " + CURSOR, "token", "", "%s.%s" % (key, s)) for s in subs if s not in used]
    return []


def analyze_typ(lib: Library, lines: list, row: int, col: int) -> Context:
    first = max(0, row - 400)
    before = "\n".join(lines[first:row] + [lines[row][:col]])
    after = "\n".join([lines[row][col:]] + lines[row + 1:row + 200])
    stack, (state, spos) = scan(before)
    top = stack[-1]
    line_before = lines[row][:col]

    # ---- inside a string: values like "margin", or the import path
    if state == "string":
        quote_col = col - (len(before) - spos)
        prefix = before[spos:]
        if top.open == "line" and top.callee == "import":
            ins = '"@local/%s:%s": *' % (lib.name, lib.version)
            return Context("import", prefix, quote_col,
                           items=[Item(ins, ins, "value", "", "Import every swiss function")])
        if top.open == "(":
            seg = before[top.seg_start:spos]
            m = re.fullmatch(r"\s*(" + IDENT + r")\s*:\s*", seg)
            if m:
                fname, func = callee_func(lib, top.callee)
                items = [it for it in value_items(lib, fname, func, m.group(1), top.path)
                         if it.label.startswith('"')]
                return Context("value", prefix, quote_col, func, items)
        return Context("none")
    if state in ("comment", "raw", "math"):
        return Context("none")

    m = re.search(IDENT + r"$", line_before)
    prefix = m.group() if m else ""
    start = col - len(prefix)
    char_before = line_before[start - 1] if start > 0 else ""

    # ---- markup: "#name"
    if top.mode == "markup":
        if char_before == "#":
            return Context("hash", prefix, start, items=func_items(lib, True))
        return Context("none", info=_frame_info(lib, stack, before, lines[row][col:]))

    # ---- #show: template
    if top.open == "line":
        rest = before[top.pos + 1:]
        if top.callee == "show" and re.fullmatch(r"\s*:\s*(?:" + IDENT + r")?", rest):
            return Context("show", prefix, start, items=func_items(lib, False, templates_only=True))
        if top.callee == "import" and re.fullmatch(r"\s*", rest[:len(rest) - len(prefix)]):
            ins = '"@local/%s:%s": *' % (lib.name, lib.version)
            return Context("import", prefix, start, items=[Item(ins, ins, "value", "", "Import the library")])
        if prefix:
            return Context("code", prefix, start, items=func_items(lib, False))
        return Context("none")

    # ---- inside ( … ): parameters, token keys, values
    if top.open == "(":
        seg = before[top.seg_start:len(before) - len(prefix)]
        fname, func = callee_func(lib, top.callee)
        used = top.used | names_after(after)
        multiline = before[top.pos + 1:top.pos + 2] == "\n" or "\n" in before[top.pos + 1:]
        add_comma = multiline and lines[row][col:].strip() == ""
        info = _frame_info(lib, stack, before, lines[row][col:])
        if seg.strip() == "":
            if top.callee:
                items = param_items(lib, fname, func, used, add_comma)
            else:
                items = token_items(lib, top.path, used, add_comma)
            if prefix:
                items += func_items(lib, False)
            return Context("params", prefix, start, func, items, info)
        m = re.fullmatch(r"\s*(" + IDENT + r")\s*:\s*", seg)
        if m:
            items = value_items(lib, fname, func, m.group(1), top.path if not top.callee else [])
            if prefix:
                items += func_items(lib, False)
            return Context("value", prefix, start, func, items, info)
        if prefix:
            return Context("code", prefix, start, func, func_items(lib, False), info)
        return Context("none", info=info)

    if prefix:
        return Context("code", prefix, start, items=func_items(lib, False))
    return Context("none")


def _frame_info(lib, stack, before, line_rest=""):
    """Description of the call (and argument) the cursor is in."""
    for fr in reversed(stack):
        if fr.open == "(" and fr.callee:
            fname, func = callee_func(lib, fr.callee)
            seg = before[fr.seg_start:] + line_rest
            m = re.match(r"\s*(" + IDENT + r")\s*:", seg)
            if func is not None:
                if m:
                    for p in func.params:
                        if p.name == m.group(1):
                            return "%s: %s" % (p.name, p.doc or p.detail() or "")
                return "%s — %s" % (func.signature(), func.summary)
            if fname in BUILTINS:
                return "%s — %s" % BUILTINS[fname][:2]
            return ""
        if fr.open == "(" and fr.path and fr.path[0] == "tokens":
            if len(fr.path) == 1:
                seg = before[fr.seg_start:] + line_rest
                m = re.match(r"\s*(" + IDENT + r")\s*:", seg)
                if m and m.group(1) in lib.tokens:
                    d = lib.tokens[m.group(1)]
                    return "%s: %s (default %s)" % (m.group(1), d[1], d[0])
                return "tokens: design overrides, merged over the defaults"
        if fr.mode == "markup" and fr.callee:
            fname, func = callee_func(lib, fr.callee)
            if func is not None:
                return "%s — %s" % (func.signature(), func.summary)
    return ""


def analyze_yaml(lines: list, row: int, col: int) -> Context:
    line = lines[row][:col]
    m = re.match(r"^(\s*)(- )?([\w-]*)$", line)
    if not m:
        return Context("none")
    prefix = m.group(3)
    key_indent = len(m.group(1)) + (2 if m.group(2) else 0)
    path, cur = [], key_indent
    for r in range(row - 1, -1, -1):
        mm = re.match(r"^(\s*)(- )?([\w-]+):", lines[r])
        if not mm:
            continue
        k_ind = len(mm.group(1)) + (2 if mm.group(2) else 0)
        if k_ind < cur:
            path.insert(0, mm.group(3))
            cur = k_ind
            if cur == 0:
                break
    if not path:
        keys = YAML_TOP
    elif path[-1] in ("sections", "sidebar"):
        keys = YAML_SECTION
    elif "entries" in path and path[-1] not in ("bullets", "tags"):
        keys = YAML_ENTRY
    elif path[-1] == "contact":
        keys = YAML_CONTACT
    else:
        return Context("none")
    pad = " " * (key_indent + 2)
    items = []
    for k, doc in keys:
        if k in YAML_LISTS:
            ins = k + ":\n" + pad + "- " + CURSOR
        elif k == "contact":
            ins = k + ":\n" + pad + CURSOR
        else:
            ins = k + ": " + CURSOR
        items.append(Item(k, ins, "key", "", doc))
    return Context("yaml", prefix, col - len(prefix), items=items)


def filter_items(items: list, prefix: str) -> list:
    p = prefix.lower().lstrip('"')
    first = [it for it in items if it.label.lower().lstrip('"').startswith(p)]
    rest = [it for it in items if it not in first and len(p) >= 2 and p in it.label.lower()]
    seen, out = set(), []
    for it in first + rest:
        if (it.label, it.kind) not in seen:
            seen.add((it.label, it.kind))
            out.append(it)
    return out


# ============================================================================
# Display helpers
# ============================================================================

def char_width(ch: str) -> int:
    if unicodedata.combining(ch):
        return 0
    return 2 if unicodedata.east_asian_width(ch) in ("W", "F") else 1


def col_of(line: str, idx: int) -> int:
    """Display column of character index idx."""
    c = 0
    for ch in line[:idx]:
        c = c + TAB_WIDTH - c % TAB_WIDTH if ch == "\t" else c + char_width(ch)
    return c


def idx_of(line: str, target: int) -> int:
    """Character index closest to display column target."""
    c = 0
    for i, ch in enumerate(line):
        w = TAB_WIDTH - c % TAB_WIDTH if ch == "\t" else char_width(ch)
        if c + w > target:
            return i
        c += w
    return len(line)


TYP_RULES = [
    ("comment", re.compile(r"(?<!:)//.*$")),
    ("string", re.compile(r'"(?:[^"\\]|\\.)*"?')),
    ("func", re.compile(r"#" + IDENT + r"(?:\." + IDENT + r")*")),
    ("call", re.compile(r"\b" + IDENT + r"(?=[(\[])")),
    ("key", re.compile(r"(?<![\w-])" + IDENT + r"(?=\s*:(?!/))")),
    ("label", re.compile(r"<[\w:.-]+>|@[\w:.-]+")),
]
YAML_RULES = [
    ("comment", re.compile(r"(?:^|\s)#.*$")),
    ("bullet", re.compile(r"^\s*-(?=\s)")),
    ("key", re.compile(r"^(\s*-?\s*)?[\w-]+(?=:)")),
]


def highlight(line: str, ft: str) -> list:
    """List of (start, end, kind) spans; earlier rules win."""
    spans = []
    taken = [False] * len(line)
    if ft == "typ" and re.match(r"^\s*=+\s", line):
        return [(0, len(line), "heading")]
    for kind, rx in (TYP_RULES if ft == "typ" else YAML_RULES):
        for m in rx.finditer(line):
            s, e = m.span()
            if kind == "key" and ft == "yaml" and m.group(1):
                s += len(m.group(1))
            if s >= e or any(taken[s:e]):
                continue
            for k in range(s, e):
                taken[k] = True
            spans.append((s, e, kind))
    return sorted(spans)


# ============================================================================
# Editor
# ============================================================================

HELP = [
    ("Ctrl+S", "save (and build the PDF)"),
    ("Ctrl+Q / Ctrl+X", "quit (twice to discard changes)"),
    ("Tab", "complete: functions after #, parameters in ( ), values after name:"),
    ("Shift+Tab", "remove two spaces of indentation"),
    ("Esc", "close the completion list"),
    ("Ctrl+F / Ctrl+W", "find (Ctrl+F again: next match)"),
    ("Ctrl+G", "go to line"),
    ("Ctrl+Z / Ctrl+Y", "undo / redo"),
    ("Ctrl+K / Ctrl+U", "cut line(s) / paste"),
    ("Ctrl+D", "duplicate line"),
    ("Ctrl+O", "open the PDF"),
    ("Ctrl+N", "jump to the next build error"),
    ("Ctrl+A / Ctrl+E", "start / end of line"),
    ("F1", "this help"),
]
BAR = [("^S", "Save"), ("^Q", "Quit"), ("Tab", "Complete"), ("^F", "Find"), ("^G", "Line"),
       ("^Z", "Undo"), ("^K", "Cut"), ("^U", "Paste"), ("^O", "PDF"), ("^N", "Error"), ("F1", "Help")]


# Arrow keys etc. when the terminal sends ANSI sequences curses does not map.
ESC_KEYS = {
    "[A": curses.KEY_UP, "[B": curses.KEY_DOWN, "[C": curses.KEY_RIGHT, "[D": curses.KEY_LEFT,
    "OA": curses.KEY_UP, "OB": curses.KEY_DOWN, "OC": curses.KEY_RIGHT, "OD": curses.KEY_LEFT,
    "[H": curses.KEY_HOME, "[F": curses.KEY_END, "OH": curses.KEY_HOME, "OF": curses.KEY_END,
    "[1~": curses.KEY_HOME, "[4~": curses.KEY_END, "[3~": curses.KEY_DC,
    "[5~": curses.KEY_PPAGE, "[6~": curses.KEY_NPAGE, "[Z": curses.KEY_BTAB, "OP": curses.KEY_F1,
}


def ctrl(c: str) -> str:
    return chr(ord(c.upper()) - 64)


_PAGE_COUNTS: dict = {}


def page_inputs(source: str, root: str, repo: str) -> list:
    """typst arguments with the page counts of the PDFs next to a document
    that uses the dossier template (typst cannot count PDF pages itself).
    Counted by `swiss __pages`, again only when a PDF changes."""
    try:
        with open(source, encoding="utf-8") as f:
            # calls the template (dossier.with( or dossier(), as swiss build checks
            if not re.search(r"dossier(\.with)?\s*\(", f.read()):
                return []
    except OSError:
        return []
    folder = os.path.dirname(os.path.abspath(source))
    out_pdf = os.path.splitext(os.path.abspath(source))[0] + ".pdf"
    sig = []
    for dirpath, dirnames, files in os.walk(folder):
        dirnames[:] = [d for d in dirnames if not d.startswith(".")]
        if dirpath[len(folder):].count(os.sep) >= 4:
            dirnames[:] = []
        for n in files:
            p = os.path.join(dirpath, n)
            # regular files only, as swiss __pages counts them (find -type f)
            if n.lower().endswith(".pdf") and p != out_pdf and os.path.isfile(p) and not os.path.islink(p):
                try:
                    st = os.stat(p)
                except OSError:
                    continue
                sig.append((p, st.st_mtime_ns, st.st_size))
    key = (folder, root, tuple(sorted(sig)))
    if key not in _PAGE_COUNTS:
        try:
            p = subprocess.run([os.path.join(repo, "bin", "swiss"), "__pages", folder, root, out_pdf],
                               capture_output=True, text=True, timeout=300)
            counts = p.stdout.strip() if p.returncode == 0 else "{}"
        except (OSError, subprocess.TimeoutExpired):
            counts = "{}"
        _PAGE_COUNTS.clear()
        _PAGE_COUNTS[key] = counts
    return ["--input", "swiss-pages=" + _PAGE_COUNTS[key]]


class Editor:
    def __init__(self, path, lib, fonts=None, build=True):
        self.path = os.path.abspath(path)
        self.ft = "yaml" if path.endswith((".yaml", ".yml")) else "typ"
        self.lib = lib
        self.fonts = fonts
        self.build_enabled = build and self.ft in ("typ", "yaml")
        self.crlf = False
        self.lines = [""]
        self.load()
        self.saved = list(self.lines)
        self.cy = self.cx = 0
        self.top = 0
        self.hscroll = 0
        self.want = None
        self.undo_stack, self.redo_stack = [], []
        self.last_kind, self.last_time = None, 0.0
        self.cutbuf, self.last_cut = [], False
        self.popup = None
        self.ctx = Context("none")
        self.msg, self.msg_time = "", 0.0
        self.quit_armed = False
        self.search = ""
        self.build_lock = threading.Lock()
        self.build_state = None      # None | "running" | "ok" | "error"
        self.build_info = ""
        self.errors = []             # (row, col, message) in this file
        self.build_pending = False
        self.screen = None
        self.overwrite_armed = False  # the file changed on disk: Ctrl+S again overwrites

    # ---- file -----------------------------------------------------------------
    def load(self):
        if os.path.exists(self.path):
            with open(self.path, encoding="utf-8", newline="") as f:
                text = f.read()
            # the line ending most lines have; a mix is said on the first save
            crlf = text.count("\r\n")
            lf = text.count("\n") - crlf
            self.crlf = crlf > lf
            self.mixed_eol = bool(crlf and lf)
            text = text.replace("\r\n", "\n")
            if text.endswith("\n"):
                text = text[:-1]
            self.lines = text.split("\n")
        self.disk = self.disk_sig()

    def disk_sig(self):
        """What the file on disk looks like: changed by another program?"""
        try:
            st = os.stat(self.path)
            return (st.st_mtime_ns, st.st_size)
        except OSError:
            return None

    def save(self):
        if self.disk != self.disk_sig() and not self.overwrite_armed:
            self.overwrite_armed = True
            return self.flash("changed on disk since it was opened — Ctrl+S again overwrites")
        self.overwrite_armed = False
        text = "\n".join(self.lines) + "\n"
        if self.crlf:
            text = text.replace("\n", "\r\n")
        try:
            # through a link into the file it points to, which keeps the link
            write_file(os.path.realpath(self.path), text, newline="")
        except OSError as e:
            return self.flash("not saved: %s" % (e.strerror or e))
        self.saved = list(self.lines)
        self.disk = self.disk_sig()
        if getattr(self, "mixed_eol", False):
            self.mixed_eol = False
            self.flash("saved %s; mixed line endings are now all %s"
                       % (os.path.basename(self.path), "CRLF" if self.crlf else "LF"))
        else:
            self.flash("saved %s" % os.path.basename(self.path))
        self.start_build()

    @property
    def modified(self):
        return self.lines != self.saved

    # ---- build ----------------------------------------------------------------
    def build_target(self):
        if self.ft == "typ":
            return self.path
        d, base = os.path.dirname(self.path), os.path.basename(self.path)
        try:
            for name in sorted(os.listdir(d)):
                if name.endswith(".typ"):
                    with open(os.path.join(d, name), encoding="utf-8", errors="replace") as f:
                        if '"%s"' % base in f.read():
                            return os.path.join(d, name)
        except OSError:
            pass
        main = os.path.join(d, "main.typ")
        return main if os.path.exists(main) else None

    def start_build(self):
        if not self.build_enabled:
            return
        with self.build_lock:
            if self.build_state == "running":
                self.build_pending = True
                return
            self.build_state = "running"
        threading.Thread(target=self._build, daemon=True).start()

    def _build(self):
        # whatever goes wrong, the build ends and the next save builds again
        try:
            self._compile()
        except Exception as e:
            with self.build_lock:
                self.build_state, self.build_info, self.errors = "error", "build failed: %s" % e, []
        finally:
            with self.build_lock:
                if self.build_state == "running":
                    self.build_state = "error"
                again = self.build_pending
                self.build_pending = False
            if again:
                self.start_build()

    def _compile(self):
        target = self.build_target()
        if target is None:
            with self.build_lock:
                self.build_state, self.build_info = "error", "no .typ file uses %s" % os.path.basename(self.path)
            return
        cmd = ["typst", "compile", "--diagnostic-format", "short"]
        if self.fonts:
            cmd += ["--font-path", self.fonts]
        repo = os.path.realpath(self.lib.repo)
        root = os.path.dirname(os.path.abspath(target))
        if os.path.realpath(target).startswith(repo + os.sep):
            cmd += ["--root", repo]
            root = repo
        cmd += page_inputs(target, root, repo)
        cmd.append(target)
        t0 = time.time()
        try:
            p = subprocess.run(cmd, capture_output=True, encoding="utf-8", errors="replace",
                               timeout=120, cwd=os.path.dirname(target))
            out, code = p.stderr + p.stdout, p.returncode
        except FileNotFoundError:
            out, code = "typst not found", 1
        except OSError as e:
            out, code = "cannot start typst: %s" % (e.strerror or e), 1
        except subprocess.TimeoutExpired:
            out, code = "build timed out", 1
        errors, first = [], ""
        me = os.path.realpath(self.path)
        for line in out.splitlines():
            m = re.match(r"^(.*?):(\d+):(\d+): error: (.*)$", line)
            if m:
                f = os.path.realpath(os.path.join(os.path.dirname(target), m.group(1)))
                if f == me:
                    errors.append((int(m.group(2)) - 1, int(m.group(3)) - 1, m.group(4)))
                if not first:
                    first = "%s:%s: %s" % (os.path.basename(m.group(1)), m.group(2), m.group(4))
            elif line.startswith("error:") and not first:
                first = line[6:].strip()
        with self.build_lock:
            self.errors = errors
            if code == 0:
                self.build_state = "ok"
                pdf = os.path.splitext(os.path.basename(target))[0] + ".pdf"
                self.build_info = "%s  %.1f s" % (pdf, time.time() - t0)
            else:
                self.build_state = "error"
                if first:
                    self.build_info = first
                elif out.strip():
                    self.build_info = out.strip().splitlines()[-1]
                else:
                    self.build_info = "build failed"

    def open_pdf(self):
        target = self.build_target()
        if not target:
            return self.flash("nothing to open")
        pdf = os.path.splitext(target)[0] + ".pdf"
        if not os.path.exists(pdf):
            return self.flash("no PDF yet — save with Ctrl+S first")
        opener = "open" if sys.platform == "darwin" else "xdg-open"
        try:
            subprocess.Popen([opener, pdf], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            self.flash("opened %s" % os.path.basename(pdf))
        except OSError:
            self.flash("cannot open %s" % pdf)

    def next_error(self):
        if not self.errors:
            return self.flash("no errors in this file" if self.build_state != "error" else self.build_info)
        after = [e for e in self.errors if (e[0], e[1]) > (self.cy, self.cx)]
        row, col, msg = (after or self.errors)[0]
        self.cy = min(row, len(self.lines) - 1)
        self.cx = min(col, len(self.lines[self.cy]))
        self.flash(msg)

    # ---- undo -----------------------------------------------------------------
    def snapshot(self, kind):
        now = time.time()
        if kind == "type" and self.last_kind == "type" and now - self.last_time < 1.0:
            self.last_time = now
            return
        self.undo_stack.append((list(self.lines), self.cy, self.cx))
        if len(self.undo_stack) > 1000:
            self.undo_stack.pop(0)
        self.redo_stack.clear()
        self.last_kind, self.last_time = kind, now

    def undo(self):
        if not self.undo_stack:
            return self.flash("nothing to undo")
        self.redo_stack.append((list(self.lines), self.cy, self.cx))
        self.lines, self.cy, self.cx = self.undo_stack.pop()
        self.last_kind = None

    def redo(self):
        if not self.redo_stack:
            return self.flash("nothing to redo")
        self.undo_stack.append((list(self.lines), self.cy, self.cx))
        self.lines, self.cy, self.cx = self.redo_stack.pop()
        self.last_kind = None

    # ---- editing ----------------------------------------------------------------
    def insert(self, text, kind="type", snap=True):
        if snap:
            self.snapshot(kind)
        line = self.lines[self.cy]
        head, tail = line[:self.cx], line[self.cx:]
        parts = text.split("\n")
        if len(parts) == 1:
            self.lines[self.cy] = head + text + tail
            self.cx += len(text)
        else:
            self.lines[self.cy] = head + parts[0]
            new = parts[1:]
            new[-1] = new[-1] + tail
            self.lines[self.cy + 1:self.cy + 1] = new
            self.cy += len(parts) - 1
            self.cx = len(parts[-1])
        self.want = None

    def insert_snippet(self, text):
        indent = re.match(r"\s*", self.lines[self.cy]).group()
        text = text.replace("\n", "\n" + indent)
        pos = text.find(CURSOR)
        text = text.replace(CURSOR, "")
        self.insert(text, snap=False)
        if pos >= 0:
            back = text[pos:]
            # move the cursor back over the text after the marker
            for _ in range(len(back)):
                self.move_left()

    def newline(self):
        line = self.lines[self.cy]
        indent = re.match(r"\s*", line).group()
        before, after = line[:self.cx], line[self.cx:]
        opener = before.rstrip()[-1:] if before.rstrip() else ""
        if self.ft == "yaml":
            m = re.match(r"^(\s*)(- )?", before)
            if before.rstrip().endswith(":"):
                key = re.search(r"([\w-]+):\s*$", before)
                pad = indent + ("    " if m.group(2) else "  ")
                dash = "- " if key and key.group(1) in YAML_LISTS else ""
                return self.insert("\n" + pad + dash, kind="newline")
            if m.group(2):
                if re.match(r"^\s*- [\w-]+:", before):
                    return self.insert("\n" + m.group(1) + "  ", kind="newline")  # more keys of the item
                if before.strip() == "-":
                    self.lines[self.cy] = line[:len(m.group(1))] + after  # empty item: end the list
                    self.cx = len(m.group(1))
                    return
                return self.insert("\n" + m.group(1) + "- ", kind="newline")  # next list item
            return self.insert("\n" + indent, kind="newline")
        if opener in "([{" and opener and after[:1] == {"(": ")", "[": "]", "{": "}"}[opener]:
            self.insert("\n" + indent + "  " + "\n" + indent, kind="newline")
            self.cy -= 1
            self.cx = len(indent) + 2
            return
        if opener in ("(", "[", "{") and opener:
            return self.insert("\n" + indent + "  ", kind="newline")
        self.insert("\n" + indent, kind="newline")

    def backspace(self):
        if self.cx > 0:
            self.snapshot("type")
            line = self.lines[self.cy]
            n = 1
            if line[:self.cx].strip(" ") == "" and self.cx >= 2 and self.cx % 2 == 0:
                n = 2  # one indentation step of spaces; a tab is one character
            self.lines[self.cy] = line[:self.cx - n] + line[self.cx:]
            self.cx -= n
        elif self.cy > 0:
            self.snapshot("join")
            prev = self.lines[self.cy - 1]
            self.lines[self.cy - 1] = prev + self.lines[self.cy]
            del self.lines[self.cy]
            self.cy -= 1
            self.cx = len(prev)
        self.want = None

    def delete(self):
        line = self.lines[self.cy]
        if self.cx < len(line):
            self.snapshot("type")
            self.lines[self.cy] = line[:self.cx] + line[self.cx + 1:]
        elif self.cy < len(self.lines) - 1:
            self.snapshot("join")
            self.lines[self.cy] = line + self.lines[self.cy + 1]
            del self.lines[self.cy + 1]

    def dedent(self):
        line = self.lines[self.cy]
        n = min(2, len(line) - len(line.lstrip(" ")))
        if n:
            self.snapshot("indent")
            self.lines[self.cy] = line[n:]
            self.cx = max(0, self.cx - n)

    def cut_line(self):
        self.snapshot("cut")
        if not self.last_cut:
            self.cutbuf = []
        self.cutbuf.append(self.lines[self.cy])
        if len(self.lines) > 1:
            del self.lines[self.cy]
            self.cy = min(self.cy, len(self.lines) - 1)
        else:
            self.lines[0] = ""
        self.cx = 0

    def paste_lines(self):
        if not self.cutbuf:
            return self.flash("nothing cut yet")
        self.snapshot("paste")
        self.lines[self.cy:self.cy] = list(self.cutbuf)
        self.cy += len(self.cutbuf)
        self.cx = 0

    def duplicate(self):
        self.snapshot("dup")
        self.lines.insert(self.cy + 1, self.lines[self.cy])
        self.cy += 1

    # ---- movement -------------------------------------------------------------
    def move_left(self):
        if self.cx > 0:
            self.cx -= 1
        elif self.cy > 0:
            self.cy -= 1
            self.cx = len(self.lines[self.cy])
        self.want = None

    def move_right(self):
        if self.cx < len(self.lines[self.cy]):
            self.cx += 1
        elif self.cy < len(self.lines) - 1:
            self.cy += 1
            self.cx = 0
        self.want = None

    def move_vert(self, d):
        if self.want is None:
            self.want = col_of(self.lines[self.cy], self.cx)
        self.cy = max(0, min(len(self.lines) - 1, self.cy + d))
        self.cx = idx_of(self.lines[self.cy], self.want)

    def word_move(self, d):
        line = self.lines[self.cy]
        i = self.cx
        if d < 0:
            if i == 0:
                return self.move_left()
            while i > 0 and not line[i - 1].isalnum():
                i -= 1
            while i > 0 and (line[i - 1].isalnum() or line[i - 1] in "-_"):
                i -= 1
        else:
            if i >= len(line):
                return self.move_right()
            while i < len(line) and not line[i].isalnum():
                i += 1
            while i < len(line) and (line[i].isalnum() or line[i] in "-_"):
                i += 1
        self.cx = i
        self.want = None

    # ---- completion -----------------------------------------------------------
    def analyze(self):
        try:
            if self.ft == "yaml":
                return analyze_yaml(self.lines, self.cy, self.cx)
            return analyze_typ(self.lib, self.lines, self.cy, self.cx)
        except Exception:  # never let completion break editing
            return Context("none")

    def open_popup(self, explicit):
        ctx = self.analyze()
        items = filter_items(ctx.items, ctx.prefix)
        if not items:
            self.popup = None
            return False
        if explicit and len(items) == 1:
            self.accept(ctx, items[0])
            return True
        self.popup = {"ctx": ctx, "items": items, "sel": 0, "off": 0}
        return True

    def refresh_popup(self):
        if self.popup is None:
            return
        ctx = self.analyze()
        items = filter_items(ctx.items, ctx.prefix)
        if not items or ctx.kind != self.popup["ctx"].kind:
            self.popup = None
            return
        self.popup.update(ctx=ctx, items=items, sel=0, off=0)

    def accept(self, ctx, item):
        self.popup = None
        line = self.lines[self.cy]
        self.snapshot("complete")
        self.lines[self.cy] = line[:ctx.start] + line[self.cx:]
        self.cx = ctx.start
        self.insert_snippet(item.insert)
        self.last_kind = "complete"
        if item.chain or self.cursor_in_new_call():
            self.open_popup(explicit=False)

    def cursor_in_new_call(self):
        """True right after a completion opened an argument list."""
        if self.ft != "typ":
            return False
        before = self.lines[self.cy][:self.cx].rstrip()
        if before.endswith("("):
            return True
        return before == "" and self.cy > 0 and self.lines[self.cy - 1].rstrip().endswith("(")

    def auto_popup(self, typed):
        if self.popup is not None:
            return self.refresh_popup()
        if not (typed.isalnum() or typed in "-_"):
            return
        ctx = self.analyze()
        if ctx.kind in ("hash", "yaml", "show") and len(ctx.prefix) >= 1:
            self.open_popup(explicit=False)
        elif ctx.kind in ("params",) and len(ctx.prefix) >= 2 and ctx.items:
            self.open_popup(explicit=False)

    # ---- messages ---------------------------------------------------------------
    def flash(self, msg):
        self.msg, self.msg_time = msg, time.time()

    # ---- drawing ------------------------------------------------------------------
    def init_colors(self):
        self.attr = {k: curses.A_NORMAL for k in
                     ("comment", "string", "func", "call", "key", "label", "heading", "bullet",
                      "gutter", "bar", "barkey", "pop", "popsel", "popkind", "ok", "err", "info", "errline")}
        self.attr["heading"] = curses.A_BOLD
        self.attr["key"] = curses.A_BOLD
        self.attr["bar"] = curses.A_REVERSE
        self.attr["barkey"] = curses.A_REVERSE | curses.A_BOLD
        self.attr["pop"] = curses.A_REVERSE
        self.attr["popsel"] = curses.A_BOLD
        self.attr["err"] = curses.A_BOLD
        if not curses.has_colors():
            return
        curses.start_color()
        try:
            curses.use_default_colors()
            bg = -1
        except curses.error:
            bg = curses.COLOR_BLACK
        rich = curses.COLORS >= 256
        gray = 244 if rich else curses.COLOR_WHITE
        red = 160 if rich else curses.COLOR_RED
        green = 28 if rich else curses.COLOR_GREEN
        blue = 25 if rich else curses.COLOR_BLUE
        light = 254 if rich else curses.COLOR_WHITE
        dark = 235 if rich else curses.COLOR_BLACK
        pairs = {
            "comment": (gray, bg), "string": (green, bg), "func": (red, bg), "call": (blue, bg),
            "label": (blue, bg), "bullet": (red, bg), "gutter": (gray, bg), "ok": (green, bg),
            "err": (red, bg), "info": (gray, bg), "pop": (dark, light), "popsel": (light, red),
            "popkind": (gray, light), "errline": (red, bg),
        }
        for n, (name, (fg, b)) in enumerate(pairs.items(), start=1):
            try:
                curses.init_pair(n, fg, b)
                extra = curses.A_BOLD if name in ("err", "errline") else 0
                self.attr[name] = curses.color_pair(n) | extra
            except curses.error:
                pass

    def put(self, y, x, s, attr=0):
        h, w = self.screen.getmaxyx()
        if y < 0 or y >= h or x >= w:
            return
        s = s[:max(0, w - x)]
        try:
            self.screen.addstr(y, x, s, attr)
        except curses.error:
            pass  # writing the bottom-right cell raises; harmless

    def text_rows(self):
        h, _ = self.screen.getmaxyx()
        return max(1, h - 4)

    def gutter_width(self):
        return len(str(len(self.lines))) + 2

    def scroll(self):
        rows = self.text_rows()
        if self.cy < self.top:
            self.top = self.cy
        elif self.cy >= self.top + rows:
            self.top = self.cy - rows + 1
        _, w = self.screen.getmaxyx()
        width = max(10, w - self.gutter_width())
        c = col_of(self.lines[self.cy], self.cx)
        if c < self.hscroll:
            self.hscroll = max(0, c - 8)
        elif c >= self.hscroll + width:
            self.hscroll = c - width + 8

    def draw_line(self, y, line, gw, width, err):
        spans = highlight(line, self.ft)
        kinds = [None] * len(line)
        for s, e, k in spans:
            for i in range(s, e):
                kinds[i] = k
        col = 0
        run, run_attr, run_x = [], None, None
        x0 = gw
        for i, ch in enumerate(line):
            w = TAB_WIDTH - col % TAB_WIDTH if ch == "\t" else char_width(ch)
            if col >= self.hscroll and col + w <= self.hscroll + width:
                a = self.attr.get(kinds[i], 0) if kinds[i] else 0
                text = " " * w if ch == "\t" else ch
                if a != run_attr and run:
                    self.put(y, run_x, "".join(run), run_attr)
                    run = []
                if not run:
                    run_x, run_attr = x0 + col - self.hscroll, a
                run.append(text)
            col += w
            if col > self.hscroll + width:
                break
        if run:
            self.put(y, run_x, "".join(run), run_attr)

    def draw(self):
        scr = self.screen
        scr.erase()
        h, w = scr.getmaxyx()
        self.scroll()
        gw = self.gutter_width()
        width = max(10, w - gw)
        err_rows = {e[0] for e in self.errors}

        # title bar
        name = os.path.basename(self.path) + (" *" if self.modified else "")
        right = "Ln %d, Col %d " % (self.cy + 1, col_of(self.lines[self.cy], self.cx) + 1)
        title = " swiss edit  " + name
        self.put(0, 0, (title + " " * w)[:w], self.attr["bar"])
        self.put(0, max(len(title) + 1, w - len(right)), right, self.attr["bar"])

        # text
        for r in range(self.text_rows()):
            i = self.top + r
            y = 1 + r
            if i >= len(self.lines):
                self.put(y, 0, "~", self.attr["gutter"])
                continue
            num = str(i + 1).rjust(gw - 2) + " "
            self.put(y, 0, num, self.attr["errline"] if i in err_rows else self.attr["gutter"])
            if i in err_rows:
                self.put(y, gw - 1, "▸", self.attr["errline"])
            self.draw_line(y, self.lines[i], gw, width, i in err_rows)

        # status: build + messages
        y = h - 3
        with self.build_lock:
            state, binfo = self.build_state, self.build_info
        if state == "running":
            self.put(y, 0, " … building", self.attr["info"])
        elif state == "ok":
            self.put(y, 0, " ✓ " + binfo, self.attr["ok"])
        elif state == "error":
            self.put(y, 0, " ✗ " + binfo + ("   ^N jump" if self.errors else ""), self.attr["err"])
        if self.msg and time.time() - self.msg_time < 4:
            self.put(y, max(0, w - len(self.msg) - 1), self.msg, self.attr["info"])

        # info line
        info = ""
        if self.popup:
            it = self.popup["items"][self.popup["sel"]]
            info = (it.label + ": " if it.kind in ("param", "token", "key") else "") + (it.doc or it.detail)
        else:
            info = self.ctx.info
        if not info:
            info = "Tab: complete · Ctrl+S: save and build · F1: help"
        self.put(h - 2, 0, " " + info[:w - 2], self.attr["info"])

        # shortcut bar
        x = 0
        for key, label in BAR:
            if x + len(key) + len(label) + 2 > w:
                break
            self.put(h - 1, x, key, self.attr["barkey"])
            self.put(h - 1, x + len(key), " " + label + " ", self.attr["bar"])
            x += len(key) + len(label) + 2
        self.put(h - 1, x, " " * max(0, w - x - 1), self.attr["bar"])

        # cursor position on screen
        cy_s = 1 + self.cy - self.top
        cx_s = gw + col_of(self.lines[self.cy], self.cx) - self.hscroll
        if self.popup:
            self.draw_popup(cy_s, cx_s, h, w)
        try:
            scr.move(cy_s, min(cx_s, w - 1))
        except curses.error:
            pass
        scr.refresh()

    def draw_popup(self, cy_s, cx_s, h, w):
        p = self.popup
        items = p["items"]
        rows = min(8, len(items))
        if p["sel"] < p["off"]:
            p["off"] = p["sel"]
        elif p["sel"] >= p["off"] + rows:
            p["off"] = p["sel"] - rows + 1
        label_w = min(28, max(len(it.label) for it in items))
        detail_w = min(34, max(len(it.detail) for it in items))
        kind_w = 8
        box_w = min(w - 2, label_w + detail_w + kind_w + 4)
        x = max(0, min(cx_s - len(p["ctx"].prefix), w - box_w - 1))
        below = cy_s + 1 + rows <= h - 4
        y0 = cy_s + 1 if below else max(1, cy_s - rows)
        for r in range(rows):
            it = items[p["off"] + r]
            sel = p["off"] + r == p["sel"]
            text = " " + it.label.ljust(label_w)[:label_w] + " " + it.detail.ljust(detail_w)[:detail_w]
            kind = it.kind.rjust(kind_w)[:kind_w] + " "
            a = self.attr["popsel"] if sel else self.attr["pop"]
            self.put(y0 + r, x, text.ljust(box_w - kind_w - 1)[:box_w - kind_w - 1], a)
            self.put(y0 + r, x + box_w - kind_w - 1, kind, a if sel else self.attr["popkind"])
        if len(items) > rows:
            more = " %d/%d " % (p["sel"] + 1, len(items))
            self.put(y0 + rows - 1, x + box_w - len(more), more, self.attr["popkind"])

    def show_help(self):
        scr = self.screen
        scr.erase()
        h, w = scr.getmaxyx()
        self.put(0, 0, " swiss edit — keys".ljust(w), self.attr["bar"])
        y = 2
        for k, d in HELP:
            self.put(y, 2, k.ljust(18), curses.A_BOLD)
            self.put(y, 21, d)
            y += 1
        y += 1
        notes = [
            "Completion knows every swiss template, its parameters and their allowed",
            "values (read from the library), the design tokens inside tokens: ( … ) and",
            "the keys of a CV data.yaml. The line above the shortcuts describes what is",
            "under the cursor. Every save builds the PDF; errors are marked in the margin.",
        ]
        for n in notes:
            self.put(y, 2, n, self.attr["info"])
            y += 1
        self.put(h - 1, 0, " any key: back ".ljust(w), self.attr["bar"])
        scr.refresh()
        self.get_key(block=True)

    # ---- prompts --------------------------------------------------------------
    def prompt(self, label, initial="", on_key=None):
        text = initial
        h, w = self.screen.getmaxyx()
        while True:
            self.draw()
            self.put(h - 2, 0, (" " + label + text).ljust(w - 1), curses.A_BOLD)
            try:
                self.screen.move(h - 2, min(w - 1, 1 + len(label) + len(text)))
            except curses.error:
                pass
            self.screen.refresh()
            k = self.get_key(block=True)
            if k in ("\n", "\r", curses.KEY_ENTER):
                return text
            if k == "\x1b" or k == ctrl("c"):
                return None
            if k in (curses.KEY_BACKSPACE, "\x7f", "\x08"):
                text = text[:-1]
            elif on_key is not None and on_key(k, text):
                continue
            elif isinstance(k, str) and k.isprintable():
                text += k

    def find(self, again=False):
        def on_key(k, text):
            if k in (ctrl("f"), ctrl("w")):
                self.search = text or self.search
                self.find_next()
                return True
            return False

        if not again:
            q = self.prompt("Find: ", "", on_key)
            if q is None:
                return
            self.search = q or self.search
        self.find_next()

    def find_next(self):
        q = self.search.lower()
        if not q:
            return
        j = self.lines[self.cy].lower().find(q, self.cx + 1)
        if j >= 0:
            self.cx = j
            return
        n = len(self.lines)
        for k in range(1, n + 1):
            i = (self.cy + k) % n
            j = self.lines[i].lower().find(q)
            if j >= 0:
                if self.cy + k >= n:
                    self.flash("search wrapped to the top")
                self.cy, self.cx = i, j
                return
        self.flash("not found: " + self.search)

    def goto(self):
        q = self.prompt("Go to line: ")
        if q and q.strip().isdecimal():  # what int() reads; "²" is a digit, not a number
            self.cy = max(0, min(len(self.lines) - 1, int(q) - 1))
            self.cx = 0

    # ---- input ----------------------------------------------------------------
    def get_key(self, block=False):
        self.screen.timeout(-1 if block else 200)
        try:
            return self.screen.get_wch()
        except curses.error:
            return None

    def read_escape(self):
        """After ESC: read the rest of a sequence (bracketed paste markers)."""
        self.screen.timeout(30)
        seq = ""
        try:
            while len(seq) < 8:
                k = self.screen.get_wch()
                if not isinstance(k, str):
                    break
                seq += k
                if seq in ("[200~", "[201~") or seq in ESC_KEYS:
                    break
                if len(seq) == 1 and seq not in "[O":
                    break  # Alt+key
        except curses.error:
            pass
        return seq

    def handle(self, k):
        if k is None:
            return True
        if k == curses.KEY_RESIZE:
            return True
        keyname = ""
        if isinstance(k, int):
            try:
                keyname = curses.keyname(k).decode()
            except (ValueError, curses.error):
                keyname = ""

        # completion popup keys
        if self.popup is not None:
            items = self.popup["items"]
            if k == curses.KEY_DOWN:
                self.popup["sel"] = (self.popup["sel"] + 1) % len(items)
                return True
            if k == curses.KEY_UP:
                self.popup["sel"] = (self.popup["sel"] - 1) % len(items)
                return True
            if k in ("\t", "\n", "\r", curses.KEY_ENTER):
                self.accept(self.popup["ctx"], items[self.popup["sel"]])
                return True
            if k == "\x1b":
                seq = self.read_escape()
                if not seq:
                    self.popup = None
                    return True
                if seq in ESC_KEYS:
                    return self.handle(ESC_KEYS[seq])
                return self.handle_escape(seq)
            # any key but typing and Backspace closes the list: its start column
            # would no longer match the line
            if not (isinstance(k, str) and k.isprintable()) \
                    and k not in (curses.KEY_BACKSPACE, "\x7f", "\x08"):
                self.popup = None

        cut = False
        if k == ctrl("q") or k == ctrl("x") or k == ctrl("c"):
            if self.modified and not self.quit_armed:
                self.quit_armed = True
                self.flash("unsaved changes — Ctrl+S saves, Ctrl+Q again quits without saving")
                return True
            return False
        self.quit_armed = False
        if k != ctrl("s"):
            self.overwrite_armed = False
        if k == ctrl("s"):
            self.save()
        elif k == "\t":
            if not self.open_popup(explicit=True):
                self.insert("  ", kind="indent")
        elif k == curses.KEY_BTAB:
            self.dedent()
        elif k in ("\n", "\r", curses.KEY_ENTER):
            self.newline()
        elif k in (curses.KEY_BACKSPACE, "\x7f", "\x08"):
            self.backspace()
            if self.popup is not None:
                self.refresh_popup()
        elif k == curses.KEY_DC:
            self.delete()
        elif k == ctrl("d"):
            self.duplicate()
        elif k == ctrl("z"):
            self.undo()
        elif k == ctrl("y"):
            self.redo()
        elif k == ctrl("k"):
            self.cut_line()
            cut = True
        elif k == ctrl("u"):
            self.paste_lines()
        elif k == ctrl("f") or k == ctrl("w"):
            self.find()
        elif k == ctrl("g"):
            self.goto()
        elif k == ctrl("o"):
            self.open_pdf()
        elif k == ctrl("n"):
            self.next_error()
        elif k == ctrl("a") or k == curses.KEY_HOME:
            ind = len(self.lines[self.cy]) - len(self.lines[self.cy].lstrip())
            self.cx = 0 if self.cx == ind else ind
            self.want = None
        elif k == ctrl("e") or k == curses.KEY_END:
            self.cx = len(self.lines[self.cy])
            self.want = None
        elif k == curses.KEY_LEFT:
            self.move_left()
        elif k == curses.KEY_RIGHT:
            self.move_right()
        elif k == curses.KEY_UP:
            self.move_vert(-1)
        elif k == curses.KEY_DOWN:
            self.move_vert(1)
        elif k == curses.KEY_PPAGE:
            self.move_vert(-self.text_rows())
        elif k == curses.KEY_NPAGE:
            self.move_vert(self.text_rows())
        elif keyname.startswith("kLFT"):
            self.word_move(-1)
        elif keyname.startswith("kRIT"):
            self.word_move(1)
        elif keyname.startswith("kUP"):
            self.move_vert(-1)
        elif keyname.startswith("kDN"):
            self.move_vert(1)
        elif k == curses.KEY_F1:
            self.show_help()
        elif k == "\x1b":
            seq = self.read_escape()
            if seq in ESC_KEYS:
                return self.handle(ESC_KEYS[seq])
            return self.handle_escape(seq)
        elif isinstance(k, str) and (k.isprintable() or k == " "):
            self.insert(k)
            self.auto_popup(k)
        self.last_cut = cut
        return True

    def handle_escape(self, seq):
        if seq == "[200~":
            buf = []
            while True:
                k = self.get_key(block=True)
                if k == "\x1b":
                    if self.read_escape() == "[201~":
                        break
                    continue  # escape sequences inside a paste are dropped
                if isinstance(k, str):
                    buf.append(k)
            text = "".join(buf).replace("\r\n", "\n").replace("\r", "\n")
            self.insert(text, kind="paste")
            return True
        if seq in ("b", "[1;3D"):
            self.word_move(-1)
        elif seq in ("f", "[1;3C"):
            self.word_move(1)
        return True

    # ---- main loop --------------------------------------------------------------
    def run(self, screen):
        self.screen = screen
        curses.raw()
        curses.noecho()
        screen.keypad(True)
        self.init_colors()
        sys.stdout.write("\033[?2004h")  # bracketed paste
        sys.stdout.flush()
        try:
            if self.build_enabled and os.path.exists(self.path):
                self.start_build()
            seen = None
            while True:
                key = (self.cy, self.cx, len(self.lines), self.lines[self.cy])
                if self.popup is None and key != seen:
                    seen = key
                    self.ctx = self.analyze()
                self.draw()
                k = self.get_key()
                if not self.handle(k):
                    break
        finally:
            sys.stdout.write("\033[?2004l")
            sys.stdout.flush()


def main(argv=None):
    ap = argparse.ArgumentParser(prog="swiss edit", description=__doc__.split("\n")[0])
    ap.add_argument("file")
    ap.add_argument("--repo", default=os.path.dirname(os.path.dirname(os.path.realpath(__file__))))
    ap.add_argument("--fonts", default=None)
    ap.add_argument("--no-build", action="store_true", help="do not compile on save")
    args = ap.parse_args(argv)
    # an unknown locale (common over ssh) falls back to one that has UTF-8
    for loc in ("", "C.UTF-8", "en_US.UTF-8"):
        try:
            locale.setlocale(locale.LC_ALL, loc)
            break
        except locale.Error:
            pass
    os.environ.setdefault("ESCDELAY", "25")
    lib = Library(args.repo)
    try:
        with open(args.file, encoding="utf-8") as f:
            lib = lib.for_document(f.read())  # the settings of the release it imports
    except (OSError, UnicodeDecodeError):
        pass  # a new file, or one the editor reports below
    try:
        ed = Editor(args.file, lib, fonts=args.fonts or os.path.join(args.repo, "fonts"),
                    build=not args.no_build)
    except UnicodeDecodeError:
        sys.exit("swiss edit: %s is not UTF-8 text; convert it first, e.g. iconv -f latin1 -t utf-8"
                 % args.file)
    except OSError as e:
        sys.exit("swiss edit: cannot open %s: %s" % (args.file, e.strerror or e))
    # a closed terminal window ends the editor like an error: the text is kept
    signal.signal(signal.SIGHUP, lambda *_: sys.exit(129))
    try:
        curses.wrapper(ed.run)
    except BaseException:
        if ed.modified:
            rescue = ed.path + ".rescue"
            try:
                write_file(rescue, "\n".join(ed.lines) + "\n")
                sys.stderr.write("swiss edit: stopped; your unsaved text is in %s\n" % rescue)
            except OSError:
                pass
        raise
    if ed.modified:
        print("swiss edit: left without saving %s" % os.path.basename(ed.path))
    return 0


if __name__ == "__main__":
    sys.exit(main())
