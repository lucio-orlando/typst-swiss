"""Tests for swiss ui: editing the template call, YAML output and the HTTP API.

Run:  python3 -m unittest discover -s tests -p 'ui_test.py'
The API tests need typst on the PATH; they use a temporary package folder,
so the installed @local/swiss is not touched.
"""

import copy
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import threading
import time
import types
import unittest
import unittest.mock
import urllib.error
import urllib.request

REPO = os.path.dirname(os.path.dirname(os.path.realpath(__file__)))
sys.path.insert(0, os.path.join(REPO, "bin"))

import swiss_edit as se  # noqa: E402
import swiss_ui as su  # noqa: E402

LIB = se.Library(REPO)
TEMPLATES = {n for n, f in LIB.funcs.items() if f.is_template}
HAS_TYPST = shutil.which("typst") is not None


class ScannerTest(unittest.TestCase):
    def test_find_close_skips_strings_comments_and_markup(self):
        src = '(a: "x)", b: [text ) "quote ( in markup" #f("y]")] , // )\n c: 1)'
        self.assertEqual(su.find_close(src, 0), len(src) - 1)
        # in markup a quote is text: the bracket after it closes the block
        self.assertEqual(su.find_close('[a "b] c"]', 0), 5)

    def test_find_close_skips_inline_code_in_markup(self):
        src = '#show: report.with(\n  title: "T",\n  abstract: [Use `a]` here],\n)\nbody'
        self.assertEqual(su.find_close(src, src.index("(")), src.index(")\nbody"))

    def test_args_with_content_blocks(self):
        src = '#show: onepager.with(\n  title: "T",\n  sidebar: [\n    #stat("4", [x]) "q [ ]"\n  ],\n  footer: [a]\n)\nBody'
        self.assertEqual(su.arg_values(src, TEMPLATES),
                         {"title": '"T"', "sidebar": '[\n    #stat("4", [x]) "q [ ]"\n  ]', "footer": "[a]"})

    def test_unknown_show_is_ignored(self):
        self.assertIsNone(su.find_show("#show: heading.with(x: 1)\n", TEMPLATES))


class SetArgTest(unittest.TestCase):
    def setUp(self):
        with open(os.path.join(REPO, "scaffolds", "cv", "main.typ"), encoding="utf-8") as f:
            self.cv = f.read()

    def test_switches_on_a_commented_line_in_place(self):
        out = su.set_arg(self.cv, TEMPLATES, "sidebar-side", '"right"')
        self.assertIn('  sidebar-side: "right",  // with a `sidebar:` list', out)
        self.assertNotIn('// sidebar-side: "right"', out)

    def test_adds_new_arguments_before_the_paren(self):
        out = su.set_arg(self.cv, TEMPLATES, "footer", "none")
        self.assertIn("  footer: none,\n)", out)

    def test_replace_and_remove(self):
        out = su.set_arg(self.cv, TEMPLATES, "label-columns", "2")
        out = su.set_arg(out, TEMPLATES, "label-columns", "3")
        self.assertIn("label-columns: 3,", out)
        out = su.set_arg(out, TEMPLATES, "label-columns", None)
        self.assertNotIn("label-columns", out.split("// sidebar-columns")[1].split("profile-size")[0])
        self.assertEqual(out.count("\n"), self.cv.count("\n") - 1)

    def test_body_is_untouched(self):
        out = su.set_arg(self.cv, TEMPLATES, "accent", 'rgb("#0050b4")')
        body = self.cv[su.find_show(self.cv, TEMPLATES).end:]
        self.assertTrue(out.endswith(body))

    def test_single_line_call(self):
        src = '#show: swiss.with(title: "A")\nBody\n'
        self.assertEqual(su.set_arg(src, TEMPLATES, "date", "auto"),
                         '#show: swiss.with(title: "A", date: auto)\nBody\n')
        self.assertEqual(su.set_arg(src, TEMPLATES, "title", None), "#show: swiss.with()\nBody\n")

    def test_bare_show_gets_with(self):
        self.assertEqual(su.set_arg("#show: swiss\nBody", TEMPLATES, "title", '"X"'),
                         '#show: swiss.with(\n  title: "X",\n)\nBody')

    def test_last_argument_without_comma(self):
        src = '#show: swiss.with(\n  title: "A"\n)\n'
        self.assertEqual(su.set_arg(src, TEMPLATES, "date", "auto"),
                         '#show: swiss.with(\n  title: "A",\n  date: auto,\n)\n')

    def test_remove_multiline_argument(self):
        src = '#show: onepager.with(\n  title: "T",\n  sidebar: [\n    x\n  ],\n  head-fill: "accent",\n)\n'
        self.assertEqual(su.set_arg(src, TEMPLATES, "sidebar", None),
                         '#show: onepager.with(\n  title: "T",\n  head-fill: "accent",\n)\n')


