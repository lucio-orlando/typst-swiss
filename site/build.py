#!/usr/bin/env python3
"""Build the typst-swiss documentation site.

Reads README.md, CHANGELOG.md and docs/**/*.md and writes a static site to
_site/, set in the same Swiss Style as the templates. No packages needed:
the Markdown converter below covers what the docs use (headings, paragraphs,
lists, tables, block quotes, fenced code, links and images).

    python3 site/build.py                  build into _site/
    python3 site/build.py --serve [port]   build, then serve on 127.0.0.1
    python3 site/build.py --out <dir>      build somewhere else
    python3 site/build.py --all            every release, with a version switch

With --all the newest release (the highest tag vX.Y.Z) is the start of the
site, every older release sits in a folder of its own (0.7.0/, ...), and
the working tree in dev/ while its docs differ from the newest release.
Each version is built from its own Markdown with this script, so all of
them have the same switch; a page the other version does not have links
to its start page.

Links between the Markdown files become links between the pages; links to
other files of the repo point to GitHub. Broken links and anchors stop the
build, so the site and the Markdown on GitHub stay in step.
"""

import argparse
import html
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(HERE)
GITHUB = "https://github.com/lucio-orlando/typst-swiss"
TEMPLATE_NAMES = {"swiss": "Free layout", "cv": "CV", "dossier": "Job application",
                  "report": "Report", "thesis": "Thesis", "letter": "Letter",
                  "summary": "Exam summary", "slides": "Slides", "poster": "Poster",
                  "onepager": "One-pager", "worksheet": "Worksheet",
                  "article": "Article", "minutes": "Minutes",
                  "invoice": "Invoice"}
NAV_ORDER = ["cv", "dossier", "letter", "invoice", "report", "thesis", "article", "summary", "slides",
             "poster", "onepager", "worksheet", "minutes", "swiss"]
# (group label, [(source, label in the navigation)]): grouped by what the
# reader wants to do, so a feature is found by its name in the navigation.
NAV = [
    ("Get started", [("README.md", "Overview"),
                     ("docs/features.md", "What it can do"),
                     ("docs/install.md", "Installation"),
                     ("docs/basics.md", "How a document works")]),
    ("Templates", [("docs/README.md", "Which one?")]
     + [("docs/templates/%s.md" % t, TEMPLATE_NAMES[t]) for t in NAV_ORDER]),
    ("Make it yours", [("docs/configure.md", "Change a setting"),
                       ("docs/header-footer.md", "Header and footer"),
                       ("docs/look.md", "Colour, type and spacing"),
                       ("docs/language.md", "Language and dates"),
                       ("docs/house-style.md", "House style")]),
    ("Guides and tools", [("docs/how-to.md", "How do I …?"),
                          ("docs/cli.md", "The swiss command"),
                          ("docs/building-blocks.md", "Building blocks")]),
    ("Help and background", [("docs/troubleshooting.md", "Troubleshooting"),
                             ("docs/design.md", "The design"),
                             ("CHANGELOG.md", "Changelog"),
                             ("docs/contributing.md", "Contributing")]),
]
# Shown in the empty search box: what people look for first.
SUGGEST = [("What it can do", "docs/features.md"),
           ("Change the accent colour", "docs/how-to.md#change-the-accent-colour"),
           ("Put a logo in the header", "docs/how-to.md#put-a-logo-in-the-header"),
           ("One look for all your documents", "docs/house-style.md"),
           ("Write in German, French or Italian", "docs/language.md"),
           ("Add my photo to the CV", "docs/how-to.md#add-my-photo"),
           ("Make an application for a company", "docs/how-to.md#make-an-application-for-a-company"),
           ("Make a PDF/A to hand in a thesis", "docs/how-to.md#make-a-pdfa-to-hand-in-a-thesis"),
           ("Glossary, index and parts in a thesis", "docs/how-to.md#reports-and-theses")]
# <!-- search: words --> under a heading: more words that find it.
KEYWORDS = re.compile(r"^<!--\s*search:\s*(.*?)\s*-->\s*$")
PAGES = [src for _, items in NAV for src, _ in items]
# Pages whose "On this page" lists every subsection: the question pages.
FULL_TOC = {"docs/how-to.md", "docs/troubleshooting.md"}
IMAGE = re.compile(r"\.(png|jpe?g|svg|gif|webp)$", re.I)


def out_path(src):
    """docs/cli.md -> docs/cli.html, README.md -> index.html"""
    d, f = os.path.split(src)
    name = "index.html" if f == "README.md" else f[:-3] + ".html"
    return os.path.join(d, name) if d else name


def rel(target, page_out):
    r = os.path.relpath(target, os.path.dirname(page_out) or ".")
    return r.replace(os.sep, "/")


