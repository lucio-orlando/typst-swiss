"""Tests for bin/swiss_edit.py:  python3 -m unittest discover -s tests -p 'editor_test.py'

Unit tests for the library model and the completion contexts, plus
end-to-end tests that drive the real editor through a pseudo-terminal.
"""

import fcntl
import os
import pty
import select
import shutil
import struct
import sys
import tempfile
import termios
import time
import unittest
import unittest.mock

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(REPO, "bin"))
import swiss_edit as se  # noqa: E402

LIB = se.Library(REPO)


def complete(text, ft="typ"):
    """Labels offered at the end of `text`."""
    lines = text.split("\n")
    row, col = len(lines) - 1, len(lines[-1])
    if ft == "yaml":
        ctx = se.analyze_yaml(lines, row, col)
    else:
        ctx = se.analyze_typ(LIB, lines, row, col)
    return ctx, [i.label for i in se.filter_items(ctx.items, ctx.prefix)]


class LibraryTest(unittest.TestCase):
    def test_templates_found(self):
        names = {f.name for f in LIB.templates}
        for t in ("swiss", "cv", "report", "letter", "summary", "thesis", "slides", "poster", "onepager", "worksheet"):
            self.assertIn(t, names)

    def test_params_and_docs(self):
        thesis = LIB.funcs["thesis"]
        p = {p.name: p for p in thesis.params}
        self.assertEqual(p["footnotes"].default, '"margin"')
        self.assertEqual(p["footnotes"].values, ['"margin"', '"page"'])
        self.assertEqual(p["two-sided"].values, ["true", "false"])
        self.assertIn("auto", p["figure-placement"].values)
        self.assertTrue(thesis.summary.startswith("Thesis with"))

    def test_every_template_setting_is_described(self):
        # swiss ui and swiss edit show these lines next to each setting
        for f in LIB.templates:
            empty = [p.name for p in f.named if not p.doc.strip()]
            self.assertEqual(empty, [], "%s: settings without a /// line" % f.name)

    def test_free_document_values(self):
        p = {p.name: p for p in LIB.funcs["swiss"].params}
        self.assertEqual(p["heading-style"].values, ['"rule"', '"accent"', '"plain"'])
        self.assertEqual(p["page-numbers"].values, ['"1 / 1"', '"1"', "none"])
        self.assertTrue(LIB.funcs["swiss"].is_template)

    def test_type_words_are_not_values(self):
        p = {p.name: p for p in LIB.funcs["thesis"].params}
        self.assertNotIn("content", p["declaration"].values)

    def test_words_of_the_description_are_not_values(self):
        for doc in ('none (default) | ratio | amount. A share or an amount', 'auto | none | slots (left:, ..)',
                    'none (default) | name | array of names', '100% (default) | a length'):
            self.assertNotIn("amount", se.values_from_doc(doc))
            self.assertNotIn("slots", se.values_from_doc(doc))
            self.assertNotIn("name", se.values_from_doc(doc))
            self.assertNotIn("a", se.values_from_doc(doc))
        self.assertEqual(se.values_from_doc('auto (default) | top | bottom'), ["auto", "top", "bottom"])

    def test_every_setting_of_a_function_is_described(self):
        for f in LIB.funcs.values():
            for p in f.named:
                self.assertTrue(p.doc, "%s(%s:) has no - %s: line" % (f.name, p.name, p.name))
        for key, (_, doc, _) in LIB.tokens.items():
            self.assertTrue(doc, "token %s has no comment" % key)

    def test_the_release_a_document_imports(self):
        tmp = tempfile.mkdtemp()
        self.addCleanup(shutil.rmtree, tmp)
        old = os.path.join(tmp, "local", LIB.name, "0.0.1")
        os.makedirs(old)
        for name in ("lib.typ", "src"):
            os.symlink(os.path.join(REPO, name), os.path.join(old, name))
        with open(os.path.join(old, "typst.toml"), "w") as f:
            f.write('[package]\nname = "%s"\nversion = "0.0.1"\n' % LIB.name)
        env = dict(os.environ, TYPST_PACKAGE_PATH=tmp)
        with unittest.mock.patch.dict(os.environ, env):
            lib = LIB.for_document('#import "@local/%s:0.0.1": *' % LIB.name)
            self.assertEqual(lib.version, "0.0.1")
            self.assertIs(lib, LIB.for_document('#import "@local/%s:0.0.1": *' % LIB.name))  # read once
            self.assertIs(LIB.for_document('#import "@local/%s:%s": *' % (LIB.name, LIB.version)), LIB)
            self.assertIs(LIB.for_document('#import "@local/%s:9.9.9": *' % LIB.name), LIB)  # not installed
            self.assertIs(LIB.for_document('#import "../../lib.typ": *'), LIB)
            # the examples name the release in a comment and import the repo
            self.assertIs(LIB.for_document('//   #import "@local/%s:0.0.1": *\n#import "../../lib.typ": *' % LIB.name), LIB)
            self.assertEqual(LIB.for_document('  #import "@local/%s:0.0.1": *' % LIB.name).version, "0.0.1")

    def test_snippets(self):
        self.assertEqual(LIB.funcs["sidenote"].snippet(True), "sidenote[" + se.CURSOR + "]")
        self.assertEqual(LIB.funcs["stat"].snippet(True), "stat(" + se.CURSOR + ")")
        self.assertEqual(LIB.funcs["exercise"].snippet(True), "exercise(" + se.CURSOR + ")[]")
        self.assertTrue(LIB.funcs["thesis"].snippet(True).startswith("thesis.with(\n"))

    def test_tokens(self):
        self.assertIn("accent", LIB.tokens)
        self.assertEqual(LIB.tokens["size"][2], ["small", "body", "large", "display"])


