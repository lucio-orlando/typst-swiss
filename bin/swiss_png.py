"""PNG pages for swiss: read and write 8-bit RGB(A) PNGs and compare two
pages, with no packages beyond the standard library (Python 3.9+).

    python3 swiss_png.py diff <before.png|-> <after.png|-> <out.png>

writes the comparison of two pages to out.png (before on the left, after on
the right, and between them the before page in light grey with every
changed pixel in red) and prints the share of changed pixels in percent.
"-" stands for a page that is missing on that side. Used by swiss upgrade
and the visual tests.
"""
import os
import struct
import sys
import zlib


def read_png(path):
    with open(path, "rb") as f:
        data = f.read()
    if not data.startswith(b"\x89PNG\r\n\x1a\n"):
        raise ValueError("not a PNG: %s" % path)
    pos, idat, width, height, bpp = 8, b"", 0, 0, 0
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
    if not width or not idat:
        raise ValueError("PNG without image data: %s" % path)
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
    """Share of changed pixels; writes a diff image when any changed. A page
    that is missing on one side (ref or new is None) counts as blank."""
    w1, h1, a = read_png(ref) if ref else (0, 0, [])
    w2, h2, b = read_png(new) if new else (0, 0, [])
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
        os.makedirs(os.path.dirname(os.path.abspath(diff_path)), exist_ok=True)
        write_png(diff_path, w * 3 + 8, h, rows)
    return share


def main(argv):
    if len(argv) != 4 or argv[0] != "diff":
        sys.stderr.write("usage: swiss_png.py diff <before.png|-> <after.png|-> <out.png>\n")
        return 2
    before, after = (None if p == "-" else p for p in argv[1:3])
    if before is None and after is None:
        sys.stderr.write("swiss_png.py: at least one page is needed\n")
        return 2
    share = compare(before, after, argv[3])
    print("%.2f" % (share * 100))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