class YamlTest(unittest.TestCase):
    VALUE = {
        "name": "Max Muster",
        "contact": {"Email": "max@example.ch", "Phone": "+41790000000", "Web": "https://example.ch"},
        "profile": "Line one\nline two: with colon",
        "sections": [
            {"title": "Experience", "entries": [
                {"date": "2021–present", "title": "Lead: design", "bullets": ["yes", "2024-05-01", "#hash", "- dash", "  space"]},
                {"date": 2020, "tags": []},
            ]},
        ],
        "empty": None,
        "flag": True,
    }

    def test_quotes_where_needed(self):
        out = su.yaml_dump(self.VALUE)
        self.assertIn("name: Max Muster\n", out)
        self.assertIn('  Phone: "+41790000000"\n', out)
        self.assertIn('          - "yes"\n', out)
        self.assertIn("profile: |-\n  Line one\n  line two: with colon\n", out)

    # text that a block scalar cannot hold exactly, or that YAML reads as a line break
    AWKWARD = {"indented": "  first\nsecond", "blank end": "a\n\n", "tab": "\tx\ny",
               "pasted": "one\u2028two", "nel": "a\x85b", "bom": "\ufeffstart"}

    def round_trip(self, value):
        d = tempfile.mkdtemp()
        try:
            with open(os.path.join(d, "data.yaml"), "w", encoding="utf-8") as f:
                f.write(su.yaml_dump(value))
            s = su.Session.__new__(su.Session)
            s.dir = d
            return su.Session.read_yaml(s, os.path.join(d, "data.yaml"))
        finally:
            shutil.rmtree(d)

    @unittest.skipUnless(HAS_TYPST, "typst not installed")
    def test_round_trip_through_typst(self):
        self.assertEqual(self.round_trip(self.VALUE), self.VALUE)

    @unittest.skipUnless(HAS_TYPST, "typst not installed")
    def test_awkward_text_survives(self):
        self.assertEqual(self.round_trip(self.AWKWARD), self.AWKWARD)