def slug(text):
    """GitHub's heading anchors: markup and punctuation out, spaces to hyphens."""
    t = re.sub(r"!?\[([^\]]*)\]\([^)]*\)", r"\1", text)
    # emphasis markers (_word_, *word*) are markup, not part of the anchor
    t = re.sub(r"(?<![\w])[_*]+(?=\S)|(?<=\S)[_*]+(?![\w])", "", t)
    t = re.sub(r"[^\w\- ]", "", t.strip().lower())
    return t.replace(" ", "-")


def plain(markdown_text):
    """Heading text without markup, for titles and the search index."""
    t = re.sub(r"!?\[([^\]]*)\]\([^)]*\)", r"\1", markdown_text)
    return re.sub(r"[`*]", "", t).replace("\\", "").strip()


# ---- Blocks ------------------------------------------------------------------

LIST = re.compile(r"^( *)([-+*]|\d+\.) +")
FENCE = re.compile(r"^```(\w*)\s*$")


def indent_of(line):
    return len(line) - len(line.lstrip(" "))


def starts_block(line):
    return bool(FENCE.match(line) or re.match(r"^#{1,6} ", line) or line.startswith(">")
                or line.startswith("|") or re.match(r"^-{3,}\s*$", line) or LIST.match(line))


def parse(lines):
    """Markdown lines -> a list of blocks (tuples)."""
    blocks, i, n = [], 0, len(lines)
    while i < n:
        line = lines[i]
        if not line.strip():
            i += 1
            continue
        m = FENCE.match(line)
        if m:
            j = i + 1
            while j < n and lines[j].strip() != "```":
                j += 1
            if j >= n:
                raise ValueError("``` fence never closed: " + line.strip())
            blocks.append(("code", m.group(1), "\n".join(lines[i + 1:j])))
            i = j + 1
            continue
        m = re.match(r"^(#{1,6}) +(.*?)\s*$", line)
        if m:
            blocks.append(("h", len(m.group(1)), m.group(2)))
            i += 1
            continue
        if re.match(r"^-{3,}\s*$", line):
            blocks.append(("hr",))
            i += 1
            continue
        if line.startswith("|") and i + 1 < n and re.match(r"^\|? *:?-{3,}", lines[i + 1]):
            j = i + 2
            while j < n and lines[j].startswith("|"):
                j += 1
            blocks.append(("table", [split_row(l) for l in [lines[i]] + lines[i + 2:j]]))
            i = j
            continue
        if line.startswith(">"):
            j = i
            while j < n and lines[j].startswith(">"):
                j += 1
            inner = [re.sub(r"^> ?", "", l) for l in lines[i:j]]
            blocks.append(("quote", parse(inner)))
            i = j
            continue
        if LIST.match(line):
            block, i = parse_list(lines, i)
            blocks.append(block)
            continue
        j = i + 1
        while j < n and lines[j].strip() and not starts_block(lines[j]):
            j += 1
        blocks.append(("p", " ".join(l.strip() for l in lines[i:j])))
        i = j
    return blocks


def parse_list(lines, i):
    n = len(lines)
    first = LIST.match(lines[i])
    indent, ordered = len(first.group(1)), first.group(2).endswith(".")
    items, loose = [], False
    while i < n:
        m = LIST.match(lines[i])
        if not (m and len(m.group(1)) == indent and m.group(2).endswith(".") == ordered):
            break
        width = len(m.group(0))
        item = [lines[i][width:]]
        i += 1
        while i < n:
            line = lines[i]
            if not line.strip():
                j = i
                while j < n and not lines[j].strip():
                    j += 1
                if j < n and indent_of(lines[j]) >= width:
                    item.extend([""] * (j - i))
                    loose = True
                    i = j
                    continue
                break
            if indent_of(line) >= width:
                item.append(line[width:])
            elif indent_of(line) > indent and not LIST.match(line):
                item.append(line.strip())
            elif not starts_block(line):
                item.append(line.strip())   # lazy continuation of the paragraph
            else:
                break
            i += 1
        items.append(parse(item))
        # A blank line between items makes the list loose.
        if i < n and not lines[i].strip():
            j = i
            while j < n and not lines[j].strip():
                j += 1
            m2 = LIST.match(lines[j]) if j < n else None
            if m2 and len(m2.group(1)) == indent and m2.group(2).endswith(".") == ordered:
                loose = True
                i = j
    return ("list", ordered, items, loose), i


def split_row(line):
    s = line.strip().replace("\\|", "\x01")
    if s.startswith("|"):
        s = s[1:]
    if s.endswith("|"):
        s = s[:-1]
    return [c.strip().replace("\x01", "|") for c in s.split("|")]


# ---- Inline ----------------------------------------------------------------

