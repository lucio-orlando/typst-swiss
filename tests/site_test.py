"""The documentation site: it builds, every link and anchor resolves (the
build stops otherwise), no Markdown is left over, and every setting of the
templates can be found.

Run:  python3 -m unittest discover -s tests -p 'site_test.py'
"""

import glob
import os
import re
import shutil
import subprocess
import sys
import tempfile
import unittest

REPO = os.path.dirname(os.path.dirname(os.path.realpath(__file__)))


class SiteTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.out = tempfile.mkdtemp()
        cls.build = subprocess.run([sys.executable, os.path.join(REPO, "site", "build.py"), "--out", cls.out],
                                 capture_output=True, text=True)

    @classmethod
    def tearDownClass(cls):
        shutil.rmtree(cls.out)

    def read(self, rel):
        with open(os.path.join(self.out, rel), encoding="utf-8") as f:
            return f.read()

    def test_builds_with_all_links_resolved(self):
        self.assertEqual(self.build.returncode, 0, self.build.stdout + self.build.stderr)
        for page in ["index.html", "docs/index.html", "docs/templates/cv.html", "docs/cli.html", "CHANGELOG.html"]:
            self.assertTrue(os.path.exists(os.path.join(self.out, page)), page)
        self.assertTrue(os.path.exists(os.path.join(self.out, ".nojekyll")))

    def test_no_markdown_left(self):
        for f in glob.glob(os.path.join(self.out, "**", "*.html"), recursive=True):
            with open(f, encoding="utf-8") as fh:
                s = fh.read()
            text = re.sub(r"<[^>]+>", "", re.sub(r"<pre>.*?</pre>|<code>.*?</code>", "", s, flags=re.S))
            for pat in [r"\]\(", r"\*\*", r"(?<![\w`])`", r"^#+ "]:
                self.assertIsNone(re.search(pat, text, re.M), "%s: %s" % (os.path.relpath(f, self.out), pat))

    def test_links_stay_relative(self):
        # The site lives in a sub-folder on GitHub Pages.
        for f in glob.glob(os.path.join(self.out, "**", "*.html"), recursive=True):
            with open(f, encoding="utf-8") as fh:
                for href in re.findall(r'(?:href|src)="([^"]+)"', fh.read()):
                    self.assertFalse(href.startswith("/"), "%s: %s" % (f, href))

    def test_a_jump_lands_at_the_start_of_a_section(self):
        # the section carries the anchor: its heading is sticky and would be
        # found at the bottom of the section when coming from further down
        for f in glob.glob(os.path.join(self.out, "**", "*.html"), recursive=True):
            text = self.read(os.path.relpath(f, self.out))
            self.assertNotRegex(text, r"<h2 id=\"(?![^\"]*-title\")", f)
            ids = re.findall(r'\sid="([^"]+)"', text)
            self.assertEqual(sorted(set(i for i in ids if ids.count(i) > 1)), [], f)

    def test_every_setting_has_an_anchor_and_a_search_entry(self):
        cv = self.read("docs/templates/cv.html")
        self.assertIn('id="setting-photo"', cv)
        self.assertIn('<section id="settings" aria-labelledby="settings-title"><h2 id="settings-title">', cv)
        index = self.read("assets/search-index.js")
        self.assertIn('"u": "docs/templates/cv.html#setting-photo"', index)
        self.assertIn('"u": "docs/templates/letter.html#setting-window"', index)

    def test_every_doc_page_is_in_the_navigation(self):
        # A page left out of NAV is not built: nobody would find it.
        sys.path.insert(0, os.path.join(REPO, "site"))
        import build
        listed = set(build.PAGES)
        for md in glob.glob(os.path.join(REPO, "docs", "**", "*.md"), recursive=True):
            self.assertIn(os.path.relpath(md, REPO), listed)

    def test_the_current_page_unfolds_its_sections(self):
        page = self.read("docs/header-footer.html")
        nav = page[page.index('<nav id="nav"'):page.index("</nav>")]
        self.assertIn('aria-current="page">Header and footer</a><ul class="sub">', nav)
        self.assertIn('<a href="#what-you-can-put-in-a-slot">', nav)
        self.assertIn('<p class="eyebrow">Make it yours</p>', page)
        # other pages stay folded
        self.assertNotIn('#all-tokens"', nav)

    def test_search_finds_a_feature_by_other_words(self):
        index = self.read("assets/search-index.js")
        entry = re.search(r'\{[^{}]*"u": "docs/house-style.html"[^{}]*\}', index).group(0)
        self.assertIn("brand", entry)
        self.assertIn("window.SEARCH_SUGGEST", index)
        # the search comments are words for the index, not text on the page
        self.assertNotIn("search:", self.read("docs/house-style.html"))