@unittest.skipUnless(HAS_TYPST, "typst not installed")
class ApiTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.mkdtemp()
        pkg = os.path.join(cls.tmp, "packages", "local", LIB.name)
        os.makedirs(pkg)
        os.symlink(REPO, os.path.join(pkg, LIB.version))
        cls.old_env = os.environ.get("TYPST_PACKAGE_PATH")
        os.environ["TYPST_PACKAGE_PATH"] = os.path.join(cls.tmp, "packages")
        cls.doc = os.path.join(cls.tmp, "cv")
        shutil.copytree(os.path.join(REPO, "scaffolds", "cv"), cls.doc)
        # Pinned to the development version, as swiss new --dev does.
        main = os.path.join(cls.doc, "main.typ")
        with open(main, encoding="utf-8") as f:
            text = re.sub(r"@local/%s:[0-9.]+" % LIB.name, "@local/%s:%s" % (LIB.name, LIB.version), f.read())
        with open(main, "w", encoding="utf-8") as f:
            f.write(text)
        session = su.Session(LIB, os.path.join(REPO, "fonts"), os.path.join(REPO, "bin", "swiss"), cls.doc)
        cls.httpd, cls.url, cls.token = su.serve(session, REPO, 0)
        cls.session = session
        threading.Thread(target=cls.httpd.serve_forever, daemon=True).start()

    @classmethod
    def tearDownClass(cls):
        cls.httpd.shutdown()
        cls.httpd.server_close()
        cls.session.close()
        if cls.old_env is None:
            os.environ.pop("TYPST_PACKAGE_PATH", None)
        else:
            os.environ["TYPST_PACKAGE_PATH"] = cls.old_env
        shutil.rmtree(cls.tmp)

    def call(self, path, payload=None, token=True, host=None, raw=None):
        data = None
        headers = {}
        if token:
            headers["X-Swiss-Token"] = self.token
        if host:
            headers["Host"] = host
        if payload is not None:
            data = json.dumps(payload).encode()
            headers["Content-Type"] = "application/json"
        if raw is not None:
            data = raw
        req = urllib.request.Request(self.url.rstrip("/") + path, data=data, headers=headers)
        try:
            with urllib.request.urlopen(req, timeout=60) as r:
                body = r.read()
                return r.status, (json.loads(body) if r.headers.get_content_type() == "application/json" else body)
        except urllib.error.HTTPError as e:
            with e:
                return e.code, json.loads(e.read() or b"{}")

    def test_page_carries_token_and_api_needs_it(self):
        with urllib.request.urlopen(self.url, timeout=10) as r:
            self.assertIn(self.token.encode(), r.read())
        self.assertEqual(self.call("/api/state", token=False)[0], 403)
        self.assertEqual(self.call("/api/state", host="evil.example:80")[0], 403)

    def test_document_model(self):
        code, d = self.call("/api/doc?file=main.typ")
        self.assertEqual(code, 200)
        self.assertEqual(d["template"], "cv")
        self.assertEqual(d["args"], {"data": "data"})
        self.assertEqual(d["data"]["file"], "data.yaml")
        self.assertEqual(d["data"]["value"]["name"], "First Last")

    def test_stays_inside_the_folder(self):
        self.assertEqual(self.call("/api/doc?file=../../etc/hosts")[0], 404)
        code, r = self.call("/api/upload?name=../evil.txt", raw=b"x")
        self.assertEqual(code, 200)
        self.assertEqual(r["name"], "evil.txt")
        self.assertTrue(os.path.exists(os.path.join(self.doc, "evil.txt")))
        os.remove(os.path.join(self.doc, "evil.txt"))

    def test_bad_requests_are_refused(self):
        # a JSON list, settings that are not text, a missing file name
        self.assertEqual(self.call("/api/save", raw=b"[1]")[0], 400)
        self.assertEqual(self.call("/api/save", {"file": "main.typ", "args": {"name": 5}})[0], 400)
        self.assertEqual(self.call("/api/data", {"value": {}})[0], 400)

    def test_only_the_files_of_the_document(self):
        hidden = os.path.join(self.doc, ".secret.typ")
        with open(hidden, "w") as f:
            f.write("x")
        try:
            self.assertEqual(self.call("/api/doc?file=.secret.typ")[0], 404)
            self.assertEqual(self.call("/api/save", {"file": ".secret.typ", "body": "y"})[0], 404)
            # data is only written to a YAML file
            self.assertEqual(self.call("/api/data", {"file": "main.typ", "value": "x"})[0], 404)
            with open(hidden) as f:
                self.assertEqual(f.read(), "x")
        finally:
            os.remove(hidden)

    def test_odd_requests_get_an_answer(self):
        os.mkdir(os.path.join(self.doc, "photos.typ"))
        try:
            self.assertEqual(self.call("/api/doc?file=photos.typ")[0], 404)
        finally:
            os.rmdir(os.path.join(self.doc, "photos.typ"))
        self.assertEqual(self.call("/api/new", {"folder": 5})[0], 400)
        req = urllib.request.Request(self.url + "api/state", headers={"X-Swiss-Token": "\u00e4"})
        with self.assertRaises(urllib.error.HTTPError) as e:
            urllib.request.urlopen(req, timeout=10)
        self.assertEqual(e.exception.code, 403)
        e.exception.close()

    def test_an_open_bracket_keeps_the_file(self):
        main = os.path.join(self.doc, "main.typ")
        with open(main, encoding="utf-8") as f:
            before = f.read()
        _, d = self.call("/api/doc?file=main.typ")
        code, r = self.call("/api/save", {"file": "main.typ", "mtime": d["mtime"], "args": {"accent": "rgb("}})
        self.assertEqual(code, 400)
        self.assertIn("not closed", r["error"])
        with open(main, encoding="utf-8") as f:
            self.assertEqual(f.read(), before)

    def test_files_outside_the_folder_are_not_listed(self):
        outside = os.path.join(self.tmp, "outside.typ")
        with open(outside, "w") as f:
            f.write("x")
        link = os.path.join(self.doc, "linked.typ")
        os.symlink(outside, link)
        try:
            _, state = self.call("/api/state")
            self.assertNotIn("linked.typ", state["files"])
            code, mtimes = self.call("/api/mtimes")
            self.assertEqual(code, 200)
            self.assertNotIn("linked.typ", mtimes)
        finally:
            os.remove(link)

    def test_save_settings_body_and_data(self):
        _, d = self.call("/api/doc?file=main.typ")
        code, r = self.call("/api/save", {"file": "main.typ", "mtime": d["mtime"],
                                          "args": {"accent": 'rgb("#0050b4")'},
                                          "body": d["body"] + "\n#cv-section(\"More\")[x]\n"})
        self.assertEqual(code, 200, r)
        self.assertEqual(r["build"]["state"], "ok", r["build"])
        self.assertEqual(r["args"]["accent"], 'rgb("#0050b4")')
        with open(os.path.join(self.doc, "main.typ"), encoding="utf-8") as f:
            text = f.read()
        self.assertIn('  accent: rgb("#0050b4"),', text)
        self.assertIn('#cv-section("More")[x]', text)
        # the old mtime is now stale: a second writer is refused
        self.assertEqual(self.call("/api/save", {"file": "main.typ", "mtime": d["mtime"], "body": "x"})[0], 409)

        value = d["data"]["value"]
        value["name"] = "Erika Muster"
        code, r = self.call("/api/data", {"file": "data.yaml", "mtime": d["data"]["mtime"], "value": value})
        self.assertEqual(code, 200, r)
        _, d2 = self.call("/api/doc?file=main.typ")
        self.assertEqual(d2["data"]["value"], value)

        _, b = self.call("/api/build")
        code, svg = self.call("/api/page?v=%d&n=1" % b["pages_version"])
        self.assertEqual(code, 200)
        self.assertTrue(svg.startswith(b"<svg"))

    def test_grid_only_in_the_preview(self):
        def page():
            _, b = self.call("/api/build")
            return self.call("/api/page?v=%d&n=1" % b["pages_version"])[1]
        plain = page()
        def pdf():
            with open(os.path.join(self.doc, "main.pdf"), "rb") as f:
                return f.read()
        before = pdf()
        code, b = self.call("/api/grid", {"on": True})
        self.assertEqual((code, b["state"]), (200, "ok"))
        self.assertGreater(len(page()), len(plain))
        self.assertEqual(pdf(), before)
        self.call("/api/grid", {"on": False})
        self.assertEqual(len(page()), len(plain))

    def test_each_page_carries_a_fingerprint_of_its_content(self):
        first = self.session.compile(force=True)
        self.assertEqual(len(first["hashes"]), first["pages"])
        again = self.session.compile(force=True)
        self.assertNotEqual(again["version"], first["version"])
        self.assertEqual(again["hashes"], first["hashes"])  # nothing to fetch again
        self.assertNotEqual(self.call("/api/grid", {"on": True})[1]["hashes"], first["hashes"])
        self.assertEqual(self.call("/api/grid", {"on": False})[1]["hashes"], first["hashes"])

    def test_a_pdf_that_links_elsewhere_is_not_written_through(self):
        target = os.path.join(self.tmp, "elsewhere.pdf")
        with open(target, "wb") as f:
            f.write(b"keep")
        pdf = os.path.join(self.doc, "main.pdf")
        self.session.compile(force=True)
        os.replace(pdf, pdf + ".bak")
        os.symlink(target, pdf)
        try:
            b = self.session.compile(force=True)
            self.assertEqual(b["state"], "error")
            self.assertTrue(any("link to another file" in e["message"] for e in b["errors"]), b["errors"])
            with open(target, "rb") as f:
                self.assertEqual(f.read(), b"keep")
        finally:
            os.remove(pdf)
            os.replace(pdf + ".bak", pdf)
            self.session.compile(force=True)

    def test_errors_are_reported(self):
        _, d = self.call("/api/doc?file=main.typ")
        code, r = self.call("/api/save", {"file": "main.typ", "mtime": d["mtime"], "body": d["body"] + "\n#nope\n"})
        self.assertEqual(r["build"]["state"], "error")
        self.assertIn("nope", r["build"]["errors"][0]["message"])
        _, d = self.call("/api/doc?file=main.typ")
        self.call("/api/save", {"file": "main.typ", "mtime": d["mtime"], "body": d["body"].replace("\n#nope\n", "")})

    def test_new_document_in_an_empty_folder(self):
        empty = os.path.join(self.tmp, "fresh")
        os.makedirs(empty)
        s = su.Session(LIB, os.path.join(REPO, "fonts"), os.path.join(REPO, "bin", "swiss"), empty)
        try:
            self.assertIsNone(s.main)
            with self.assertRaises(ValueError):
                s.create("nope", "")
            self.assertEqual(s.create("blank", ""), "main.typ")
            self.assertEqual(s.compile(force=True)["state"], "ok")
        finally:
            s.close()


