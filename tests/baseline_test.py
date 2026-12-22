"""Baseline grid: every line of text in the single-column CV sits on a grid
of half lines (2 mm) from the top margin, counted from the cap height of
body text.

Run:  python3 -m unittest discover -s tests -p 'baseline_test.py'

The pages are rendered as SVG, where every line of text is a group with its
baseline in a transform; the nested translations add up to its position.
"""

import os
import re
import shutil
import subprocess
import tempfile
import unittest

REPO = os.path.dirname(os.path.dirname(os.path.realpath(__file__)))
HAS_TYPST = shutil.which("typst") is not None
PT_PER_MM = 72 / 25.4
TOP, BOTTOM, PAGE = 16.0, 24.0, 297.0   # mm, default A4 tokens
CAP = 0.727 * 9 / PT_PER_MM              # cap height of 9pt body text, mm
STEP = 2.0                               # half a line
TOLERANCE = 0.1

# (document, pages to check; None = all)
DOCUMENTS = [
    ("examples/cv/main.typ", None),
    ("tests/options/cv-single.typ", None),
    ("tests/options/cv-auto.typ", None),
    ("tests/options/cv-ats.typ", None),
    ("examples/dossier/main.typ", [3]),   # the CV inside the dossier
]


def baselines(svg):
    """Positions (mm from the top) of the text lines of one SVG page."""
    out, stack = [], []
    for m in re.finditer(r"<(/?)g\b([^>]*)>", svg):
        if m.group(1):
            stack.pop()
            continue
        attrs = m.group(2)
        dy = 0.0
        t = re.search(r'transform="translate\(([-\d.e]+)(?:[ ,]([-\d.e]+))?\)"', attrs)
        mt = re.search(r'transform="matrix\(1 0 0 -1 ([-\d.e]+) ([-\d.e]+)\)"', attrs)
        if mt:
            dy = float(mt.group(2))
        elif t:
            dy = float(t.group(2) or 0)
        stack.append(dy)
        if mt:
            out.append(sum(stack) / PT_PER_MM)
    return sorted(set(round(y, 3) for y in out))


def off_grid(ys):
    bad = []
    for y in ys:
        if y > PAGE - BOTTOM:   # footer
            continue
        r = (y - TOP - CAP) % STEP
        r = min(r, STEP - r)
        if r > TOLERANCE:
            bad.append("%.2f mm (%.2f off)" % (y, r))
    return bad


@unittest.skipUnless(HAS_TYPST, "typst not on PATH")
class BaselineTest(unittest.TestCase):
    def test_cv_lines_sit_on_the_grid(self):
        problems = []
        with tempfile.TemporaryDirectory() as tmp:
            for rel, pages in DOCUMENTS:
                src = os.path.join(REPO, rel)
                cmd = ["typst", "compile", "--root", REPO, "--font-path", os.path.join(REPO, "fonts"),
                       "--ignore-system-fonts", "--format", "svg"]
                if "dossier" in rel:
                    folder = os.path.dirname(src)
                    counts = subprocess.run([os.path.join(REPO, "bin", "swiss"), "__pages", folder, REPO,
                                             os.path.join(folder, "dossier.pdf")],
                                            capture_output=True, text=True, check=True).stdout.strip()
                    cmd += ["--input", "swiss-pages=" + counts]
                name = rel.replace("/", "-")
                subprocess.run(cmd + [src, os.path.join(tmp, name + "-{p}.svg")], check=True,
                               capture_output=True)
                files = sorted((f for f in os.listdir(tmp) if f.startswith(name + "-")),
                               key=lambda f: int(f.rsplit("-", 1)[1].split(".")[0]))
                for i, f in enumerate(files, 1):
                    if pages and i not in pages:
                        continue
                    with open(os.path.join(tmp, f), encoding="utf-8") as fh:
                        ys = baselines(fh.read())
                    self.assertTrue(ys, "%s page %d has no text" % (rel, i))
                    for b in off_grid(ys):
                        problems.append("%s page %d: line at %s" % (rel, i, b))
        self.assertEqual(problems, [], "\n" + "\n".join(problems))


if __name__ == "__main__":
    unittest.main()