class CompletionTest(unittest.TestCase):
    def test_header_and_footer_slots(self):
        _, labels = complete("#show: report.with(\n  header: (")
        self.assertEqual(labels, ["left", "middle", "right", "first"])
        _, labels = complete("#show: report.with(\n  footer: (left: [A], ")
        self.assertNotIn("left", labels)
        _, labels = complete("#show: report.with(\n  header: (left: ")
        self.assertIn("logo", labels)
        self.assertIn("page-number", labels)

    def test_hash_in_markup(self):
        ctx, labels = complete("Some text #side")
        self.assertEqual(ctx.kind, "hash")
        self.assertEqual(labels, ["sidenote"])

    def test_templates_after_show_without_a_letter(self):
        ctx, labels = complete("#show: ")
        self.assertEqual(ctx.kind, "show")
        self.assertIn("report", labels)

    def test_token_values(self):
        for key, value in (("figures", '"tabular"'), ("emphasis", '"bold"'), ("links", '"underline"'), ("strict", "false")):
            _, labels = complete("#show: report.with(tokens: (%s: " % key)
            self.assertIn(value, labels, key)

    def test_template_after_show(self):
        ctx, labels = complete("#show: thes")
        self.assertEqual(labels, ["thesis"])
        item = se.filter_items(ctx.items, ctx.prefix)[0]
        self.assertTrue(item.insert.startswith("thesis.with("))

    def test_template_from_hash_adds_show(self):
        ctx, _ = complete("#thes")
        item = [i for i in ctx.items if i.label == "thesis"][0]
        self.assertTrue(item.insert.startswith("show: thesis.with("))

    def test_params_skip_used_ones(self):
        _, labels = complete('#show: thesis.with(\n  title: "X",\n  ')
        self.assertNotIn("title", labels)
        self.assertIn("subtitle", labels)

    def test_params_after_cursor_count_as_used(self):
        text = '#show: thesis.with(\n  \n  draft: true,\n)'
        lines = text.split("\n")
        ctx = se.analyze_typ(LIB, lines, 1, 2)
        self.assertNotIn("draft", [i.label for i in ctx.items])

    def test_values(self):
        _, labels = complete("#show: thesis.with(\n  footnotes: ")
        self.assertEqual(labels, ['"margin"', '"page"'])
        _, labels = complete('#show: thesis.with(\n  footnotes: "p')
        self.assertEqual(labels, ['"page"'])

    def test_tokens(self):
        _, labels = complete("#show: cv.with(\n  tokens: (")
        self.assertIn("accent", labels)
        _, labels = complete("#show: cv.with(\n  tokens: (size: (")
        self.assertEqual(labels, ["small", "body", "large", "display"])
        _, labels = complete("#show: cv.with(\n  tokens: (lang: ")
        self.assertIn('"de"', labels)
        self.assertIn('"es"', labels)

    def test_markup_brackets_and_quotes_do_not_confuse(self):
        self.assertEqual(complete("Item 1) first (see 2 #foc")[1], ["focus"])
        self.assertEqual(complete('He said "hi #sidenot')[1], ["sidenote"])

    def test_nested_content(self):
        self.assertEqual(complete("#exercise(points: 2, title: [T])[\n  #sol")[1], ["solution"])

    def test_comments_and_strings(self):
        self.assertEqual(complete("// #side")[0].kind, "none")
        self.assertEqual(complete('#lorem(4) "#side')[0].kind, "hash")  # quotes are text in markup

    def test_import(self):
        ctx, labels = complete('#import "@lo')
        self.assertEqual(labels, ['"@local/%s:%s": *' % (LIB.name, LIB.version)])

    def test_info_line(self):
        ctx2 = se.analyze_typ(LIB, ['#show: thesis.with(', '  footnotes: "margin",', '  '], 1, 5)
        self.assertIn("margin", ctx2.info)

    def test_yaml_keys(self):
        text = "name: X\nsections:\n  - title: Work\n    entries:\n      - date: 2024\n        b"
        ctx, labels = complete(text, "yaml")
        self.assertEqual(labels, ["bullets"])
        self.assertIn("- ", ctx.items[[i.label for i in ctx.items].index("bullets")].insert)
        _, labels = complete("name: X\nro", "yaml")
        self.assertEqual(labels[0], "role")  # prefix matches first, then substring matches
        _, labels = complete("sections:\n  - title: A\n    e", "yaml")
        self.assertEqual(labels, ["entries"])
        _, labels = complete("sidebar:\n  - title: Hobbies\n    entries:\n      - t", "yaml")
        self.assertIn("text", labels)

    def test_sidebar_values(self):
        _, labels = complete("#show: cv.with(\n  sidebar-side: ")
        self.assertEqual(labels, ['"left"', '"right"', "none"])