def inline(s, link):
    """Inline Markdown -> HTML. link(href, is_image) resolves targets."""
    keep = []

    def hold(h):
        keep.append(h)
        return "\x00%d\x00" % (len(keep) - 1)

    s = re.sub(r"(`+)(.+?)\1", lambda m: hold("<code>%s</code>" % html.escape(m.group(2).strip(" ") if m.group(1) != "`" else m.group(2))), s)
    s = re.sub(r"\\([!-/:-@\[-`{-~])", lambda m: hold(html.escape(m.group(1))), s)
    s = html.escape(s, quote=False)
    s = re.sub(r"!\[([^\]]*)\]\(([^)\s]+)\)",
               lambda m: hold('<img src="%s" alt="%s" loading="lazy">' % (link(m.group(2), True), m.group(1).replace('"', "&quot;"))), s)
    s = re.sub(r"\[([^\]]+)\]\(([^)\s]+)\)",
               lambda m: hold('<a href="%s">' % link(m.group(2), False)) + m.group(1) + hold("</a>"), s)
    s = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", s)
    s = re.sub(r"(?<![\w*])\*(?=\S)(.+?)(?<=\S)\*(?![\w*])", r"<em>\1</em>", s)
    s = re.sub(r"(?<![\w_])_(?=\S)(.+?)(?<=\S)_(?![\w_])", r"<em>\1</em>", s)
    while "\x00" in s:
        s = re.sub(r"\x00(\d+)\x00", lambda m: keep[int(m.group(1))], s)
    return s


# ---- Code ------------------------------------------------------------------

def comment_at(line, lang):
    """Where a comment starts in a line of code, or -1 (outside strings)."""
    quote = None
    for k, ch in enumerate(line):
        if quote:
            if ch == "\\":
                continue
            if ch == quote:
                quote = None
            continue
        if ch in "\"'" and (lang != "typst" or ch == '"'):
            quote = ch
        elif lang == "typst" and line.startswith("//", k) and (k == 0 or line[k - 1] != ":"):
            return k
        elif lang in ("sh", "yaml", "toml") and ch == "#" and (k == 0 or line[k - 1] in " \t"):
            return k
    return -1


def code_block(lang, code):
    rows = []
    for line in code.split("\n"):
        k = comment_at(line, lang) if lang in ("typst", "sh", "yaml", "toml") else -1
        if k < 0:
            rows.append(html.escape(line))
        else:
            rows.append(html.escape(line[:k]) + '<span class="c">%s</span>' % html.escape(line[k:]))
    label = {"sh": "Terminal", "typst": "Typst", "yaml": "YAML", "toml": "TOML"}.get(lang, "")
    head = '<figcaption>%s</figcaption>' % label if label else ""
    return ('<figure class="code">%s<pre><code>%s</code></pre>'
            '<button type="button" class="copy">Copy</button></figure>' % (head, "\n".join(rows)))


# ---- Rendering ----------------------------------------------------------------

class Page:
    def __init__(self, src, label, group):
        self.src, self.label, self.group = src, label, group
        self.out = out_path(src)
        self.ids = {}
        self.links = []      # (href as written, resolved page out, anchor)
        self.sections = []   # (heading, id, text) for the search index
        self.settings = []   # (name, id, text): rows of the settings tables
        self.toc = []        # (id, title html) of the sections
        self.keywords = {}   # section id -> extra search words
        self.title = label

    def anchor_id(self, text):
        base = slug(text)
        k = self.ids.get(base, 0)
        self.ids[base] = k + 1
        return base if k == 0 else "%s-%d" % (base, k)


