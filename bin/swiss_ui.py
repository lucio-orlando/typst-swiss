#!/usr/bin/env python3
"""swiss ui — edit typst-swiss documents in the browser with a live preview.

A small local web app: the settings of the document's template as a form
(read from the library's /// doc comments), the text with a toolbar, the
CV's data.yaml as a form, and the pages rendered next to it on every
change. Edits go straight into main.typ (only the changed settings are
touched, comments and formatting stay), so the file stays yours.

Standard library only; works with Python 3.9+ on macOS and Linux. The
server listens on 127.0.0.1 only and every API call needs the session
token that is embedded in the page.
"""

from __future__ import annotations

import argparse
import hashlib
import http.server
import json
import os
import re
import secrets
import shutil
import signal
import socketserver
import subprocess
import sys
import tempfile
import threading
import time
import urllib.parse
import webbrowser

sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
import swiss_edit as se  # noqa: E402  (library model shared with swiss edit)

IDENT = se.IDENT
EDITABLE = (".typ", ".yaml", ".yml", ".bib")
WATCHED = EDITABLE + (".png", ".jpg", ".jpeg", ".svg", ".gif", ".csl", ".json", ".csv")


# ============================================================================
# Typst source: find the template call and edit its arguments in place
# ============================================================================

# The scanners are shared with swiss edit.
_skip_string = se.skip_string
_skip_comment = se.skip_comment
find_close = se.find_close


class Arg:
    def __init__(self, name, start, vstart, vend, end):
        self.name = name      # None for positional / spread arguments
        self.start = start    # first character of the argument
        self.vstart = vstart  # first character of the value
        self.vend = vend      # after the last character of the value
        self.end = end        # after the comma, or == vend without one


class ShowCall:
    """The `#show: template.with(..)` line of a document."""

    def __init__(self, template, start, name_end, open_, close, end):
        self.template = template
        self.start = start        # '#' of '#show'
        self.name_end = name_end  # after the template name
        self.open = open_         # '(' of '.with(' or None for `#show: name`
        self.close = close        # matching ')' or None
        self.end = end            # start of the body (after the line break)


SHOW_RE = re.compile(r"^[ \t]*#show:[ \t]*(" + IDENT + r")(\.with\()?", re.M)


def find_show(src: str, templates) -> ShowCall | None:
    for m in SHOW_RE.finditer(src):
        name = m.group(1)
        if name not in templates:
            continue
        start = m.start() + m.group(0).index("#")
        if m.group(2):
            open_ = m.end() - 1
            close = find_close(src, open_)
            if close < 0:
                return None
            after = close + 1
        else:
            open_ = close = None
            after = m.end(1)
        nl = src.find("\n", after)
        end = len(src) if nl < 0 else nl + 1
        return ShowCall(name, start, m.end(1), open_, close, end)
    return None


def parse_args(src: str, call: ShowCall) -> list:
    """Top-level arguments of the call, with their spans."""
    if call.open is None:
        return []
    args, j, close = [], call.open + 1, call.close
    while j < close:
        # whitespace and comments between arguments
        while j < close:
            if src[j] in " \t\r\n":
                j += 1
            elif src.startswith("//", j) or src.startswith("/*", j):
                j = _skip_comment(src, j)
            else:
                break
        if j >= close:
            break
        start = j
        m = re.compile(r"(" + IDENT + r")[ \t]*:(?!:)").match(src, j)
        name = None
        if m:
            name = m.group(1)
            j = m.end()
            while j < close and src[j] in " \t":
                j += 1
        vstart = j
        vend = j
        while j < close:
            c = src[j]
            if c == ",":
                break
            if src.startswith("//", j) or src.startswith("/*", j):
                j = _skip_comment(src, j)
                continue
            if c == '"':
                j = _skip_string(src, j)
                vend = j
                continue
            if c in "([{":
                k = find_close(src, j)
                j = close if k < 0 else k + 1
                vend = j
                continue
            if c not in " \t\r\n":
                vend = j + 1
            j += 1
        end = j + 1 if j < close and src[j] == "," else vend
        args.append(Arg(name, start, vstart, vend, end))
        j = end
    return args


def arg_values(src: str, templates) -> dict:
    call = find_show(src, templates)
    if call is None:
        return {}
    return {a.name: src[a.vstart:a.vend] for a in parse_args(src, call) if a.name}


def _line_bounds(src: str, i: int):
    s = src.rfind("\n", 0, i) + 1
    e = src.find("\n", i)
    return s, (len(src) if e < 0 else e)