class BufferTest(unittest.TestCase):
    def editor(self, text):
        d = tempfile.mkdtemp()
        self.addCleanup(shutil.rmtree, d)
        path = os.path.join(d, "main.typ")
        with open(path, "w") as f:
            f.write(text)
        return se.Editor(path, LIB, build=False)

    def test_snippet_and_single_undo(self):
        ed = self.editor("#side\n")
        ed.cx = 5
        ctx = ed.analyze()
        ed.accept(ctx, se.filter_items(ctx.items, ctx.prefix)[0])
        self.assertEqual(ed.lines[0], "#sidenote[]")
        self.assertEqual(ed.cx, len("#sidenote["))
        ed.undo()
        self.assertEqual(ed.lines[0], "#side")

    def test_enter_between_brackets(self):
        ed = self.editor("#show: thesis.with()\n")
        ed.cx = len("#show: thesis.with(")
        ed.newline()
        self.assertEqual(ed.lines[:3], ["#show: thesis.with(", "  ", ")"])
        self.assertEqual((ed.cy, ed.cx), (1, 2))

    def test_save_keeps_unicode_and_crlf(self):
        ed = self.editor("Grüezi\r\nmitenand\r\n")
        ed.insert("!")
        ed.save()
        with open(ed.path, "rb") as f:
            self.assertEqual(f.read(), "!Grüezi\r\nmitenand\r\n".encode())

    def test_mixed_line_endings_follow_most_lines(self):
        ed = self.editor("a\nb\r\nc\n")
        ed.insert("x")
        ed.save()
        with open(ed.path, "rb") as f:
            self.assertEqual(f.read(), b"xa\nb\nc\n")

    def test_save_that_fails_keeps_the_text(self):
        ed = self.editor("keep\n")
        ed.insert("x")
        os.chmod(os.path.dirname(ed.path), 0o500)
        self.addCleanup(os.chmod, os.path.dirname(ed.path), 0o700)
        ed.save()  # no exception: a message instead
        self.assertTrue(ed.modified)

    def test_changed_on_disk_needs_a_second_save(self):
        ed = self.editor("one\n")
        with open(ed.path, "w") as f:
            f.write("from another program, longer\n")
        ed.insert("x")
        ed.save()
        with open(ed.path) as f:
            self.assertEqual(f.read(), "from another program, longer\n")
        ed.save()
        with open(ed.path) as f:
            self.assertEqual(f.read(), "xone\n")

    def test_save_through_a_link_keeps_the_link(self):
        ed = self.editor("real\n")
        link = os.path.join(os.path.dirname(ed.path), "link.typ")
        os.symlink(ed.path, link)
        ed2 = se.Editor(link, LIB, build=False)
        ed2.insert("x")
        ed2.save()
        self.assertTrue(os.path.islink(link))
        with open(ed.path) as f:
            self.assertEqual(f.read(), "xreal\n")

    def test_backspace_removes_one_tab(self):
        ed = self.editor("\t\tx\n")
        ed.cx = 2
        ed.backspace()
        self.assertEqual(ed.lines[0], "\tx")

    def test_yaml_enter(self):
        ed = self.editor("")
        ed.ft = "yaml"
        ed.lines = ["sections:", "  - title: Work", "    bullets:", "      - First point"]
        ed.cy, ed.cx = 3, len(ed.lines[3])
        ed.newline()
        self.assertEqual(ed.lines[4], "      - ")          # next bullet
        ed.newline()
        self.assertEqual(ed.lines[4], "      ")            # empty bullet ends the list
        ed.cy, ed.cx = 1, len(ed.lines[1])
        ed.newline()
        self.assertEqual(ed.lines[2], "    ")              # more keys of the section
        ed.cy, ed.cx = 3, len(ed.lines[3])
        ed.newline()
        self.assertEqual(ed.lines[4], "      - ")          # "bullets:" opens a list

    def test_find_wraps(self):
        ed = self.editor("alpha\nbeta\nalpha\n")
        ed.cy, ed.cx = 2, 0
        ed.search = "alpha"
        ed.find_next()
        self.assertEqual((ed.cy, ed.cx), (0, 0))

    def test_display_width(self):
        self.assertEqual(se.col_of("ä\tx", 2), 4)
        self.assertEqual(se.idx_of("日本", 2), 1)