class Site:
    """One version of the site. src: the folder with its Markdown (the repo,
    or a release unpacked from git); ref: the branch or tag that links to
    other files of the repo point to; strict: stop on a missing anchor or
    suggestion (the working tree), else leave it out (a release, which
    was checked when it was made); versions: the version switch, a list of
    dicts (label, dir, pages, note), and here: the label of this one."""

    def __init__(self, out, src=REPO, ref="main", strict=True, versions=None, here=None):
        self.out, self.src, self.ref, self.strict = out, src, ref, strict
        self.versions, self.here = versions or [], here
        self.assets = set()
        self.pages = {}
        for group, items in NAV:
            for page_src, label in items:
                if os.path.exists(os.path.join(src, page_src)):
                    self.pages[page_src] = Page(page_src, label, group)
        self.order = [p for p in PAGES if p in self.pages]

    def link(self, page, href, image):
        href = href.replace('"', "&quot;")  # the text is escaped already, but not quotes
        scheme = re.match(r"^([a-z][a-z0-9+.-]*):", href, re.I)
        if scheme:
            if scheme.group(1).lower() not in ("http", "https", "mailto"):
                raise SystemExit("%s: links may be http, https or mailto: %s" % (page.src, href))
            return href
        path, _, frag = href.partition("#")
        if not path:
            page.links.append((href, page.out, frag))
            return "#" + frag
        target = os.path.normpath(os.path.join(os.path.dirname(page.src), path)).replace(os.sep, "/")
        if os.path.isabs(path) or target == ".." or target.startswith("../"):
            raise SystemExit("%s: link outside the repo: %s" % (page.src, href))
        if target in self.pages:
            out = self.pages[target].out
            page.links.append((href, out, frag))
            return rel(out, page.out) + ("#" + frag if frag else "")
        full = os.path.join(self.src, target)
        if not os.path.exists(full):
            raise SystemExit("%s: link to a missing file: %s" % (page.src, href))
        if image or IMAGE.search(target):
            self.assets.add(target)
            return rel(target, page.out)
        kind = "tree" if os.path.isdir(full) else "blob"
        return "%s/%s/%s/%s%s" % (GITHUB, kind, self.ref, target, "#" + frag if frag else "")

    def blocks_html(self, page, blocks):
        out = []
        for b in blocks:
            out.append(self.block_html(page, b))
        return "\n".join(x for x in out if x)

    def block_html(self, page, b):
        link = lambda h, img: self.link(page, h, img)
        kind = b[0]
        if kind == "p":
            text = b[1]
            if re.fullmatch(r"!\[[^\]]*\]\([^)\s]+\)", text):
                return '<figure class="shot">%s</figure>' % inline(text, link)
            return "<p>%s</p>" % inline(text, link)
        if kind == "h":
            level, text = b[1], b[2]
            hid = page.anchor_id(plain(text))
            return '<h%d id="%s">%s</h%d>' % (level, hid, inline(text, link), level)
        if kind == "code":
            return code_block(b[1], b[2])
        if kind == "hr":
            return ""
        if kind == "quote":
            return '<blockquote>%s</blockquote>' % self.blocks_html(page, b[1])
        if kind == "list":
            _, ordered, items, loose = b
            lis = []
            for item in items:
                if not loose and len(item) >= 1 and item[0][0] == "p":
                    body = inline(item[0][1], link) + self.blocks_html(page, item[1:])
                else:
                    body = self.blocks_html(page, item)
                lis.append("<li>%s</li>" % body)
            tag = "ol" if ordered else "ul"
            return "<%s>%s</%s>" % (tag, "".join(lis), tag)
        if kind == "table":
            rows = b[1]
            head, body = rows[0], rows[1:]
            pic = r"(\[!\[[^\]]*\]\([^)\s]+\)\]\([^)\s]+\)|!\[[^\]]*\]\([^)\s]+\))"
            only_images = all(re.fullmatch(r"(%s\s*)*" % pic, c) for r in body for c in r)
            if only_images:
                figs = []
                caption = ""
                for k, cell in enumerate(body[0] if body else []):
                    if head[k].strip():
                        caption = head[k]
                    if cell.strip():
                        cap = "<figcaption>%s</figcaption>" % inline(head[k], link) if head[k].strip() else ""
                        figs.append("<figure>%s%s</figure>" % (inline(cell, link), cap))
                return '<div class="gallery">%s</div>' % "".join(figs)
            th = "".join("<th>%s</th>" % inline(c, link) for c in head)
            settings = head[0].strip() in ("Setting", "Parameter")
            trs = []
            for r in body:
                cells = "".join("<td>%s</td>" % inline(c, link) for c in r)
                if settings and r and r[0].strip():
                    # Every setting can be linked to and found.
                    name = plain(r[0])
                    rid = page.anchor_id("setting " + name)
                    page.settings.append((name, rid, " ".join(plain(c) for c in r[1:])))
                    trs.append('<tr id="%s">%s</tr>' % (rid, cells))
                else:
                    trs.append("<tr>%s</tr>" % cells)
            trs = "".join(trs)
            cls = "table settings" if settings else "table"
            return '<div class="%s"><table><thead><tr>%s</tr></thead><tbody>%s</tbody></table></div>' % (cls, th, trs)
        raise ValueError(kind)

    # A page: title, an introduction, then one section per second-level
    # heading, its label hanging in the left columns.
    def render(self, page):
        with open(os.path.join(self.src, page.src), encoding="utf-8") as f:
            lines = f.read().split("\n")
        # Search words for the section they stand in ("" before the first ##).
        kept, under, fenced = [], "", False
        for line in lines:
            if FENCE.match(line) or (fenced and line.strip() == "```"):
                fenced = not fenced  # inside a code block a line is only text
            m = None if fenced else KEYWORDS.match(line)
            if m:
                page.keywords[under] = (page.keywords.get(under, "") + " " + m.group(1)).strip()
                continue
            h = None if fenced else re.match(r"^(#{2,3}) +(.*?)\s*$", line)
            if h:
                under = slug(h.group(2))
            kept.append(line)
        try:
            blocks = parse(kept)
        except ValueError as e:
            raise SystemExit("%s: %s" % (page.src, e))
        # The way back on top of the reference pages: the navigation does that.
        if blocks and blocks[0][0] == "p" and " › " in blocks[0][1]:
            blocks = blocks[1:]
        if page.src == "README.md":
            return self.render_home(page, blocks)
        title = ""
        if blocks and blocks[0][0] == "h" and blocks[0][1] == 1:
            title = blocks[0][2]
            blocks = blocks[1:]
        page.title = plain(title) or page.label
        parts = ['<p class="eyebrow">%s</p>' % html.escape(page.group),
                 '<h1 class="title" id="top">%s</h1>' % inline(title, lambda h, i: self.link(page, h, i))]
        parts += self.sectioned(page, blocks)
        out = "\n".join(parts)
        if page.src == "docs/features.md":
            # "**Name**: what it does" -> name over the text, in the grid
            out = re.sub(r"<li><strong>(.*?)</strong>:\s*(\w)",
                         lambda m: "<li><strong>%s</strong> %s" % (m.group(1), m.group(2).upper()), out)
        return out

    def sectioned(self, page, blocks):
        parts, intro, k = [], [], 0
        while k < len(blocks) and not (blocks[k][0] == "h" and blocks[k][1] == 2):
            intro.append(blocks[k])
            k += 1
        if intro:
            parts.append('<div class="intro">%s</div>' % self.blocks_html(page, intro))
            page.sections.append((page.title, "", strip_tags(parts[-1])))
        while k < len(blocks):
            head = blocks[k]
            k += 1
            body = []
            while k < len(blocks) and not (blocks[k][0] == "h" and blocks[k][1] == 2):
                body.append(blocks[k])
                k += 1
            hid = page.anchor_id(plain(head[2]))
            link = lambda h, i: self.link(page, h, i)
            body_html = self.blocks_html(page, body)
            # The anchor is the section, not its heading: the heading sticks
            # (it travels down beside the text), so a jump to it from further
            # down would end at the bottom of the section.
            parts.append('<section id="%s" aria-labelledby="%s-title"><h2 id="%s-title">%s</h2><div class="body">%s</div></section>'
                         % (hid, hid, hid, inline(head[2], link), body_html))
            # Each subsection is found on its own (the questions of the how-to).
            pieces = re.split(r'<h3 id="([^"]+)">(.*?)</h3>', body_html)
            page.sections.append((plain(head[2]), hid, strip_tags(pieces[0]) if len(pieces) > 1 else strip_tags(body_html)))
            subs = []
            for j in range(1, len(pieces), 3):
                page.sections.append((strip_tags(pieces[j + 1]).strip(), pieces[j], strip_tags(pieces[j + 2])))
                subs.append((pieces[j], pieces[j + 1]))
            page.toc.append((hid, inline(head[2], link), subs))
        full = page.src in FULL_TOC
        if len(page.toc) >= 4 or (full and page.toc):
            if full:
                items = "".join('<li><a class="group" href="#%s">%s</a><ul>%s</ul></li>' % (
                    i, t, "".join('<li><a href="#%s">%s</a></li>' % s for s in subs)) for i, t, subs in page.toc)
                cls = "toc full"
            else:
                items = "".join('<li><a href="#%s">%s</a></li>' % (i, t) for i, t, _ in page.toc)
                cls = "toc"
            nav = '<nav class="%s" aria-label="On this page"><p>On this page</p><ul>%s</ul></nav>' % (cls, items)
            k = 1 if parts and parts[0].startswith('<div class="intro') else 0
            parts.insert(k, nav)
        return parts

    def render_home(self, page, blocks):
        """The README as the start page: its first bold sentence as the title,
        the text around it as the lead, then the pictures."""
        k = 0
        intro = []
        while k < len(blocks) and not (blocks[k][0] == "h" and blocks[k][1] == 2):
            intro.append(blocks[k])
            k += 1
        link = lambda h, i: self.link(page, h, i)
        title, lead, figures = "", [], []
        skip_list = False
        for b in intro:
            if b[0] == "h" or b[0] == "hr":
                continue
            if b[0] == "p" and b[1].startswith("**[Documentation]("):
                continue  # the links to this site, for readers on GitHub
            if b[0] == "p" and b[1] == "**Contents**":
                skip_list = True
                continue
            if b[0] == "list" and skip_list:
                skip_list = False
                continue
            if b[0] == "p" and re.fullmatch(r"!\[[^\]]*\]\([^)\s]+\)", b[1]):
                figures.append([b[1], ""])
            elif b[0] == "p" and not title and b[1].startswith("**"):
                m = re.match(r"\*\*(.+?)\*\*\s*(.*)", b[1])
                title, rest = m.group(1), m.group(2)
                if rest:
                    lead.append(rest)
            elif b[0] == "p" and len(figures) >= 2:
                figures[-1][1] = b[1]
            elif b[0] == "p":
                lead.append(b[1])
        page.title = "typst-swiss"
        parts = ['<h1 class="title display" id="top">%s</h1>' % inline(title, link)]
        parts.append('<div class="intro lead">%s</div>' % "".join("<p>%s</p>" % inline(p, link) for p in lead))
        for img, caption in figures:
            cap = "<figcaption>%s</figcaption>" % inline(caption, link) if caption else ""
            # the first picture is what the page opens with: load it at once
            pic = inline(img, link)
            if not any(p.startswith('<figure class="hero">') for p in parts):
                pic = pic.replace(' loading="lazy"', ' loading="eager" fetchpriority="high"')
            parts.append('<figure class="hero">%s%s</figure>' % (pic, cap))
        page.sections.append((page.title, "", plain(title) + " " + " ".join(lead)))
        parts += self.sectioned(page, blocks[k:])
        return "\n".join(parts)

    def nav_html(self, page):
        out = []
        for group, items in NAV:
            lis = []
            for src, label in items:
                if src not in self.pages:
                    continue
                p = self.pages[src]
                cur = ' aria-current="page"' if p is page else ""
                # The page you are on unfolds its sections; site.js marks the
                # one you are reading.
                sub = ""
                if p is page and len(page.toc) >= 2:
                    sub = '<ul class="sub">%s</ul>' % "".join(
                        '<li><a href="#%s">%s</a></li>' % (i, html.escape(strip_tags(t).strip(), quote=False))
                        for i, t, _ in page.toc)
                lis.append('<li><a href="%s"%s>%s</a>%s</li>' % (rel(p.out, page.out), cur, html.escape(label), sub))
            head = '<p class="group">%s</p>' % group if group else ""
            out.append('<div>%s<ul>%s</ul></div>' % (head, "".join(lis)))
        return "\n".join(out)

    def footer_html(self, page):
        order = self.order
        i = order.index(page.src)
        cells = []
        if i > 0:
            p = self.pages[order[i - 1]]
            cells.append('<a class="prev" href="%s"><span>Previous</span>%s</a>' % (rel(p.out, page.out), html.escape(p.title)))
        else:
            cells.append("<span></span>")
        if i + 1 < len(order):
            p = self.pages[order[i + 1]]
            cells.append('<a class="next" href="%s"><span>Next</span>%s</a>' % (rel(p.out, page.out), html.escape(p.title)))
        edit = '%s/blob/%s/%s' % (GITHUB, self.ref, page.src)
        what = "Edit this page on GitHub" if self.ref == "main" else "This page on GitHub"
        return ('<footer class="pager">%s</footer><p class="edit"><a href="%s">%s</a>'
                ' · typst-swiss, MIT licence</p>' % ("".join(cells), edit, what))

    def version_href(self, page, version):
        """The same page in another version, else that version's start."""
        mine = next(v for v in self.versions if v["label"] == self.here)
        up = "../" * page.out.count("/") + ("../" if mine["dir"] else "")
        target = page.out if page.out in version["pages"] else "index.html"
        return up + version["dir"] + target

    def versions_html(self, page):
        """The version switch beside the name, and its note above the page."""
        if not self.versions:
            return "", ""
        items = []
        for v in self.versions:
            cur = ' aria-current="true"' if v["label"] == self.here else ""
            hint = '<small>%s</small>' % html.escape(v["hint"]) if v.get("hint") else ""
            items.append('<li><a href="%s"%s>%s%s</a></li>' % (
                self.version_href(page, v), cur, html.escape(v["label"]), hint))
        switch = ('<details class="versions"><summary aria-label="Version %s, choose another"'
                  ' title="Documentation of another version">%s</summary>'
                  '<ul>%s</ul></details>' % (html.escape(self.here), html.escape(self.here), "".join(items)))
        mine = next(v for v in self.versions if v["label"] == self.here)
        note = ""
        if mine.get("note"):
            newest = self.versions[0]
            note = '<p class="version-note">%s <a href="%s">The newest release is %s.</a></p>' % (
                html.escape(mine["note"]), self.version_href(page, newest), html.escape(newest["label"]))
        return switch, note

    def build(self):
        clear_out(self.out)
        os.makedirs(os.path.join(self.out, "assets"))
        with open(os.path.join(self.out, MARK), "w") as f:
            f.write("built by site/build.py; the next build deletes this folder\n")
        bodies = {}
        for src in self.order:
            bodies[src] = self.render(self.pages[src])
        self.check_links()
        with open(os.path.join(HERE, "page.html"), encoding="utf-8") as f:
            shell = f.read()
        grid = "".join("<div></div>" for _ in range(12))
        for src in self.order:
            page = self.pages[src]
            root = "../" * page.out.count("/")
            title = page.title if src == "README.md" else "%s · typst-swiss" % page.title
            desc = page.sections[0][2][:160] if page.sections else ""
            body_class = "home" if src == "README.md" else ("template" if src.startswith("docs/templates/") else "doc")
            if src == "docs/features.md":
                body_class += " features"
            switch, note = self.versions_html(page)
            # Only the newest release is for search engines.
            head = '<meta name="robots" content="noindex">' if note else ""
            values = {
                "head": head, "versions": switch,
                "title": html.escape(title),
                "description": html.escape(desc.strip(), quote=True),
                "root": root, "class": body_class, "github": GITHUB,
                "nav": self.nav_html(page), "grid": grid,
                "content": note + bodies[src] + "\n" + self.footer_html(page),
            }
            # one pass: a {{word}} in the page text is never filled in again
            doc = re.sub(r"\{\{(\w+)\}\}", lambda m: values[m.group(1)], shell)
            dest = os.path.join(self.out, page.out)
            os.makedirs(os.path.dirname(dest), exist_ok=True)
            with open(dest, "w", encoding="utf-8") as f:
                f.write(doc)
        for a in sorted(self.assets):
            dest = os.path.join(self.out, a)
            os.makedirs(os.path.dirname(dest), exist_ok=True)
            shutil.copyfile(os.path.join(self.src, a), dest)
        for f in ("style.css", "site.js"):
            shutil.copyfile(os.path.join(HERE, f), os.path.join(self.out, "assets", f))
        for f in ("Inter-Regular.ttf", "Inter-Bold.ttf"):
            shutil.copyfile(os.path.join(REPO, "fonts", f), os.path.join(self.out, "assets", f))
        index = []
        for src in self.order:
            page = self.pages[src]
            for heading, hid, text in page.sections:
                entry = {"p": page.title, "h": heading, "u": page.out + ("#" + hid if hid else ""),
                         "x": re.sub(r"\s+", " ", text).strip()[:400]}
                if page.keywords.get(hid):
                    entry["k"] = page.keywords[hid]
                index.append(entry)
            for name, rid, text in page.settings:
                index.append({"p": page.title, "h": name, "u": page.out + "#" + rid,
                              "x": re.sub(r"\s+", " ", text).strip()[:400], "s": 1})
        with open(os.path.join(self.out, "assets", "search-index.js"), "w", encoding="utf-8") as f:
            f.write("window.SEARCH_INDEX = %s;\n" % json.dumps(index, ensure_ascii=False))
            f.write("window.SEARCH_SUGGEST = %s;\n" % json.dumps(self.suggestions(), ensure_ascii=False))
        # GitHub Pages: serve the files as they are.
        open(os.path.join(self.out, ".nojekyll"), "w").close()
        return len(self.order), len(self.assets)

    def suggestions(self):
        out = []
        for label, target in SUGGEST:
            src, _, anchor = target.partition("#")
            p = self.pages.get(src)
            if p is None or (anchor and anchor not in p.ids):
                if not self.strict:
                    continue  # a release that did not have it yet
                raise SystemExit("site/build.py: SUGGEST links to a missing section: " + target)
            out.append({"h": label, "u": p.out + ("#" + anchor if anchor else "")})
        return out

    def check_links(self):
        ids = {p.out: set(p.ids) | {"top", ""} for p in self.pages.values()}
        for p in self.pages.values():
            ids[p.out] |= {("%s-%d" % (k, n)) for k, c in p.ids.items() for n in range(1, c)}
        bad = []
        for p in self.pages.values():
            for href, out, frag in p.links:
                if frag and frag not in ids[out]:
                    bad.append("%s: no anchor for %s" % (p.src, href))
        if bad and self.strict:
            raise SystemExit("\n".join(bad))
        for b in bad:
            print("warning: %s" % b, file=sys.stderr)


