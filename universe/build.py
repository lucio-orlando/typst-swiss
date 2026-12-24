#!/usr/bin/env python3
"""Build the package for Typst Universe (typst/packages).

Writes <out>/packages/preview/swiss/<version>/ from the repo: the library
(lib.typ, src/), the CV as the starter template, a thumbnail of it, the
README in universe/README.md and the licences. The folder is what goes into
a pull request to typst/packages, and works as a package path for testing:

  python3 universe/build.py --out /tmp/universe
  typst init --package-path /tmp/universe/packages @preview/swiss:<version>

The version is the one in typst.toml.
"""

import argparse
import os
import re
import shutil
import subprocess
import sys

REPO = os.path.dirname(os.path.dirname(os.path.realpath(__file__)))
NAME = "swiss"
DESCRIPTION = "Swiss Style CVs, letters, reports and slides on one grid."
AUTHORS = ["Lucio Orlando <https://github.com/lucio-orlando>"]
REPOSITORY = "https://github.com/lucio-orlando/typst-swiss"
HOMEPAGE = "https://lucio-orlando.github.io/typst-swiss/"
CATEGORIES = ["cv", "report", "office"]
KEYWORDS = ["swiss style", "grid", "cv", "letter", "report", "thesis", "slides", "poster"]
BUNDLE_LIMIT = 15 * 1024 * 1024
THUMBNAIL_LIMIT = 3 * 1024 * 1024

MIT_0 = """MIT No Attribution

Copyright (c) 2026 Lucio Orlando

Permission is hereby granted, free of charge, to any person obtaining a copy of
this software and associated documentation files (the "Software"), to deal in
the Software without restriction, including without limitation the rights to
use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of
the Software, and to permit persons to whom the Software is furnished to do so.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS
FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR
COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER
IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
"""


def fail(msg):
    sys.exit("universe: " + msg)


def read(*parts):
    with open(os.path.join(REPO, *parts), encoding="utf-8") as f:
        return f.read()


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)


def manifest_value(key):
    m = re.search(r'^%s\s*=\s*"([^"]*)"' % key, read("typst.toml"), re.M)
    if not m:
        fail("typst.toml has no " + key)
    return m.group(1)


def toml_list(items):
    return "[" + ", ".join('"%s"' % i for i in items) + "]"


def preview_imports(text, version):
    # Every way the repo names the library becomes the Universe import.
    return re.sub(r'"@local/swiss:[0-9.]+"', '"@preview/%s:%s"' % (NAME, version), text)


def template(dest, version):
    """The CV, with the fictional example data, so the thumbnail and a new
    project show a filled-in page."""
    main = preview_imports(read("scaffolds", "cv", "main.typ"), version)
    old = ("  // Photo: set the path in data.yaml and enable this line. path(..) must be\n"
           "  // called in this file so the path resolves relative to it.\n"
           "  // photo: path(data.photo),\n")
    if old not in main:
        fail("scaffolds/cv/main.typ: the photo line changed, update universe/build.py")
    main = main.replace(old, (
        "  // The photo named in data.yaml. path(..) is called here so the path\n"
        "  // resolves relative to this file. Without a photo, delete the line.\n"
        "  photo: path(data.photo),\n"))
    main = main.replace("// swiss:cv — CV from data.yaml\n", "// CV from data.yaml: the content is there, the look here.\n")
    write(os.path.join(dest, "template", "main.typ"), main)
    shutil.copy(os.path.join(REPO, "examples", "cv", "data.yaml"), os.path.join(dest, "template", "data.yaml"))
    shutil.copy(os.path.join(REPO, "examples", "cv", "photo.svg"), os.path.join(dest, "template", "photo.svg"))


def readme(dest, version):
    text = read("universe", "README.md").replace("{{version}}", version)
    write(os.path.join(dest, "README.md"), text)
    # Pictures the README shows: shipped with the submission, left out of
    # the bundle a document downloads.
    images = re.findall(r"\]\((docs/[^)\s]+\.(?:png|jpg|svg))\)", text)
    for rel in images:
        os.makedirs(os.path.dirname(os.path.join(dest, rel)), exist_ok=True)
        shutil.copy(os.path.join(REPO, rel), os.path.join(dest, rel))
    return images


def manifest(dest, version, images):
    lines = [
        "[package]",
        'name = "%s"' % NAME,
        'version = "%s"' % version,
        'entrypoint = "lib.typ"',
        "authors = " + toml_list(AUTHORS),
        'license = "MIT AND MIT-0"',
        'description = "%s"' % DESCRIPTION,
        'repository = "%s"' % REPOSITORY,
        'homepage = "%s"' % HOMEPAGE,
        "keywords = " + toml_list(KEYWORDS),
        "categories = " + toml_list(CATEGORIES),
        'compiler = "%s"' % manifest_value("compiler"),
        "exclude = " + toml_list(sorted(set(os.path.dirname(i) + "/" for i in images))),
        "",
        "[template]",
        'path = "template"',
        'entrypoint = "main.typ"',
        'thumbnail = "thumbnail.png"',
        "",
        "# Private helpers are kebab-case after a leading underscore (_title-page),",
        "# the convention the package-check docs show for this override.",
        "[tool.package-check.lints]",
        '"src/kebab-case" = { allow.matches = ["_[a-z][a-z0-9]*(-[a-z0-9]+)*"] }',
        "",
    ]
    write(os.path.join(dest, "typst.toml"), "\n".join(lines))