def set_arg(src: str, templates, name: str, value) -> str:
    """Set (value: Typst expression) or remove (value None) one argument."""
    call = find_show(src, templates)
    if call is None:
        raise ValueError("no #show: template line in this file")
    args = parse_args(src, call)
    found = next((a for a in args if a.name == name), None)

    if value is None:
        if found is None:
            return src
        ls, _ = _line_bounds(src, found.start)
        _, le = _line_bounds(src, max(found.end - 1, found.start))
        rest = src[found.end:le].strip()
        if src[ls:found.start].strip() == "" and (rest == "" or rest.startswith("//")):
            # The argument has its lines to itself: drop them.
            return src[:ls] + src[min(le + 1, len(src)):]
        end = found.end
        while end < len(src) and src[end] in " \t":
            end += 1
        return src[:found.start] + src[end:]

    if found is not None:
        return src[:found.vstart] + value + src[found.vend:]

    if call.open is None:
        # `#show: name` -> `#show: name.with(\n  arg: value,\n)`
        return src[:call.name_end] + ".with(\n  %s: %s,\n)" % (name, value) + src[call.name_end:]

    # A commented-out line for this argument (`// name: ..`) is switched on in place.
    inner = src[call.open + 1:call.close]
    m = re.search(r"^([ \t]*)//[ \t]*" + re.escape(name) + r"[ \t]*:(.*)$", inner, re.M)
    if m:
        rest = m.group(2)
        code = se.strip_line_comment(rest)
        if len(se.split_top(code)) <= 1:
            comment = rest[len(code):].strip()
            line = "%s%s: %s,%s" % (m.group(1), name, value, ("  " + comment) if comment else "")
            s = call.open + 1 + m.start()
            return src[:s] + line + src[call.open + 1 + m.end():]

    ls, _ = _line_bounds(src, call.close)
    if src[ls:call.close].strip() == "":
        # Closing paren on its own line: add a line before it.
        indent = "  "
        named = [a for a in args if a.name]
        if named:
            s, _ = _line_bounds(src, named[-1].start)
            indent = re.match(r"[ \t]*", src[s:]).group(0) or "  "
        if args and src[args[-1].vend:args[-1].end] != ",":
            # The last argument had no trailing comma.
            src = src[:args[-1].vend] + "," + src[args[-1].vend:]
            ls += 1
        return src[:ls] + "%s%s: %s,\n" % (indent, name, value) + src[ls:]
    # Everything on one line: `.with(title: "x")`
    sep = ""
    if args:
        sep = " " if src[args[-1].vend:args[-1].end] == "," else ", "
    return src[:call.close] + "%s%s: %s" % (sep, name, value) + src[call.close:]


# ============================================================================
# YAML: read through Typst, write a plain block-style file
# ============================================================================

_PLAIN_BAD = re.compile(
    r"""^(?:[-?:,\[\]{}#&*!|>'"%@`]|\s)|:\s|\s#|:$|\s$|^$"""
    r"|^(?:true|false|yes|no|on|off|y|n|null|~)$"
    r"|^[-+]?(?:\d[\d_]*)?(?:\.\d*)?(?:[eE][-+]?\d+)?$"
    r"|^0[xo]|^[-+]?\.(?:inf|nan)$|^\d{4}-\d\d-\d\d", re.I)


# line breaks YAML knows besides \n: in a value they are written as escapes
_BREAKS = "\x85\u2028\u2029\ufeff"


def _quoted(s: str) -> str:
    out = json.dumps(s, ensure_ascii=False)
    for c in _BREAKS:
        out = out.replace(c, "\\u%04x" % ord(c))
    return out


def yaml_scalar(v) -> str:
    if v is None:
        return ""
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, (int, float)):
        return repr(v)
    s = str(v)
    if _PLAIN_BAD.search(s) or any(ord(c) < 32 or c in _BREAKS for c in s):
        return _quoted(s)
    return s


def _yaml_value(v, indent: int) -> str:
    """Text after 'key:' or '- ' for a scalar, or None for a nested block."""
    # a block scalar keeps the text as it reads, where YAML can hold it exactly
    if isinstance(v, str) and "\n" in v and not v.startswith((" ", "\t")) \
            and not v.endswith("\n\n") \
            and not any((ord(c) < 32 and c not in "\n\t") or c in _BREAKS for c in v):
        pad = " " * (indent + 2)
        body = "\n".join((pad + line) if line else "" for line in v.rstrip("\n").split("\n"))
        return " |-\n" + body if not v.endswith("\n") else " |\n" + body
    s = yaml_scalar(v)
    return (" " + s) if s else ""


def yaml_dump(v, indent: int = 0) -> str:
    pad = " " * indent
    out = []
    if isinstance(v, dict):
        if not v:
            return pad + "{}\n"
        for k, val in v.items():
            key = yaml_scalar(str(k))
            if isinstance(val, dict) and val:
                out.append("%s%s:\n%s" % (pad, key, yaml_dump(val, indent + 2)))
            elif isinstance(val, list) and val:
                out.append("%s%s:\n%s" % (pad, key, yaml_dump(val, indent + 2)))
            elif isinstance(val, (dict, list)):
                out.append("%s%s: %s\n" % (pad, key, "{}" if isinstance(val, dict) else "[]"))
            else:
                out.append("%s%s:%s\n" % (pad, key, _yaml_value(val, indent)))
        return "".join(out)
    if isinstance(v, list):
        if not v:
            return pad + "[]\n"
        for item in v:
            if isinstance(item, dict) and item:
                inner = yaml_dump(item, indent + 2)
                out.append(pad + "- " + inner[indent + 2:])
            elif isinstance(item, list) and item:
                out.append(pad + "-\n" + yaml_dump(item, indent + 2))
            else:
                val = _yaml_value(item, indent)
                out.append(pad + "-" + (val if val else ' ""') + "\n")
        return "".join(out)
    return pad + yaml_scalar(v) + "\n"