class ServeTest(unittest.TestCase):
    def test_starts_without_looking_up_the_host_name(self):
        # the lookup can hang for seconds on a Mac without reverse DNS
        def slow(*_):
            raise AssertionError("socket.getfqdn was called")
        tmp = tempfile.mkdtemp()
        self.addCleanup(shutil.rmtree, tmp)
        session = su.Session(LIB, os.path.join(REPO, "fonts"), "swiss", tmp)
        self.addCleanup(session.close)
        with unittest.mock.patch("socket.getfqdn", slow):
            httpd, url, _ = su.serve(session, REPO, 0)
        self.addCleanup(httpd.server_close)
        self.assertTrue(httpd.daemon_threads)
        self.assertEqual(httpd.server_name, "127.0.0.1")
        self.assertTrue(url.startswith("http://127.0.0.1:"))


class RunAllTest(unittest.TestCase):
    """The pages and the PDF build at the same time."""

    PY = sys.executable

    def test_at_the_same_time_with_all_their_output(self):
        t = time.time()
        r = su._run_all([[self.PY, "-c", "import time; time.sleep(1); print('a')"],
                         # more than a pipe holds: it must not stop the build
                         [self.PY, "-c", "import time; time.sleep(1); print('b' * 300000)"],
                         [self.PY, "-c", "import sys; sys.exit(3)"]], tempfile.gettempdir(), 30)
        self.assertLess(time.time() - t, 1.9)
        self.assertEqual(r[0], (0, "a\n"))
        self.assertEqual((r[1][0], len(r[1][1])), (0, 300001))
        self.assertEqual(r[2][0], 3)

    def test_a_build_that_takes_too_long_is_stopped(self):
        t = time.time()
        with self.assertRaises(subprocess.TimeoutExpired):
            su._run_all([[self.PY, "-c", "import time; time.sleep(30)"]], tempfile.gettempdir(), 0.5)
        self.assertLess(time.time() - t, 5)