sys.path.insert(0, os.path.join(REPO, "site"))
import build  # noqa: E402  (the site builder, for its parts)


class PartsTest(unittest.TestCase):
    def test_a_link_url_is_left_as_written(self):
        out = build.inline("[x](https://example.com/_static_/a.html)", lambda href, image: href)
        self.assertIn('href="https://example.com/_static_/a.html"', out)

    def test_an_unclosed_fence_stops_the_build(self):
        with self.assertRaises(ValueError):
            build.parse(["```typ", "#x", "## Lost heading"])

    def test_a_foreign_folder_is_never_cleared(self):
        d = tempfile.mkdtemp()
        self.addCleanup(shutil.rmtree, d)
        for f in ("index.html", "assets/site.js", "blog/post.html"):
            os.makedirs(os.path.dirname(os.path.join(d, f)), exist_ok=True)
            open(os.path.join(d, f), "w").close()
        with self.assertRaises(SystemExit):
            build.clear_out(d)
        self.assertTrue(os.path.exists(os.path.join(d, "blog", "post.html")))

    def test_bad_arguments_are_refused(self):
        for args in (["--serve", "abc"], ["stray"], ["--serve", "99999"]):
            p = subprocess.run([sys.executable, os.path.join(REPO, "site", "build.py")] + args,
                               capture_output=True, text=True)
            self.assertEqual(p.returncode, 2, args)


if __name__ == "__main__":
    unittest.main()


def has_releases():
    p = subprocess.run(["git", "-C", REPO, "tag", "--list", "v*"], capture_output=True, text=True)
    return p.returncode == 0 and bool(p.stdout.split())


@unittest.skipUnless(has_releases(), "no release tags (a shallow clone)")
class VersionsTest(unittest.TestCase):
    """--all: the newest release at the start, older ones in folders, one
    switch on every page that leads to the same page in another version."""

    @classmethod
    def setUpClass(cls):
        cls.out = tempfile.mkdtemp()
        cls.build = subprocess.run([sys.executable, os.path.join(REPO, "site", "build.py"), "--all", "--out", cls.out],
                                   capture_output=True, text=True)
        tags = subprocess.run(["git", "-C", REPO, "tag", "--list", "v*", "--sort=-v:refname"],
                              capture_output=True, text=True).stdout.split()
        cls.newest, cls.older = tags[0][1:], [t[1:] for t in tags[1:]]

    @classmethod
    def tearDownClass(cls):
        shutil.rmtree(cls.out)

    def read(self, rel):
        with open(os.path.join(self.out, rel), encoding="utf-8") as f:
            return f.read()

    def test_every_release_has_its_folder(self):
        self.assertEqual(self.build.returncode, 0, self.build.stdout + self.build.stderr)
        self.assertTrue(os.path.exists(os.path.join(self.out, "index.html")))
        for v in self.older:
            self.assertTrue(os.path.exists(os.path.join(self.out, v, "index.html")), v)
        self.assertFalse(os.path.exists(os.path.join(self.out, self.newest)))

    def test_every_relative_link_resolves(self):
        bad = []
        for f in glob.glob(os.path.join(self.out, "**", "*.html"), recursive=True):
            with open(f, encoding="utf-8") as fh:
                for href in re.findall(r'(?:href|src)="([^"#]+)', fh.read()):
                    if re.match(r"^(https?:|mailto:|data:)", href):
                        continue
                    if not os.path.exists(os.path.normpath(os.path.join(os.path.dirname(f), href))):
                        bad.append("%s: %s" % (os.path.relpath(f, self.out), href))
        self.assertEqual(bad[:10], [])

    def test_the_switch_leads_to_the_same_page(self):
        old = self.older[-1]
        page = self.read(old + "/docs/install.html")
        self.assertIn('<details class="versions">', page)
        self.assertIn('href="../../docs/install.html"', page)            # the newest
        self.assertIn('href="../../%s/docs/install.html" aria-current' % old, page)
        self.assertIn('class="version-note"', page)
        self.assertIn('name="robots" content="noindex"', page)
        start = self.read("docs/install.html")
        self.assertNotIn('class="version-note"', start)
        self.assertNotIn("noindex", start)

    def test_a_page_an_old_release_lacks_leads_to_its_start(self):
        old = self.older[-1]
        newer = [p for p in glob.glob(os.path.join(self.out, "docs", "**", "*.html"), recursive=True)
                 if not os.path.exists(os.path.join(self.out, old, os.path.relpath(p, self.out)))]
        self.assertTrue(newer, "the oldest release has every page")
        rel = os.path.relpath(newer[0], self.out)
        up = "../" * rel.count("/")
        self.assertIn('href="%s%s/index.html"' % (up, old), self.read(rel))