# ============================================================================
# Session: one document folder, its build and its preview
# ============================================================================

def _short_errors(out: str, base: str):
    errors = []
    for line in out.splitlines():
        m = re.match(r"^(.*?):(\d+):(\d+): (error|warning): (.*)$", line)
        if m:
            f = os.path.relpath(os.path.realpath(os.path.join(base, m.group(1))), base) \
                if not m.group(1).startswith("@") else m.group(1)
            errors.append({"file": f, "line": int(m.group(2)), "col": int(m.group(3)),
                           "kind": m.group(4), "message": m.group(5)})
        elif line.startswith("error:"):
            errors.append({"file": None, "line": 0, "col": 0, "kind": "error",
                           "message": line[6:].strip()})
    return errors


class Session:
    def __init__(self, lib, fonts, swiss_cli, target):
        self.lib = lib
        self.fonts = fonts
        self.swiss_cli = swiss_cli
        self._library = {}  # version -> what the page gets
        self.lock = threading.RLock()
        self.preview_root = tempfile.mkdtemp(prefix="swiss-ui-")
        self.version = 0
        self.build = {"state": "none", "pages": 0, "errors": [], "seconds": 0, "version": 0}
        self.signature = None
        self.grid = False  # preview with the column and baseline grid
        self.pdf_signature = None
        self.open_target(target)

    # ---- the library of the document ----------------------------------------
    @property
    def doc_lib(self):
        """The release the main document imports, for its settings and blocks."""
        if self.main is None:
            return self.lib
        try:
            with open(self.main, encoding="utf-8") as f:
                return self.lib.for_document(f.read())
        except (OSError, UnicodeDecodeError):
            return self.lib

    @property
    def templates(self):
        return {f.name for f in self.lib.templates} | {f.name for f in self.doc_lib.templates}

    def library(self):
        lib = self.doc_lib
        if lib.version not in self._library:
            self._library[lib.version] = library_json(lib, self.lib.repo, base=self.lib)
        return self._library[lib.version]

    # ---- files --------------------------------------------------------------
    def open_target(self, target):
        target = os.path.abspath(os.path.expanduser(target))
        if os.path.isdir(target):
            self.dir = os.path.realpath(target)
            main = os.path.join(self.dir, "main.typ")
            if not os.path.exists(main):
                typs = sorted(n for n in os.listdir(self.dir) if n.endswith(".typ"))
                main = os.path.join(self.dir, typs[0]) if len(typs) == 1 else None
        else:
            self.dir = os.path.realpath(os.path.dirname(target))
            main = target
        self.main = os.path.realpath(main) if main else None

    def resolve(self, rel: str) -> str:
        p = os.path.realpath(os.path.join(self.dir, rel))
        if p != self.dir and not p.startswith(self.dir + os.sep):
            raise PermissionError("outside the document folder: %s" % rel)
        return p

    def inside(self, path: str) -> bool:
        """The file, links followed, is in the document folder."""
        p = os.path.realpath(path)
        return p == self.dir or p.startswith(self.dir + os.sep)

    def rel(self, path: str) -> str:
        return os.path.relpath(path, self.dir)

    def _walk(self, suffixes):
        """The files with these endings, two folders deep, hidden ones left out."""
        for root, dirs, names in os.walk(self.dir):
            dirs[:] = sorted(d for d in dirs if not d.startswith(".") and d != "node_modules")
            if os.path.relpath(root, self.dir).count(os.sep) >= 2:
                dirs[:] = []
            for n in sorted(names):
                p = os.path.join(root, n)
                if n.endswith(suffixes) and not n.startswith(".") and self.inside(p):
                    yield p

    def files(self):
        out = [self.rel(p) for p in self._walk(EDITABLE)]
        main = self.rel(self.main) if self.main else None
        return sorted(out, key=lambda f: (f != main, not f.endswith(".typ"), f))

    def mtime(self, path) -> str:
        """Modification time as a string: nanoseconds do not fit a JS number."""
        try:
            return str(os.stat(path).st_mtime_ns)
        except OSError:
            return "0"

    def _signature(self):
        return tuple((p, self.mtime(p)) for p in self._walk(WATCHED))

    def editable(self, rel, kinds=EDITABLE):
        """The path of a file the editor lists; anything else is refused."""
        path = self.resolve(rel)
        known = {os.path.realpath(os.path.join(self.dir, f)) for f in self.files()}
        if not path.endswith(kinds) or (path not in known and path != self.main):
            raise PermissionError("not a file of this document: %s" % rel)
        return path

    # ---- document model -------------------------------------------------------
    def data_file(self, src: str):
        m = re.search(r'yaml\(\s*"([^"]+)"\s*\)', src)
        if not m:
            return None
        try:
            p = self.resolve(m.group(1))
        except PermissionError:
            return None
        return p if os.path.exists(p) else None

    def read_yaml(self, path):
        doc = '#metadata(yaml("/%s")) <swiss-data>\n' % self.rel(path).replace(os.sep, "/")
        p = subprocess.run(["typst", "query", "-", "<swiss-data>", "--field", "value", "--one",
                            "--root", self.dir], input=doc, capture_output=True, text=True,
                           timeout=60)
        if p.returncode != 0:
            raise ValueError(_first_message(p.stderr) or "cannot read %s" % self.rel(path))
        return json.loads(p.stdout)

    def document(self, rel=None):
        path = self.editable(rel) if rel else self.main
        if path is None:
            return {"file": None}
        with open(path, encoding="utf-8") as f:
            src = f.read()
        out = {"file": self.rel(path), "mtime": self.mtime(path), "main": path == self.main,
               "kind": os.path.splitext(path)[1].lstrip(".")}
        if not path.endswith(".typ"):
            out.update(template=None, args={}, body=src, body_line=1)
            return out
        call = find_show(src, self.templates)
        if call is None:
            out.update(template=None, args={}, body=src, body_line=1)
        else:
            out.update(template=call.template, args=arg_values(src, self.templates),
                       head=src[:call.end], body=src[call.end:],
                       body_line=src[:call.end].count("\n") + 1)
        data = self.data_file(src) if path == self.main else None
        if data:
            try:
                with open(data, encoding="utf-8") as f:
                    raw = f.read()
                out["data"] = {"file": self.rel(data), "mtime": self.mtime(data),
                               "value": self.read_yaml(data),
                               "comments": bool(re.search(r"^\s*#", raw, re.M))}
            except (ValueError, OSError, subprocess.SubprocessError) as e:
                out["data"] = {"file": self.rel(data), "error": str(e)}
        return out

    def save(self, rel, mtime, args, body):
        path = self.editable(rel)
        with self.lock:
            if mtime and self.mtime(path) != str(mtime):
                raise FileExistsError("%s was changed outside swiss ui" % rel)
            with open(path, encoding="utf-8") as f:
                src = f.read()
            call = find_show(src, self.templates) if path.endswith(".typ") else None
            if call is None:
                # no template call: the body is the whole file
                if args:
                    raise ValueError("the #show: line of %s cannot be read; fix it in the text" % rel)
                if body is not None:
                    src = body
            else:
                for name, value in (args or {}).items():
                    if not re.fullmatch(IDENT, name):
                        raise ValueError("bad setting name %r" % name)
                    src = set_arg(src, self.templates, name, value)
                    call = find_show(src, self.templates)
                    if call is None:
                        # the value left a bracket or a quote open
                        raise ValueError("%s: a bracket or a quote is not closed" % name)
                if body is not None:
                    src = src[:call.end] + body
            _write(path, src)
            return self.mtime(path)

    def save_data(self, rel, mtime, value):
        path = self.editable(rel, (".yaml", ".yml"))
        with self.lock:
            if mtime and self.mtime(path) != str(mtime):
                raise FileExistsError("%s was changed outside swiss ui" % rel)
            _write(path, yaml_dump(value))
            return self.mtime(path)

    # ---- build ----------------------------------------------------------------
    def compile(self, force=False, grid_only=False):
        with self.lock:
            if self.main is None:
                return self.build
            doc_sig = self._signature()
            sig = (self.grid, doc_sig)
            if not force and sig == self.signature:
                return self.build
            self.signature = sig
            self.version += 1
            out_dir = os.path.join(self.preview_root, str(self.version))
            os.makedirs(out_dir)
            base = ["typst", "compile", "--diagnostic-format", "short", "--font-path", self.fonts]
            repo = os.path.realpath(self.lib.repo)
            root = self.dir
            if self.main.startswith(repo + os.sep):
                base += ["--root", repo]
                root = repo
            base += se.page_inputs(self.main, root, repo)
            t0 = time.time()
            pdf = os.path.splitext(self.main)[0] + ".pdf"
            # typst would write through a link into another file
            linked = os.path.islink(pdf)
            # the PDF never shows the preview grid, so switching it skips this
            want_pdf = not linked and ((force and not grid_only) or doc_sig != self.pdf_signature
                                       or not os.path.exists(pdf))
            preview = ["--input", "swiss-grid=true"] if self.grid else []
            builds = [base + preview + ["--format", "svg", self.main, os.path.join(out_dir, "page-{0p}.svg")]]
            if want_pdf:
                builds.append(base + [self.main])
            try:
                # the pages and the PDF at once: a long document waits for one build, not two
                results = _run_all(builds, self.dir, 120)
                out, ok = results[0][1], results[0][0] == 0
                if ok and linked:
                    out, ok = ("error: %s is a link to another file; delete it, the PDF is written there"
                               % os.path.basename(pdf)), False
                if want_pdf and results[1][0] == 0:
                    self.pdf_signature = doc_sig
                elif want_pdf and ok:
                    out = out + "\n" + (results[1][1] or "error: the PDF could not be written")
                    ok = False
            except FileNotFoundError:
                out, ok = "error: typst not found", False
            except subprocess.TimeoutExpired:
                out, ok = "error: build timed out", False
            pages = sorted(n for n in os.listdir(out_dir) if n.endswith(".svg"))
            if ok:
                # what each page holds: the page loads only the pages that changed
                hashes = []
                for n in pages:
                    with open(os.path.join(out_dir, n), "rb") as f:
                        hashes.append(hashlib.sha1(f.read()).hexdigest()[:16])
            if ok:
                # keep the last good pages; drop older builds
                for d in os.listdir(self.preview_root):
                    if d != str(self.version) and d != str(self.build.get("pages_version")):
                        shutil.rmtree(os.path.join(self.preview_root, d), ignore_errors=True)
            self.build = {
                "state": "ok" if ok else "error",
                "errors": _short_errors(out, self.dir),
                "seconds": round(time.time() - t0, 2),
                "version": self.version,
                "pages": len(pages) if ok else self.build.get("pages", 0),
                "pages_version": self.version if ok else self.build.get("pages_version"),
                "hashes": hashes if ok else self.build.get("hashes", []),
            }
            return self.build

    def page(self, version, n):
        d = os.path.join(self.preview_root, str(int(version)))
        names = sorted(x for x in os.listdir(d) if x.endswith(".svg")) if os.path.isdir(d) else []
        if not 1 <= n <= len(names):
            raise FileNotFoundError("no page %d" % n)
        return os.path.join(d, names[n - 1])

    def close(self):
        shutil.rmtree(self.preview_root, ignore_errors=True)

    # ---- new document -------------------------------------------------------------
    def create(self, template, folder):
        with self.lock:
            return self._create(template, folder)

    def _create(self, template, folder):
        if self.main is not None:
            raise ValueError("this folder already has a document")
        if template not in [n for n, _ in scaffolds(self.lib.repo)]:
            raise ValueError("unknown template %r" % template)
        if folder:
            if not re.fullmatch(r"[\w.-][\w .-]*", folder) or folder in (".", ".."):
                raise ValueError("use a plain folder name, e.g. %s" % template)
            dest = os.path.join(self.dir, folder)
        else:
            dest = self.dir
        p = subprocess.run([self.swiss_cli, "new", template, dest], capture_output=True,
                           text=True, timeout=60, stdin=subprocess.DEVNULL)
        if p.returncode != 0:
            raise ValueError(_first_message(p.stderr + p.stdout) or "swiss new failed")
        self.open_target(dest)
        self.signature = None
        return self.rel(self.main)