class LibraryJsonTest(unittest.TestCase):
    def test_kinds(self):
        j = su.library_json(LIB, REPO)
        kinds = {p["name"]: p["kind"] for p in j["templates"]["swiss"]["params"]}
        self.assertEqual(kinds["title"], "text")
        self.assertEqual(kinds["heading-style"], "choice")
        self.assertEqual(kinds["show-grid"], "bool")
        self.assertEqual(kinds["accent"], "color")
        self.assertEqual(kinds["tokens"], "tokens")
        self.assertEqual(kinds["header"], "band")
        self.assertEqual(kinds["footer"], "band")
        self.assertEqual(kinds["logo"], "file")
        cv = {p["name"]: p["kind"] for p in j["templates"]["cv"]["params"]}
        self.assertEqual(cv["photo"], "file")
        self.assertEqual(j["accent"], "#e2001a")
        self.assertIn("blank", [s["name"] for s in j["scaffolds"]])
        # the Design form reads the token defaults
        self.assertEqual(j["tokens"]["size"]["default"], "(small: 7.5pt, body: 9pt, large: 13pt, display: 28pt)")
        for key in ("unit", "gutter", "margin", "gray", "stroke", "figures", "emphasis", "links", "marker", "strict"):
            self.assertIn(key, j["tokens"])

    def test_fields_take_what_the_setting_takes(self):
        j = su.library_json(LIB, REPO)
        kind = lambda t, n: next((p["kind"], p["values"]) for p in j["templates"][t]["params"] if p["name"] == n)
        # values from the doc comment that are types, not values, are not offered
        self.assertEqual(kind("invoice", "discount"), ("code", []))      # 5% or 50
        self.assertEqual(kind("invoice", "qr-bill"), ("code", []))       # (iban: ..)
        self.assertEqual(kind("invoice", "number"), ("text", []))
        self.assertEqual(kind("dossier", "window"), ("choice", ['"right"', '"left"']))
        self.assertEqual(kind("worksheet", "variant"), ("choice", ["auto", "none", '"A"', '"B"']))

    def test_the_insert_menu_has_blocks_for_the_text(self):
        j = su.library_json(LIB, REPO)
        blocks = {b["name"]: b for b in j["blocks"]}
        for name in ("timeline", "terminal", "code", "theorem", "comment", "placeholder", "decision",
                     "exercise", "statement", "stat", "callout", "span-row"):
            self.assertIn(name, blocks)
            self.assertTrue(blocks[name]["snippet"].startswith(("#" + name, "#show: " + name)), name)
        # helpers for code and the values of a header and footer are no blocks
        for name in ("leading", "span-width", "make-tokens", "check-tokens", "page-number", "logo", "md"):
            self.assertNotIn(name, blocks)
        self.assertEqual(blocks["statement"]["templates"], ["slides"])
        self.assertEqual(blocks["sidenote"]["templates"], ["report", "thesis"])
        self.assertEqual(blocks["action"]["templates"], ["minutes"])
        self.assertEqual(blocks["cv-entry"]["templates"], ["cv", "dossier"])
        self.assertIsNone(blocks["callout"]["templates"])
        # a summary is one whole sentence, the example stands apart
        for b in blocks.values():
            self.assertFalse(b["summary"].endswith((":", "e.g", "i.e", ",")), b["name"])
            self.assertNotIn("`#", b["summary"], b["name"])
        self.assertEqual(blocks["callout"]["summary"], "Highlighted box with an accent bar")
        self.assertEqual(blocks["appendix"]["summary"], "Switch to appendix numbering")


