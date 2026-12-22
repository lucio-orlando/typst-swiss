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
import struct
import subprocess
import sys
import tempfile
import unittest
import zlib

REPO = os.path.dirname(os.path.dirname(os.path.realpath(__file__)))
REFS = os.path.join(REPO, "tests", "visual")
DIFFS = os.path.join(REFS, "diff")
PPI = "40"
# Pixels that may differ (anti-aliasing between platforms) before a page
# counts as changed, as a share of all pixels.
TOLERANCE = 0.0005
HAS_TYPST = shutil.which("typst") is not None


def sources():
    """(name, file) of every document the tests render."""
    out = []
    for f in sorted(glob.glob(os.path.join(REPO, "examples", "*", "main.typ"))):
        out.append(("example-" + os.path.basename(os.path.dirname(f)), f))
    for f in sorted(glob.glob(os.path.join(REPO, "tests", "options", "*.typ"))):
        out.append(("option-" + os.path.splitext(os.path.basename(f))[0], f))
    return out


def references(name):
    """The reference pages of one document, in page order."""
    pat = re.compile(re.escape(name) + r"-(\d+)\.png$")
    found = [(int(m.group(1)), f) for f in os.listdir(REFS) if (m := pat.match(f))]
    return [os.path.join(REFS, f) for _, f in sorted(found)]


def render(src, out_dir):
    """Render every page of src as out_dir/page-N.png; returns the files."""
    os.makedirs(out_dir, exist_ok=True)
    cmd = ["typst", "compile", "--root", REPO, "--font-path", os.path.join(REPO, "fonts"),
           "--ignore-system-fonts", "--ppi", PPI]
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

def read_png(path):
    with open(path, "rb") as f:
        data = f.read()
    pos, idat, width = 8, b"", 0
    while pos < len(data):
        n, kind = struct.unpack(">I4s", data[pos:pos + 8])
        body = data[pos + 8:pos + 8 + n]
        if kind == b"IHDR":
            width, height, depth, color = struct.unpack(">IIBB", body[:10])
            if depth != 8 or color not in (2, 6):
                raise ValueError("unsupported PNG: %s" % path)
            bpp = 4 if color == 6 else 3
        elif kind == b"IDAT":
            idat += body
        pos += 12 + n
    raw = zlib.decompress(idat)
    stride = width * bpp
    rows, prev = [], bytearray(stride)
    for y in range(height):
        start = y * (stride + 1)
        kind, line = raw[start], bytearray(raw[start + 1:start + 1 + stride])
        for i in range(stride):
            a = line[i - bpp] if i >= bpp else 0
            b = prev[i]
            c = prev[i - bpp] if i >= bpp else 0
            if kind == 1:
                line[i] = (line[i] + a) & 255
            elif kind == 2:
                line[i] = (line[i] + b) & 255
            elif kind == 3:
                line[i] = (line[i] + (a + b) // 2) & 255
            elif kind == 4:
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                line[i] = (line[i] + (a if pa <= pb and pa <= pc else b if pb <= pc else c)) & 255
        # As RGB rows, alpha composited over white.
        if bpp == 4:
            rgb = bytearray(width * 3)
            for x in range(width):
                al = line[x * 4 + 3]
                for k in range(3):
                    rgb[x * 3 + k] = (line[x * 4 + k] * al + 255 * (255 - al)) // 255
            rows.append(rgb)
        else:
            rows.append(bytes(line))
        prev = line
    return width, height, rows


def write_png(path, width, height, rows):
    raw = b"".join(b"\0" + bytes(r) for r in rows)

    def chunk(kind, body):
        return struct.pack(">I", len(body)) + kind + body + struct.pack(">I", zlib.crc32(kind + body))

    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0))
                + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def compare(ref, new, diff_path):
    """Share of changed pixels; writes a diff image when any changed."""
    w1, h1, a = read_png(ref)
    w2, h2, b = read_png(new)
    w, h = max(w1, w2), max(h1, h2)
    white = bytes([255, 255, 255])

    def px(rows, rw, rh, x, y):
        return bytes(rows[y][x * 3:x * 3 + 3]) if x < rw and y < rh else white

    changed, mid = 0, []
    for y in range(h):
        line = bytearray()
        for x in range(w):
            p, q = px(a, w1, h1, x, y), px(b, w2, h2, x, y)
            if max(abs(p[k] - q[k]) for k in range(3)) > 24:
                changed += 1
                line += bytes([226, 0, 26])
            else:
                g = 255 - (255 - sum(p) // 3) // 4
                line += bytes([g, g, g])
        mid.append(line)
    share = changed / float(w * h)
    if changed:
        gap = bytes([200, 200, 200]) * 4
        rows = [b"".join(px(a, w1, h1, x, y) for x in range(w)) + gap
                + bytes(mid[y]) + gap + b"".join(px(b, w2, h2, x, y) for x in range(w)) for y in range(h)]
        os.makedirs(os.path.dirname(diff_path), exist_ok=True)
        write_png(diff_path, w * 3 + 8, h, rows)
    return share


@unittest.skipUnless(HAS_TYPST, "typst not on PATH")
class VisualTest(unittest.TestCase):
    maxDiff = None

    def test_pages_match_references(self):
        problems = []
        with tempfile.TemporaryDirectory() as tmp:
            for name, src in sources():
                with self.subTest(document=name):
                    pages = render(src, os.path.join(tmp, name))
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
        for name, src in sources():
            for i, page in enumerate(render(src, os.path.join(tmp, name)), 1):
                shutil.copy(page, os.path.join(REFS, "%s-%d.png" % (name, i)))
                n += 1
    print("%d reference pages in %s" % (n, os.path.relpath(REFS, REPO)))


if __name__ == "__main__":
    if "--update" in sys.argv:
        update()
    else:
        unittest.main()