def png_size(path):
    with open(path, "rb") as f:
        head = f.read(24)
    if head[:8] != b"\x89PNG\r\n\x1a\n":
        fail(path + " is not a PNG")
    return int.from_bytes(head[16:20], "big"), int.from_bytes(head[20:24], "big")


def thumbnail(out, dest, version):
    """Page 1 of the template, with the repo's Inter and nothing else."""
    png = os.path.join(dest, "thumbnail.png")
    cmd = ["typst", "compile", "--package-path", os.path.join(out, "packages"),
           "--font-path", os.path.join(REPO, "fonts"), "--ignore-system-fonts",
           "--root", dest, "-f", "png", "--pages", "1", "--ppi", "160",
           os.path.join(dest, "template", "main.typ"), png]
    try:
        r = subprocess.run(cmd, capture_output=True, text=True)
    except FileNotFoundError:
        fail("typst not found")
    if r.returncode != 0 or r.stderr.strip():
        fail("the template does not build cleanly:\n" + r.stderr)
    w, h = png_size(png)
    if max(w, h) < 1080:
        fail("thumbnail.png is %dx%d, its longer edge needs 1080 px" % (w, h))
    if os.path.getsize(png) > THUMBNAIL_LIMIT:
        fail("thumbnail.png is over 3 MiB")
    return w, h


def bundle_size(dest, excluded):
    """Bytes of the bundle: everything but the thumbnail, hidden folders and
    the excluded folders (the README images, which Universe leaves out)."""
    total = 0
    for root, dirs, files in os.walk(dest):
        rel = os.path.relpath(root, dest).replace(os.sep, "/")
        rel = "" if rel == "." else rel + "/"
        dirs[:] = [d for d in dirs if not d.startswith(".")
                   and not any((rel + d + "/").startswith(e) for e in excluded)]
        for f in files:
            if not (rel == "" and f == "thumbnail.png"):
                total += os.path.getsize(os.path.join(root, f))
    return total


def typst_only(folder, names):
    """copytree ignore: in src/ only .typ files go into the package (no PDFs
    of a template compiled in place, no notes, no editor backups)."""
    return [n for n in names if n.startswith(".") or n == "__pycache__"
            or (os.path.isfile(os.path.join(folder, n)) and not n.endswith(".typ"))]


def check(dest):
    """What reviewers look for that the build can see."""
    if not 40 <= len(DESCRIPTION) <= 60:
        fail("description should be 40-60 characters, it has %d" % len(DESCRIPTION))
    if re.search(r"\b(typst|template|package)\b", DESCRIPTION, re.I):
        fail("description should not say typst, template or package")
    for root, _, files in os.walk(dest):
        for f in files:
            p = os.path.join(root, f)
            if f.lower().endswith((".ttf", ".otf", ".woff", ".woff2")):
                fail("fonts may not be shipped: " + os.path.relpath(p, dest))
            if f.endswith((".typ", ".md", ".toml")):
                with open(p, encoding="utf-8") as fh:
                    if "@local/" in fh.read():
                        fail(os.path.relpath(p, dest) + " still imports @local")


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--out", required=True, help="folder for packages/preview/%s/<version>/" % NAME)
    args = ap.parse_args()
    out = os.path.abspath(args.out)
    version = manifest_value("version")
    dest = os.path.join(out, "packages", "preview", NAME, version)
    if os.path.realpath(dest).startswith(REPO + os.sep):
        fail("--out must be outside the repo")
    if os.path.exists(dest):
        shutil.rmtree(dest)
    os.makedirs(dest)

    write(os.path.join(dest, "lib.typ"), preview_imports(read("lib.typ"), version))
    shutil.copytree(os.path.join(REPO, "src"), os.path.join(dest, "src"), ignore=typst_only)
    shutil.copy(os.path.join(REPO, "LICENSE"), os.path.join(dest, "LICENSE"))
    write(os.path.join(dest, "LICENSE-MIT-0"), MIT_0)
    template(dest, version)
    images = readme(dest, version)
    manifest(dest, version, images)
    check(dest)
    w, h = thumbnail(out, dest, version)
    size = bundle_size(dest, [os.path.dirname(i) + "/" for i in images])
    if size > BUNDLE_LIMIT:
        fail("the bundle is %d bytes, over 15 MiB" % size)
    print("▪ %s" % dest)
    print("  @preview/%s:%s, bundle %d KiB, thumbnail %dx%d" % (NAME, version, size // 1024, w, h))


if __name__ == "__main__":
    main()