MARK = ".swiss-site"


def clear_out(out):
    """Delete an earlier build, and nothing else: only a folder this script
    made (its mark, or an older build's index.html and assets/site.js) or an
    empty one, never the repo, the home folder or a folder above them."""
    if not os.path.exists(out):
        return
    real = os.path.realpath(out)
    guarded = [os.path.realpath(p) for p in (REPO, os.path.expanduser("~"), "/")]
    if any(real == g or g.startswith(real.rstrip(os.sep) + os.sep) for g in guarded):
        raise SystemExit("--out: %s holds the repo or your home folder; choose a new folder" % out)
    if not os.path.isdir(real):
        raise SystemExit("--out: %s is a file; choose a folder" % out)
    # an earlier build: its mark file, or (from before the mark) the repo's own _site
    ours = os.path.exists(os.path.join(real, MARK)) or (
        real == os.path.realpath(os.path.join(REPO, "_site"))
        and os.path.isfile(os.path.join(real, "assets", "site.js")))
    if os.listdir(real) and not ours:
        raise SystemExit("--out: %s is not empty and not an earlier build; choose a new folder" % out)
    shutil.rmtree(real)


def strip_tags(h):
    h = re.sub(r'<button[^>]*>.*?</button>|<figcaption>.*?</figcaption>', " ", h, flags=re.S)
    return html.unescape(re.sub(r"<[^>]+>", " ", h))