def _run_all(commands, cwd, timeout):
    """Run the commands at the same time; (returncode, output) for each. The
    output goes to a file: a pipe nobody reads yet could fill and stop one."""
    procs, logs = [], []
    try:
        for c in commands:
            log = tempfile.TemporaryFile("w+", encoding="utf-8", errors="replace")
            logs.append(log)
            procs.append(subprocess.Popen(c, stdout=log, stderr=subprocess.STDOUT, cwd=cwd))
        deadline = time.time() + timeout
        for p in procs:
            p.wait(timeout=max(0.1, deadline - time.time()))
        results = []
        for p, log in zip(procs, logs):
            log.seek(0)
            results.append((p.returncode, log.read()))
        return results
    finally:
        for p in procs:
            if p.poll() is None:
                p.kill()
                p.wait()
        for log in logs:
            log.close()


def _first_message(out: str) -> str:
    for line in out.splitlines():
        line = re.sub(r"\x1b\[[0-9;]*m", "", line).strip()
        if line.startswith("error:"):
            return line[6:].strip()
        if line.startswith("swiss:"):
            return line[6:].strip()
    lines = [x for x in out.strip().splitlines() if x.strip()]
    return re.sub(r"\x1b\[[0-9;]*m", "", lines[-1]).strip() if lines else ""