@unittest.skipUnless(sys.platform != "win32", "needs a pty")
class EndToEndTest(unittest.TestCase):
    """Type into the real editor through a pseudo-terminal."""

    def run_editor(self, path, keys):
        pid, fd = pty.fork()
        if pid == 0:
            os.environ["TERM"] = "xterm-256color"
            os.environ["LANG"] = os.environ.get("LANG") or "en_US.UTF-8"
            os.execv(sys.executable, [sys.executable, os.path.join(REPO, "bin", "swiss_edit.py"),
                                      "--repo", REPO, "--no-build", path])
        fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", 30, 100, 0, 0))
        out = b""

        def pump(t):
            nonlocal out
            end = time.time() + t
            while time.time() < end:
                r, _, _ = select.select([fd], [], [], 0.05)
                if r:
                    try:
                        out += os.read(fd, 65536)
                    except OSError:
                        return

        pump(0.6)
        for k in keys:
            os.write(fd, k.encode() if isinstance(k, str) else k)
            pump(0.15)
        pump(0.5)
        _, status = os.waitpid(pid, 0)
        os.close(fd)
        return status, out

    def tmpfile(self, name, text=""):
        d = tempfile.mkdtemp()
        self.addCleanup(shutil.rmtree, d)
        path = os.path.join(d, name)
        if text:
            with open(path, "w") as f:
                f.write(text)
        return path

    def test_type_complete_save_quit(self):
        path = self.tmpfile("main.typ")
        status, out = self.run_editor(path, ["#", "s", "i", "d", "e", "\t", "H", "ö", "\x13", "\x11"])
        self.assertEqual(status, 0, out[-500:])
        with open(path, encoding="utf-8") as f:
            self.assertEqual(f.read(), "#sidenote[Hö]\n")

    def test_template_params_and_values(self):
        path = self.tmpfile("main.typ")
        keys = ["#", "s", "h", "o", "w", ":", " ", "t", "h", "e", "s", "\t",   # thesis.with( … )
                "f", "o", "o", "t", "\t",                                     # footnotes: |,
                "\x1bOB", "\t",                                               # second value: "page"
                "\x13", "\x11"]
        status, out = self.run_editor(path, keys)
        self.assertEqual(status, 0, out[-500:])
        with open(path, encoding="utf-8") as f:
            text = f.read()
        self.assertIn('#show: thesis.with(\n  footnotes: "page",\n)', text)

    def test_quit_asks_before_discarding(self):
        path = self.tmpfile("main.typ", "keep\n")
        status, _ = self.run_editor(path, ["x", "\x11", "\x11"])
        self.assertEqual(status, 0)
        with open(path) as f:
            self.assertEqual(f.read(), "keep\n")

    def test_bracketed_paste_is_not_indented(self):
        path = self.tmpfile("main.typ", "")
        paste = "\x1b[200~a(\n  b\n)\x1b[201~"
        status, _ = self.run_editor(path, [paste, "\x13", "\x11"])
        self.assertEqual(status, 0)
        with open(path) as f:
            self.assertEqual(f.read(), "a(\n  b\n)\n")

    def test_arrow_keys_as_ansi_sequences(self):
        path = self.tmpfile("main.typ", "ab\ncd\n")
        status, _ = self.run_editor(path, ["\x1b[B", "\x1b[C", "X", "\x13", "\x11"])
        self.assertEqual(status, 0)
        with open(path) as f:
            self.assertEqual(f.read(), "ab\ncXd\n")

    def test_yaml_keys(self):
        path = self.tmpfile("data.yaml", "name: X\n")
        keys = ["\x05", "\r", "r", "o", "\t", "D", "e", "v", "\x13", "\x11"]
        status, out = self.run_editor(path, keys)
        self.assertEqual(status, 0, out[-500:])
        with open(path) as f:
            self.assertEqual(f.read(), "name: X\nrole: Dev\n")



