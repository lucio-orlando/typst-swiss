"""Visual regression tests: every page of every example and option test,
rendered and compared with a reference image in tests/visual/.

Run:     python3 -m unittest discover -s tests -p 'visual_test.py'
Update:  python3 tests/visual_test.py --update   (after an intended change;
         look at the new images in git before committing them)

A page that differs writes tests/visual/diff/<name>.png: the reference on
the left, the new page on the right, and between them the reference in
light grey with every changed pixel in red. Pages are rendered with the
bundled fonts only and a fixed date, so they are the same on every machine.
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
REFS = os.path.join(REPO, "tests", "visual")
DIFFS = os.path.join(REFS, "diff")
PPI = "40"
# Pixels that may differ (anti-aliasing between platforms) before a page
# counts as changed, as a share of all pixels.
TOLERANCE = 0.0005
HAS_TYPST = shutil.which("typst") is not None


def modes(src):
    """The layouts an option test asks for: `// modes: one-sided two-sided
    hang-0` builds it once per mode, with --input swiss-mode=<mode>."""
    with open(src, encoding="utf-8") as f:
        m = re.search(r"^// modes: *(.+)$", f.read(), re.M)
    return m.group(1).split() if m else []


def sources():
    """(name, file, extra typst arguments) of every document the tests render."""
    out = []
    for f in sorted(glob.glob(os.path.join(REPO, "examples", "*", "main.typ"))):
        out.append(("example-" + os.path.basename(os.path.dirname(f)), f, []))
    for f in sorted(glob.glob(os.path.join(REPO, "tests", "options", "*.typ"))):
        name = "option-" + os.path.splitext(os.path.basename(f))[0]
        found = modes(f)
        if not found:
            out.append((name, f, []))
        for mode in found:
            out.append((name + "-" + mode, f, ["--input", "swiss-mode=" + mode]))
    return out


def references(name):
    """The reference pages of one document, in page order."""
    pat = re.compile(re.escape(name) + r"-(\d+)\.png$")
    found = [(int(m.group(1)), f) for f in os.listdir(REFS) if (m := pat.match(f))]
    return [os.path.join(REFS, f) for _, f in sorted(found)]


def render(src, out_dir, extra=()):
    """Render every page of src as out_dir/page-N.png; returns the files."""
    os.makedirs(out_dir, exist_ok=True)
    cmd = ["typst", "compile", "--root", REPO, "--font-path", os.path.join(REPO, "fonts"),
           "--ignore-system-fonts", "--ppi", PPI] + list(extra)
    with open(src, encoding="utf-8") as f:
        if "dossier.with" in f.read():
            folder = os.path.dirname(src)
            p = subprocess.run([os.path.join(REPO, "bin", "swiss"), "__pages", folder, REPO,
                                os.path.join(folder, os.path.basename(folder) + ".pdf")],
                               capture_output=True, text=True, check=True)
            cmd += ["--input", "swiss-pages=" + p.stdout.strip()]
    env = dict(os.environ, SOURCE_DATE_EPOCH="1767225600")
    p = subprocess.run(cmd + [src, os.path.join(out_dir, "page-{0p}.png")],
                       capture_output=True, text=True, env=env)
    if p.returncode != 0:
        raise RuntimeError(p.stderr)
    return sorted(glob.glob(os.path.join(out_dir, "page-*.png")))


# ---- PNG in plain Python (8-bit RGB / RGBA, as typst writes them) -----------

sys.path.insert(0, os.path.join(REPO, "bin"))
from swiss_png import compare  # noqa: E402


@unittest.skipUnless(HAS_TYPST, "typst not on PATH")
class VisualTest(unittest.TestCase):
    maxDiff = None

    def test_pages_match_references(self):
        problems = []
        with tempfile.TemporaryDirectory() as tmp:
            for name, src, extra in sources():
                with self.subTest(document=name):
                    pages = render(src, os.path.join(tmp, name), extra)
                    refs = references(name)
                    if len(refs) != len(pages):
                        problems.append("%s: %d pages, the reference has %d" % (name, len(pages), len(refs)))
                        continue
                    for i, (ref, new) in enumerate(zip(refs, pages), 1):
                        with open(ref, "rb") as f1, open(new, "rb") as f2:
                            if f1.read() == f2.read():
                                continue
                        diff = os.path.join(DIFFS, "%s-%d.png" % (name, i))
                        share = compare(ref, new, diff)
                        if share > TOLERANCE:
                            problems.append("%s page %d: %.2f%% of the pixels changed, see %s"
                                            % (name, i, share * 100, os.path.relpath(diff, REPO)))
        self.assertEqual(problems, [], "\n" + "\n".join(problems)
                         + "\nIf the change is intended: python3 tests/visual_test.py --update")


def update():
    """Render everything again and replace the references."""
    for f in glob.glob(os.path.join(REFS, "*.png")):
        os.remove(f)
    shutil.rmtree(DIFFS, ignore_errors=True)
    with tempfile.TemporaryDirectory() as tmp:
        n = 0
        for name, src, extra in sources():
            for i, page in enumerate(render(src, os.path.join(tmp, name), extra), 1):
                shutil.copy(page, os.path.join(REFS, "%s-%d.png" % (name, i)))
                n += 1
    print("%d reference pages in %s" % (n, os.path.relpath(REFS, REPO)))


if __name__ == "__main__":
    if "--update" in sys.argv:
        update()
    else:
        unittest.main()