# ---- Every release -----------------------------------------------------------

DOC_PATHS = ["README.md", "CHANGELOG.md", "docs"]


def git(*args, **kw):
    return subprocess.run(["git", "-C", REPO] + list(args), capture_output=True, text=True, **kw)


def releases():
    """The release tags, newest first: (tag, version)."""
    out = git("tag", "--list", "v*", "--sort=-v:refname").stdout.split()
    return [(t, t[1:]) for t in out if re.fullmatch(r"v\d+\.\d+\.\d+", t)]


def unpack(tag, dest):
    """The files of a release, as they were tagged (git archive | tar)."""
    os.makedirs(dest)
    archive = subprocess.Popen(["git", "-C", REPO, "archive", "--format=tar", tag], stdout=subprocess.PIPE)
    subprocess.run(["tar", "-x", "-C", dest], stdin=archive.stdout, check=True)
    archive.stdout.close()
    if archive.wait() != 0:
        raise SystemExit("git archive %s failed" % tag)


def page_outs(src):
    """The pages a version has: what the version switch can link to."""
    return {out_path(p) for p in PAGES if os.path.exists(os.path.join(src, p))}


def build_all(out):
    """The newest release at the start of the site, every older one in its
    own folder, the working tree in dev/ while its docs differ."""
    tags = releases()
    if not tags:
        # No tags (a shallow clone): the working tree alone, without a switch.
        return [("working tree", out) + Site(out).build()]
    newest_tag, newest = tags[0]
    changed = git("diff", "--quiet", newest_tag, "--", *DOC_PATHS).returncode != 0
    with tempfile.TemporaryDirectory() as tmp:
        builds = [(newest, "", newest_tag, os.path.join(tmp, newest_tag), "newest", None)]
        if changed:
            builds.append(("dev", "dev/", "main", REPO, "not released yet",
                           "This is the development version: some of it is not released yet."))
        for tag, version in tags[1:]:
            builds.append((version, version + "/", tag, os.path.join(tmp, tag), None,
                           "This is the documentation of %s, an older release." % version))
        for label, _, tag, src, _, _ in builds:
            if src != REPO:
                unpack(tag, src)
        versions = [{"label": label, "dir": d, "pages": page_outs(src), "hint": hint, "note": note}
                    for label, d, _, src, hint, note in builds]
        done = []
        # The start first: building it clears the folder the others go into.
        for label, d, tag, src, _, _ in builds:
            dest = os.path.join(out, d) if d else out
            site = Site(dest, src=src, ref=tag, strict=src == REPO, versions=versions, here=label)
            done.append((label, dest) + site.build())
        return done