class OlderReleaseTest(unittest.TestCase):
    """A document on an older release gets that release's settings: a newer
    one could be swallowed by an old template without a word."""

    def test_settings_and_blocks_of_the_release_it_imports(self):
        tmp = tempfile.mkdtemp()
        self.addCleanup(shutil.rmtree, tmp)
        old = os.path.join(tmp, "packages", "local", LIB.name, "0.0.1")
        shutil.copytree(os.path.join(REPO, "src"), os.path.join(old, "src"))
        shutil.copy(os.path.join(REPO, "lib.typ"), old)
        with open(os.path.join(old, "typst.toml"), "w") as f:
            f.write('[package]\nname = "%s"\nversion = "0.0.1"\n' % LIB.name)
        # the old release: no anonymous CV, and no Example lines yet
        for root, _, files in os.walk(os.path.join(old, "src")):
            for n in files:
                path = os.path.join(root, n)
                with open(path, encoding="utf-8") as f:
                    text = re.sub(r"(?m)^/// Example:.*\n", "", f.read())
                if n == "i18n.typ":  # and no Spanish yet
                    text = re.sub(r"(?ms)^  es: \(.*?^  \),\n", "", text)
                if n == "cv.typ":
                    text = re.sub(r"(?m)^/// - anonymous:.*\n(///   .*\n)*", "", text)
                    text = re.sub(r"(?m)^  anonymous: false,\n", "", text)
                with open(path, "w", encoding="utf-8") as f:
                    f.write(text)
        doc = os.path.join(tmp, "cv")
        os.makedirs(doc)
        with open(os.path.join(doc, "main.typ"), "w", encoding="utf-8") as f:
            f.write('#import "@local/%s:0.0.1": *\n#show: cv.with(data: (name: "Max"))\n' % LIB.name)
        with unittest.mock.patch.dict(os.environ, {"TYPST_PACKAGE_PATH": os.path.join(tmp, "packages")}):
            s = su.Session(LIB, os.path.join(REPO, "fonts"), "swiss", doc)
            self.addCleanup(s.close)
            j = s.library()
        self.assertEqual((j["version"], j["current"]), ("0.0.1", LIB.version))
        names = {p["name"] for p in j["templates"]["cv"]["params"]}
        self.assertNotIn("anonymous", names)
        self.assertIn("skills-style", names)
        self.assertIn("level", [k for k, _ in j["yaml"]["entry"]])
        # the languages of that release, not those of this version
        self.assertEqual(j["languages"], ["en", "de", "fr", "it"])
        self.assertIn("es", su.library_json(LIB, REPO)["languages"])
        # this version's examples serve the old release's blocks
        blocks = {b["name"]: b for b in j["blocks"]}
        self.assertEqual(blocks["callout"]["snippet"], LIB.funcs["callout"].example)
        self.assertEqual(su.library_json(LIB, REPO)["current"], LIB.version)

    def test_the_note_names_a_newer_release_and_only_then(self):
        tmp = tempfile.mkdtemp()
        self.addCleanup(shutil.rmtree, tmp)
        root = os.path.join(tmp, "packages", "local", LIB.name)
        for v in ("0.0.1", "0.0.2", "0.0.10"):
            os.makedirs(os.path.join(root, v))
            open(os.path.join(root, v, ".swiss-release"), "w").close()
        os.makedirs(os.path.join(root, "0.0.30"))  # not a release: no mark
        old, newest = copy.copy(LIB), copy.copy(LIB)
        old.version, newest.version = "0.0.2", "0.0.10"
        with unittest.mock.patch.dict(os.environ, {"TYPST_PACKAGE_PATH": os.path.join(tmp, "packages")}):
            self.assertEqual(se.newest_release(LIB.name), "0.0.10")  # 10 after 2, not before
            self.assertEqual(su.library_json(old, REPO, LIB)["upgrade"], "0.0.10")
            # on the newest release: no note, though this version is newer still
            self.assertIsNone(su.library_json(newest, REPO, LIB)["upgrade"])
            self.assertIsNone(su.library_json(LIB, REPO)["upgrade"])
        with unittest.mock.patch.dict(os.environ, {"TYPST_PACKAGE_PATH": os.path.join(tmp, "none")}):
            self.assertIsNone(se.newest_release(LIB.name))

    def test_an_example_that_needs_newer_settings_is_left_out(self):
        new = types.SimpleNamespace(funcs={"callout": types.SimpleNamespace(params=[types.SimpleNamespace(name="type")]),
                                           "placeholder": types.SimpleNamespace(params=[])})
        old = types.SimpleNamespace(funcs={"callout": types.SimpleNamespace(params=[])})
        self.assertFalse(su._fits('#callout(type: "note")[x]', old, new))       # setting not there yet
        self.assertFalse(su._fits("#callout[#placeholder[x]]", old, new))       # function not there yet
        self.assertTrue(su._fits("#callout[A note.]", old, new))