class ScannerTest(unittest.TestCase):
    def test_block_comments_and_content_blocks(self):
        self.assertEqual(se.matching_close("(a, /* ) */ b)", 0), 13)
        self.assertEqual(se.split_top('a: "x, y", b: /* , */ 2, c: [x, "y], d'),
                         ['a: "x, y"', "b:  2", 'c: [x, "y]', "d"])

    def test_line_comment_after_an_escaped_quote(self):
        self.assertEqual(se.strip_line_comment('subject: "5\\" screen // size", // note'),
                         'subject: "5\\" screen // size", ')


class NamesAfterTest(unittest.TestCase):
    def test_escaped_quotes_and_comments(self):
        self.assertEqual(se.names_after('subtitle: "a \\" b", footnotes: "page")'),
                         {"subtitle", "footnotes"})
        self.assertEqual(se.names_after('a: 1, // b: 2\n c: 3)'), {"a", "c"})


class WriteFileTest(unittest.TestCase):
    def test_never_writes_through_a_planted_link(self):
        with tempfile.TemporaryDirectory() as tmp:
            doc = os.path.join(tmp, "doc")
            os.mkdir(doc)
            outside = os.path.join(tmp, "outside.txt")
            with open(outside, "w") as f:
                f.write("keep")
            main = os.path.join(doc, "main.typ")
            with open(main, "w") as f:
                f.write("old")
            os.chmod(main, 0o600)
            # the temporary names of earlier versions, as links
            for name in ("main.typ.swiss-ui.tmp", ".main.typ.swiss-edit.tmp"):
                os.symlink(outside, os.path.join(doc, name))
            se.write_file(main, "new")
            with open(outside) as f:
                self.assertEqual(f.read(), "keep")
            with open(main) as f:
                self.assertEqual(f.read(), "new")
            self.assertEqual(os.stat(main).st_mode & 0o777, 0o600)
            leftovers = [n for n in os.listdir(doc) if n.endswith(".tmp") and not os.path.islink(os.path.join(doc, n))]
            self.assertEqual(leftovers, [])

    def test_new_file_gets_the_usual_mode(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = os.path.join(tmp, "new.typ")
            se.write_file(path, "x")
            umask = os.umask(0)
            os.umask(umask)
            self.assertEqual(os.stat(path).st_mode & 0o777, 0o666 & ~umask)


if __name__ == "__main__":
    unittest.main()