def main(argv):
    ap = argparse.ArgumentParser(prog="python3 site/build.py",
                                 description="Build the documentation site from the Markdown files.")
    ap.add_argument("--out", default=os.path.join(REPO, "_site"), help="folder to build into (default: _site)")
    ap.add_argument("--all", action="store_true",
                    help="every release, the newest at the start, with a version switch")
    ap.add_argument("--serve", nargs="?", const=8000, type=int, metavar="PORT",
                    help="then serve it on 127.0.0.1 (default port 8000)")
    args = ap.parse_args(argv)
    if args.serve is not None and not 0 < args.serve < 65536:
        ap.error("--serve: the port is a number from 1 to 65535")
    out = os.path.abspath(args.out)
    if args.all:
        for label, dest, pages, assets in build_all(out):
            print("%s: %d pages and %d images in %s" % (label, pages, assets, os.path.relpath(dest)))
    else:
        pages, assets = Site(out).build()
        print("built %d pages and %d images into %s" % (pages, assets, os.path.relpath(out)))
    if args.serve is not None:
        import functools
        import http.server
        port = args.serve
        handler = functools.partial(http.server.SimpleHTTPRequestHandler, directory=out)
        server = http.server.ThreadingHTTPServer(("127.0.0.1", port), handler)
        print("serving on http://127.0.0.1:%d/  (Ctrl-C to stop)" % port)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass


if __name__ == "__main__":
    main(sys.argv[1:])
