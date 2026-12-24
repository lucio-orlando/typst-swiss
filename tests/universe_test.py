"""The package for Typst Universe: universe/build.py builds it, a project
started from it with `typst init` builds, without Inter too, and every
example in its README compiles, as typst/packages checks them.

Run:  python3 -m unittest discover -s tests -p 'universe_test.py'
"""

import os
import re
import shutil
import subprocess
import sys
import tempfile
import unittest

REPO = os.path.dirname(os.path.dirname(os.path.realpath(__file__)))
FONTS = os.path.join(REPO, "fonts")


def version():
    with open(os.path.join(REPO, "typst.toml"), encoding="utf-8") as f:
        return re.search(r'^version\s*=\s*"([^"]+)"', f.read(), re.M).group(1)


class UniverseTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.mkdtemp()
        cls.out = os.path.join(cls.tmp, "out")
        cls.build = subprocess.run([sys.executable, os.path.join(REPO, "universe", "build.py"), "--out", cls.out],
                                   capture_output=True, text=True)
        cls.packages = os.path.join(cls.out, "packages")
        cls.pkg = os.path.join(cls.packages, "preview", "swiss", version())

    @classmethod
    def tearDownClass(cls):
        shutil.rmtree(cls.tmp)

    def setUp(self):
        self.assertEqual(self.build.returncode, 0, self.build.stdout + self.build.stderr)

    def typst(self, *args, cwd=None):
        return subprocess.run(["typst", *args], capture_output=True, text=True, cwd=cwd)

    def compile(self, path, fonts=True):
        args = ["compile", "--package-path", self.packages, "--ignore-system-fonts"]
        if fonts:
            args += ["--font-path", FONTS]
        return self.typst(*args, path)

    def test_manifest(self):
        with open(os.path.join(self.pkg, "typst.toml"), encoding="utf-8") as f:
            toml = f.read()
        self.assertIn('version = "%s"' % version(), toml)
        self.assertIn('[template]\npath = "template"\nentrypoint = "main.typ"\nthumbnail = "thumbnail.png"', toml)
        categories = re.search(r"^categories = \[(.*)\]", toml, re.M).group(1)
        self.assertLessEqual(categories.count(",") + 1, 3)
        for f in ["LICENSE", "LICENSE-MIT-0", "README.md", "lib.typ", "thumbnail.png", "template/data.yaml"]:
            self.assertTrue(os.path.exists(os.path.join(self.pkg, f)), f)

    def test_ships_the_whole_library_and_no_fonts(self):
        for root, _, files in os.walk(os.path.join(REPO, "src")):
            for f in files:
                if f.endswith(".typ"):
                    rel = os.path.relpath(os.path.join(root, f), REPO)
                    self.assertTrue(os.path.exists(os.path.join(self.pkg, rel)), rel)
        for root, _, files in os.walk(self.pkg):
            for f in files:
                self.assertFalse(f.endswith((".ttf", ".otf")), f)

    def test_a_new_project_builds(self):
        work = os.path.join(self.tmp, "init")
        os.makedirs(work, exist_ok=True)
        r = self.typst("init", "--package-path", self.packages, "@preview/swiss:" + version(), "cv", cwd=work)
        self.assertEqual(r.returncode, 0, r.stderr)
        main = os.path.join(work, "cv", "main.typ")
        r = self.compile(main)
        self.assertEqual((r.returncode, r.stderr.strip()), (0, ""))
        # without Inter it still builds, with a warning about the font only
        r = self.compile(main, fonts=False)
        self.assertEqual(r.returncode, 0, r.stderr)
        warnings = set(re.findall(r"^warning: (.*)$", r.stderr, re.M))
        self.assertEqual(warnings, {"unknown font family: inter"})

    def test_readme_examples_compile(self):
        with open(os.path.join(self.pkg, "README.md"), encoding="utf-8") as f:
            readme = f.read()
        self.assertNotIn("{{version}}", readme)
        blocks = re.findall(r"^```(typ|typst|typc)\n(.*?)^```", readme, re.M | re.S)
        self.assertGreaterEqual(len(blocks), 3)
        for i, (_, code) in enumerate(blocks):
            self.assertIn('"@preview/swiss:%s"' % version(), code)
            path = os.path.join(self.tmp, "readme-%d.typ" % i)
            with open(path, "w", encoding="utf-8") as f:
                f.write(code)
            r = self.compile(path)
            self.assertEqual((r.returncode, r.stderr.strip()), (0, ""), code)


if __name__ == "__main__":
    unittest.main()