def _write(path, text):
    se.write_file(path, text)


def scaffolds(repo):
    out = []
    root = os.path.join(repo, "scaffolds")
    for name in sorted(os.listdir(root)):
        main = os.path.join(root, name, "main.typ")
        if os.path.isfile(main):
            with open(main, encoding="utf-8") as f:
                first = f.readline()
            m = re.match(r"^// swiss:\S+ — (.*)$", first.strip())
            out.append((name, m.group(1) if m else ""))
    return out


# ============================================================================
# Library description for the browser
# ============================================================================

def param_kind(p) -> str:
    vals = set(p.values)
    if p.name == "tokens":
        return "tokens"
    if p.name == "accent" or p.name.endswith("-color"):
        return "color"
    if p.name in ("header", "footer"):
        return "band"
    if vals == {"true", "false"}:
        return "bool"
    if "path(" in p.doc:
        return "file"
    if p.values:
        return "choice"
    if (p.default or "").startswith('"') or p.default == '""':
        return "text"
    if p.default == "none":
        # none, or a value whose doc names only types that are no text
        # (a share, a number, a record): an expression, not a string
        return "code" if _only_code_types(p.doc) else "text"
    return "code"


_TEXT_TYPES = {"string", "str", "content", "text", "markup"}
_CODE_TYPES = {"ratio", "int", "float", "number", "length", "dictionary", "array", "datetime"}


def _only_code_types(doc: str) -> bool:
    """`none (default) | ratio | int` or `none | (iban:, ..)`: nothing to type as text."""
    first = doc.split(". ")[0]
    heads = []
    for part in first.split("|"):
        m = re.match(r"\s*(\(|[\w-]+)", part)
        if m:
            heads.append(m.group(1))
    kinds = [h for h in heads if h != "none"]
    if not kinds or any(h in _TEXT_TYPES for h in kinds):
        return False
    return all(h == "(" or h in _CODE_TYPES for h in kinds)


