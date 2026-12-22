"""Tests for bin/swiss_png.py, the page comparison of swiss upgrade and
the visual tests.  Run: python3 -m unittest discover -s tests -p 'png_test.py'
"""
import os
import sys
import tempfile
import unittest

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(REPO, "bin"))
import swiss_png as sp  # noqa: E402

WHITE, BLACK = bytes([255, 255, 255]), bytes([0, 0, 0])


def page(width, height, dark=()):
    """RGB rows, white, with the pixels in `dark` black."""
    return [b"".join(BLACK if (x, y) in dark else WHITE for x in range(width)) for y in range(height)]


class PngTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)

    def path(self, name):
        return os.path.join(self.tmp.name, name)

    def test_round_trip(self):
        rows = page(5, 3, dark={(1, 1), (4, 2)})
        sp.write_png(self.path("a.png"), 5, 3, rows)
        self.assertEqual(sp.read_png(self.path("a.png")), (5, 3, [bytes(r) for r in rows]))

    def test_the_same_page_has_no_changes(self):
        sp.write_png(self.path("a.png"), 4, 4, page(4, 4, {(0, 0)}))
        self.assertEqual(sp.compare(self.path("a.png"), self.path("a.png"), self.path("d.png")), 0)
        self.assertFalse(os.path.exists(self.path("d.png")))

    def test_changed_pixels_and_the_comparison_image(self):
        sp.write_png(self.path("a.png"), 4, 4, page(4, 4))
        sp.write_png(self.path("b.png"), 4, 4, page(4, 4, {(1, 1), (2, 2)}))
        share = sp.compare(self.path("a.png"), self.path("b.png"), self.path("d.png"))
        self.assertAlmostEqual(share, 2 / 16)
        w, h, rows = sp.read_png(self.path("d.png"))
        self.assertEqual((w, h), (4 * 3 + 8, 4))  # before | changes | after
        self.assertEqual(rows[1][(4 + 4 + 1) * 3:(4 + 4 + 2) * 3], bytes([226, 0, 26]))

    def test_a_missing_page_counts_as_blank(self):
        sp.write_png(self.path("b.png"), 3, 2, page(3, 2, {(0, 0)}))
        self.assertAlmostEqual(sp.compare(None, self.path("b.png"), self.path("d.png")), 1 / 6)

    def test_pages_of_different_sizes(self):
        sp.write_png(self.path("a.png"), 2, 2, page(2, 2))
        sp.write_png(self.path("b.png"), 3, 2, page(3, 2))
        self.assertEqual(sp.compare(self.path("a.png"), self.path("b.png"), self.path("d.png")), 0)

    def test_not_a_png(self):
        with open(self.path("x.png"), "wb") as f:
            f.write(b"hello")
        with self.assertRaises(ValueError):
            sp.read_png(self.path("x.png"))

    def test_command_line(self):
        sp.write_png(self.path("b.png"), 2, 2, page(2, 2, {(0, 0)}))
        self.assertEqual(sp.main(["diff", "-", "-", self.path("d.png")]), 2)
        self.assertEqual(sp.main(["nope"]), 2)


if __name__ == "__main__":
    unittest.main()