@unittest.skipUnless(HAS_TYPST, "typst not on PATH")
class BuildsTest(unittest.TestCase):
    """What swiss ui writes builds: every block of the insert menu as it is
    inserted, in a template that offers it, and every value a setting offers
    (a choice, on and off), in the template's starter document."""

    # Builds that need more than the library: a download, a picture.
    NEEDS = {"qr-code", "full-image"}

    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.mkdtemp()
        pkg = os.path.join(cls.tmp, "packages", "local", LIB.name)
        os.makedirs(pkg)
        os.symlink(REPO, os.path.join(pkg, LIB.version))
        cls.env = dict(os.environ, TYPST_PACKAGE_PATH=os.path.join(cls.tmp, "packages"))
        cls.lib = su.library_json(LIB, REPO)

    @classmethod
    def tearDownClass(cls):
        shutil.rmtree(cls.tmp)

    def starter(self, template):
        d = os.path.join(self.tmp, template)
        if not os.path.exists(d):
            shutil.copytree(os.path.join(REPO, "scaffolds", "blank" if template == "swiss" else template), d)
            # Every file pinned to the development version, as swiss new --dev does.
            for root, _, files in os.walk(d):
                for name in files:
                    if name.endswith(".typ"):
                        path = os.path.join(root, name)
                        with open(path, encoding="utf-8") as f:
                            text = re.sub(r"@local/%s:[0-9.]+" % LIB.name, "@local/%s:%s" % (LIB.name, LIB.version), f.read())
                        with open(path, "w", encoding="utf-8") as f:
                            f.write(text)
        with open(os.path.join(d, "main.typ"), encoding="utf-8") as f:
            return d, f.read()

    def build(self, job):
        d, name, src = job
        path = os.path.join(d, name + ".typ")
        with open(path, "w", encoding="utf-8") as f:
            f.write(src)
        p = subprocess.run(["typst", "compile", "--font-path", os.path.join(REPO, "fonts"), path, path[:-4] + ".pdf"],
                           capture_output=True, text=True, env=self.env)
        return name, p.returncode, p.stderr.strip().split("\n")[0]

    def run_all(self, jobs):
        from concurrent.futures import ThreadPoolExecutor
        with ThreadPoolExecutor(8) as ex:
            return [(n, err) for n, code, err in ex.map(self.build, jobs) if code != 0]

    def test_every_block_builds_as_inserted(self):
        jobs = []
        for b in self.lib["blocks"]:
            if b["name"] in self.NEEDS:
                continue
            t = (b["templates"] or ["swiss"])[0]
            d, src = self.starter(t)
            if t == "report":  # what abbr() and term() look up
                src = su.set_arg(src, TEMPLATES, "abbreviations", '(UI: "User interface")')
                src = su.set_arg(src, TEMPLATES, "glossary", "(Grid: [Columns and rows.])")
            jobs.append((d, "block-" + b["name"], src + "\n\n" + b["snippet"] + "\n"))
        self.assertEqual(self.run_all(jobs), [])

    def test_every_offered_value_builds(self):
        jobs = []
        for t, info in self.lib["templates"].items():
            d, src = self.starter(t)
            for p in info["params"]:
                values = p["values"] if p["kind"] == "choice" else ["true", "false"] if p["kind"] == "bool" else []
                for k, v in enumerate(values):
                    jobs.append((d, "%s-%d" % (p["name"], k), su.set_arg(src, TEMPLATES, p["name"], v)))
        self.assertGreater(len(jobs), 150)
        self.assertEqual(self.run_all(jobs), [])

    def test_a_skill_level_from_the_form_builds(self):
        d, src = self.starter("cv")
        data = su.yaml_dump({"name": "Max Muster", "sections": [{"title": "Languages", "entries": [
            {"label": "German", "level": 5, "text": "Native"}, {"label": "French", "level": 3}]}]})
        self.assertIn("level: 5", data)
        with open(os.path.join(d, "data.yaml"), "w", encoding="utf-8") as f:
            f.write(data)
        src = su.set_arg(src, TEMPLATES, "skills-style", '"squares"')
        self.assertEqual(self.run_all([(d, "levels", src)]), [])


if __name__ == "__main__":
    unittest.main()