def _hex(expr) -> str:
    m = re.search(r'#[0-9a-fA-F]{6}', expr or "")
    return m.group(0).lower() if m else ""


# Blocks that work in some templates only: the menu offers them there alone.
BLOCK_TEMPLATES = {
    "src/longform.typ": ["report", "thesis"],
    "src/templates/slides.typ": ["slides"],
    "src/templates/worksheet.typ": ["worksheet"],
    "src/templates/minutes.typ": ["minutes"],
    "src/templates/cv.typ": ["cv", "dossier"],
}


def _fits(example, func, new):
    """An example of this version runs in an older release: its function and
    the functions it calls are there, and the settings it names too."""
    names = set(re.findall(r"(?<![\w-])(" + IDENT + r")(?=[(\[])", example))
    if any(n in new.funcs and n not in func.funcs for n in names):
        return False
    for n in names & set(func.funcs):
        old = {p.name for p in func.funcs[n].params}
        mine = {p.name for p in new.funcs[n].params} if n in new.funcs else old
        if any(a in mine and a not in old for a in re.findall(r"(" + IDENT + r")\s*:", example)):
            return False
    return True


def _vt(version: str) -> tuple:
    return tuple(int(x) for x in version.split("."))


def library_json(lib, repo, base=None):
    """What the page needs to know of `lib`, the release the document uses;
    `base` is this version (its examples serve an older release too)."""
    base = base or lib
    templates = {}
    blocks = []
    for name, f in lib.funcs.items():
        if f.is_template:
            templates[name] = {
                "summary": f.summary,
                "params": [{"name": p.name, "default": p.default, "doc": p.doc,
                            "values": p.values, "kind": param_kind(p)}
                           for p in f.named],
            }
        else:
            # The insert menu: what you write in the text, each with a call that
            # builds as it is inserted; helpers for code (tokens, measures, the
            # values of a header) have no example and stay out.
            example = f.example
            if not example and lib is not base and name in base.funcs and _fits(base.funcs[name].example, lib, base):
                example = base.funcs[name].example
            if example:
                blocks.append({"name": name, "summary": f.summary or base.funcs.get(name, f).summary,
                               "signature": f.signature(), "snippet": example,
                               "templates": BLOCK_TEMPLATES.get(f.module)})
    newest = se.newest_release(lib.name)
    shots = set(os.listdir(os.path.join(repo, "docs"))) if os.path.isdir(os.path.join(repo, "docs")) else set()
    return {
        "name": lib.name,
        "version": lib.version,
        "current": base.version,  # differs: the document is on an older release
        # the release swiss upgrade moves it to, when there is a newer one
        "upgrade": newest if newest and _vt(newest) > _vt(lib.version) else None,
        "templates": templates,
        "blocks": sorted(blocks, key=lambda b: b["name"]),
        "scaffolds": [{"name": n, "summary": s,
                       "image": ("%s-1.png" % n) if ("%s-1.png" % n) in shots else None}
                      for n, s in scaffolds(repo)],
        "yaml": {"top": se.YAML_TOP, "section": se.YAML_SECTION,
                 # a skill level only where the CV shows it
                 "entry": [e for e in se.YAML_ENTRY if e[0] != "level" or "cv" not in lib.funcs
                           or any(p.name == "skills-style" for p in lib.funcs["cv"].params)],
                 "contact": [k for k, _ in se.YAML_CONTACT]},
        "languages": lib.languages,  # those of the release the document uses
        "accent": _hex(lib.tokens.get("accent", ("",))[0]) or "#e2001a",
        "tokens": {k: {"default": d, "doc": doc} for k, (d, doc, _) in lib.tokens.items()},
    }


# ============================================================================
# HTTP
# ============================================================================

STATIC_TYPES = {".html": "text/html; charset=utf-8", ".js": "text/javascript; charset=utf-8",
                ".css": "text/css; charset=utf-8", ".ttf": "font/ttf", ".png": "image/png",
                ".svg": "image/svg+xml"}


class Handler(http.server.BaseHTTPRequestHandler):
    server_version = "swiss-ui"
    session: Session = None
    token = ""
    ui_dir = ""
    repo = ""
    library = None
    quiet = True

    def log_message(self, fmt, *args):
        if not self.quiet:
            sys.stderr.write("swiss ui: " + fmt % args + "\n")

    # ---- helpers ----------------------------------------------------------------
    def _host_ok(self):
        host = (self.headers.get("Host") or "").lower()
        port = self.server.server_address[1]
        return host in ("127.0.0.1:%d" % port, "localhost:%d" % port)

    def _send(self, code, body, ctype="application/json; charset=utf-8", cache=False):
        if isinstance(body, (dict, list)):
            body = json.dumps(body).encode("utf-8")
        elif isinstance(body, str):
            body = body.encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "max-age=3600" if cache else "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Referrer-Policy", "no-referrer")
        if ctype.startswith("text/html"):
            self.send_header("Content-Security-Policy",
                             "default-src 'self'; img-src 'self' data: blob:; style-src 'self'; "
                             "script-src 'self'; font-src 'self'; frame-ancestors 'none'")
        self.end_headers()
        self.wfile.write(body)

    def _error(self, code, message):
        self._send(code, {"error": message})

    def _length(self, limit, what):
        try:
            n = int(self.headers.get("Content-Length") or 0)
        except ValueError:
            raise ValueError("bad Content-Length")
        if n < 0 or n > limit:
            raise ValueError("%s too large (max %d MB)" % (what, limit // (1024 * 1024)))
        return n

    def _json_body(self):
        n = self._length(20 * 1024 * 1024, "request")
        body = json.loads(self.rfile.read(n).decode("utf-8") or "{}") if n else {}
        if not isinstance(body, dict):
            raise ValueError("the request must be a JSON object")
        return body

    def _static(self, base, rel):
        path = os.path.realpath(os.path.join(base, rel))
        if not path.startswith(os.path.realpath(base) + os.sep) or not os.path.isfile(path):
            return self._error(404, "not found")
        ext = os.path.splitext(path)[1]
        with open(path, "rb") as f:
            data = f.read()
        if rel == "index.html":
            data = data.replace(b"__SWISS_TOKEN__", self.token.encode())
        self._send(200, data, STATIC_TYPES.get(ext, "application/octet-stream"),
                   cache=ext in (".ttf", ".png"))

    # ---- routing ----------------------------------------------------------------
    def do_GET(self):
        self._route("GET")

    def do_POST(self):
        self._route("POST")

    def _route(self, method):
        try:
            self._dispatch(method)
        except Exception as e:  # the last line: every request gets an answer
            sys.stderr.write("swiss ui: %s: %s\n" % (type(e).__name__, e))
            try:
                self._error(500, "internal error (%s)" % type(e).__name__)
            except OSError:
                pass

    def _dispatch(self, method):
        if not self._host_ok():
            return self._error(403, "bad host")
        url = urllib.parse.urlparse(self.path)
        q = dict(urllib.parse.parse_qsl(url.query))
        path = url.path
        if method == "GET" and path in ("/", "/index.html"):
            return self._static(self.ui_dir, "index.html")
        if method == "GET" and path.startswith("/ui/"):
            return self._static(self.ui_dir, path[4:])
        if method == "GET" and path.startswith("/fonts/"):
            return self._static(os.path.join(self.repo, "fonts"), path[7:])
        if method == "GET" and path.startswith("/shots/"):
            return self._static(os.path.join(self.repo, "docs"), path[7:])
        if not path.startswith("/api/"):
            return self._error(404, "not found")
        given = self.headers.get("X-Swiss-Token", "").encode("utf-8", "replace")
        if not secrets.compare_digest(given, self.token.encode()):
            return self._error(403, "missing token")
        s = self.session
        try:
            if method == "GET" and path == "/api/library":
                return self._send(200, s.library())
            if method == "GET" and path == "/api/state":
                return self._send(200, {
                    "dir": s.dir, "home": os.path.expanduser("~"),
                    "main": s.rel(s.main) if s.main else None,
                    "files": s.files() if s.main else [],
                    "empty": not os.listdir(s.dir) if os.path.isdir(s.dir) else True,
                })
            if method == "GET" and path == "/api/doc":
                return self._send(200, s.document(q.get("file")))
            if method == "GET" and path == "/api/build":
                return self._send(200, s.compile(force=q.get("force") == "1"))
            if method == "GET" and path == "/api/mtimes":
                files = s.files() if s.main else []
                return self._send(200, {f: s.mtime(s.resolve(f)) for f in files})
            if method == "GET" and path == "/api/page":
                p = s.page(q.get("v", "0"), int(q.get("n", "1")))
                with open(p, "rb") as f:
                    # no caching: version numbers start again with every server
                    return self._send(200, f.read(), "image/svg+xml")
            if method == "POST" and path == "/api/save":
                b = self._json_body()
                args = b.get("args") or {}
                if not isinstance(b.get("file"), str) or not isinstance(args, dict) \
                        or not all(isinstance(v, str) or v is None for v in args.values()) \
                        or not isinstance(b.get("body"), (str, type(None))):
                    raise ValueError("file, args (text values) and body expected")
                mtime = s.save(b["file"], b.get("mtime"), args, b.get("body"))
                args = {}
                if b["file"].endswith(".typ"):
                    with open(s.resolve(b["file"]), encoding="utf-8") as f:
                        args = arg_values(f.read(), s.templates)
                return self._send(200, {"mtime": mtime, "build": s.compile(), "args": args})
            if method == "POST" and path == "/api/grid":
                s.grid = bool(self._json_body().get("on"))
                return self._send(200, s.compile(force=True, grid_only=True))
            if method == "POST" and path == "/api/data":
                b = self._json_body()
                if not isinstance(b.get("file"), str):
                    raise ValueError("file expected")
                mtime = s.save_data(b["file"], b.get("mtime"), b["value"])
                return self._send(200, {"mtime": mtime, "build": s.compile()})
            if method == "POST" and path == "/api/upload":
                name = os.path.basename(q.get("name", "")).strip()
                name = re.sub(r"[^\w.\- ]", "_", name).lstrip(".") or "file"
                n = self._length(50 * 1024 * 1024, "file")
                data = self.rfile.read(n)
                if len(data) != n:
                    raise ValueError("the upload was cut off")
                return self._send(200, {"name": s.rel(_store(s, name, data))})
            if method == "POST" and path == "/api/open":
                if s.main is None:
                    raise ValueError("no document yet")
                pdf = os.path.splitext(s.main)[0] + ".pdf"
                if not os.path.isfile(pdf) or os.path.islink(pdf):
                    raise ValueError("no PDF yet: fix the errors first")
                opener = "open" if sys.platform == "darwin" else "xdg-open"
                subprocess.Popen([opener, pdf], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
                return self._send(200, {"ok": True, "pdf": os.path.basename(pdf)})
            if method == "POST" and path == "/api/new":
                b = self._json_body()
                template, folder = b.get("template", ""), b.get("folder") or ""
                if not isinstance(template, str) or not isinstance(folder, str):
                    raise ValueError("template and folder expected as text")
                main = s.create(template, folder.strip())
                return self._send(200, {"main": main, "dir": s.dir})
            return self._error(404, "unknown api")
        except FileExistsError as e:
            return self._error(409, str(e))
        except (PermissionError, FileNotFoundError) as e:
            return self._error(404, str(e))
        except IsADirectoryError as e:
            return self._error(400, "%s is a folder" % os.path.basename(e.filename or ""))
        except OSError as e:
            return self._error(400, e.strerror or str(e))
        except (ValueError, KeyError, TypeError, UnicodeDecodeError, json.JSONDecodeError,
                RecursionError, subprocess.SubprocessError) as e:
            return self._error(400, str(e))


def _store(session, name, data):
    """Write an upload under a free name; the same file already there is reused."""
    stem, ext = os.path.splitext(name)
    target, i = session.resolve(name), 2
    while True:
        if os.path.isfile(target):
            with open(target, "rb") as f:
                if f.read() == data:
                    return target
        elif not os.path.lexists(target):
            try:
                # O_EXCL: a second upload of the same name cannot overwrite this one
                fd = os.open(target, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o666)
            except FileExistsError:
                continue
            with os.fdopen(fd, "wb") as f:
                f.write(data)
            return target
        target, i = session.resolve("%s-%d%s" % (stem, i, ext)), i + 1


class _Server(http.server.ThreadingHTTPServer):
    daemon_threads = True

    def server_bind(self):
        # http.server looks up the full host name here (socket.getfqdn), a
        # reverse DNS lookup that can stall the start for many seconds; this
        # server answers on 127.0.0.1 only and never needs the name.
        socketserver.TCPServer.server_bind(self)
        self.server_name, self.server_port = self.server_address[:2]


def serve(session, repo, port=0, quiet=True):
    token = secrets.token_urlsafe(24)
    handler = type("H", (Handler,), {
        "session": session, "token": token, "repo": repo, "quiet": quiet,
        "ui_dir": os.path.join(repo, "ui"),
    })
    httpd = _Server(("127.0.0.1", port), handler)
    url = "http://127.0.0.1:%d/" % httpd.server_address[1]
    return httpd, url, token


def main(argv=None):
    ap = argparse.ArgumentParser(prog="swiss ui", description=__doc__.split("\n")[0])
    ap.add_argument("target", nargs="?", default=".")
    ap.add_argument("--repo", default=os.path.dirname(os.path.dirname(os.path.realpath(__file__))))
    ap.add_argument("--fonts", default=None)
    ap.add_argument("--swiss", default=None, help="path of the swiss CLI (for new documents)")
    ap.add_argument("--port", type=int, default=0)
    ap.add_argument("--no-open", action="store_true", help="do not open the browser")
    args = ap.parse_args(argv)

    target = os.path.abspath(os.path.expanduser(args.target))
    if not os.path.exists(target):
        if target.endswith(".typ"):
            ap.error("%s does not exist" % args.target)
        os.makedirs(target)
    lib = se.Library(args.repo)
    session = Session(lib, args.fonts or os.path.join(args.repo, "fonts"),
                      args.swiss or os.path.join(args.repo, "bin", "swiss"), target)
    try:
        httpd, url, _ = serve(session, args.repo, args.port, quiet=True)
    except OSError as e:
        print("swiss ui: cannot listen on port %d: %s" % (args.port, e.strerror), file=sys.stderr)
        session.close()
        return 1
    what = session.rel(session.main) if session.main else "new document"
    print("swiss ui: %s in %s" % (what, session.dir))
    print("          %s   (Ctrl+C to stop)" % url)
    sys.stdout.flush()
    if not args.no_open:
        threading.Timer(0.3, lambda: webbrowser.open(url)).start()

    def stop(signum, frame):
        raise KeyboardInterrupt
    for sig in (signal.SIGTERM, signal.SIGHUP):
        signal.signal(sig, stop)
    try:
        httpd.serve_forever()
    except KeyboardInterrupt:
        print("\nswiss ui: stopped")
    finally:
        httpd.server_close()
        session.close()
    return 0


if __name__ == "__main__":
    sys.exit(main())
