// swiss ui — browser side. Plain JavaScript, no dependencies.
//
// The server owns the files: this page sends changed settings (as Typst
// expressions), the text after the #show line, or the CV data, and gets
// back the build result. Pages are SVGs rendered by Typst.
"use strict";

const TOKEN = document.querySelector('meta[name="swiss-token"]').content;
const $ = (sel) => document.querySelector(sel);
const store = {
  get(k, d) { try { const v = localStorage.getItem("swiss-ui:" + k); return v === null ? d : JSON.parse(v); } catch (e) { return d; } },
  set(k, v) { try { localStorage.setItem("swiss-ui:" + k, JSON.stringify(v)); } catch (e) { /* private mode */ } },
};

const S = {
  lib: null, state: null, doc: null,
  args: {}, dirtyArgs: new Set(), bodyDirty: false, dataDirty: false,
  saving: false, again: false, conflict: false, saveTimer: null,
  shownVersion: -1, pagesVersion: -1, pageUrls: [], pageHashes: [], build: null, currentPage: 0,
  zoom: store.get("zoom", "fit"), grid: store.get("grid", false),
  openEntries: new WeakSet(), closedSections: new WeakSet(),
};

// ============================================================================
// Helpers
// ============================================================================

async function api(path, opts = {}) {
  const init = { method: "GET", headers: { "X-Swiss-Token": TOKEN } };
  if (opts.json !== undefined) {
    init.method = "POST";
    init.headers["Content-Type"] = "application/json";
    init.body = JSON.stringify(opts.json);
  } else if (opts.body !== undefined) {
    init.method = "POST";
    init.body = opts.body;
  }
  const r = await fetch(path, init);
  if (opts.raw) return r;
  const data = await r.json().catch(() => ({}));
  if (!r.ok) {
    const e = new Error(data.error || r.statusText);
    e.status = r.status;
    throw e;
  }
  return data;
}

function el(tag, attrs = {}, ...children) {
  const [name, ...classes] = tag.split(".");
  const e = document.createElement(name);
  if (classes.length) e.className = classes.join(" ");
  for (const [k, v] of Object.entries(attrs)) {
    if (v === undefined || v === null || v === false) continue;
    if (k.startsWith("on")) e.addEventListener(k.slice(2), v);
    else if (k === "text") e.textContent = v;
    else if (["value", "checked", "disabled", "hidden", "rows", "placeholder", "spellcheck", "title", "type"].includes(k)) e[k] = v;
    else e.setAttribute(k, v === true ? "" : v);
  }
  for (const c of children.flat()) {
    if (c === null || c === undefined || c === false) continue;
    e.append(c instanceof Node ? c : document.createTextNode(String(c)));
  }
  return e;
}

const escHtml = (s) => s.replace(/[&<>]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;" }[c]));

// Typst string literal <-> plain text
function isStringLit(expr) {
  return typeof expr === "string" && /^"(?:[^"\\]|\\.)*"$/s.test(expr.trim());
}
function fromStringLit(expr) {
  return expr.trim().slice(1, -1).replace(/\\(u\{[0-9a-fA-F]+\}|.)/gs, (_, c) => {
    if (c === "n") return "\n";
    if (c === "t") return "\t";
    if (c === "r") return "";
    if (c[0] === "u" && c[1] === "{") return String.fromCodePoint(parseInt(c.slice(2, -1), 16));
    return c;
  });
}
function toStringLit(text) {
  return '"' + text.replace(/\\/g, "\\\\").replace(/"/g, '\\"').replace(/\r/g, "")
    .replace(/\n/g, "\\n").replace(/\t/g, "\\t") + '"';
}

// Inline `code` in help texts.
function richText(text) {
  const frag = document.createDocumentFragment();
  text.split("`").forEach((part, i) => frag.append(i % 2 ? el("code", { text: part }) : document.createTextNode(part)));
  return frag;
}

function autoGrow(ta) {
  ta.style.height = "auto";
  ta.style.height = Math.min(320, ta.scrollHeight + 2) + "px";
}

function setStatus(text, kind = "") {
  const s = $("#status");
  s.className = "status" + (kind ? " is-" + kind : "");
  s.querySelector(".status-text").textContent = text;
}

let toastTimer = null;
function toast(text) {
  const t = $("#toast");
  t.textContent = text;
  t.hidden = false;
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => { t.hidden = true; }, 2200);
}

function showBanner(text, actions = []) {
  const b = $("#banner");
  b.replaceChildren(el("span", { text }), ...actions);
  b.hidden = false;
}
const hideBanner = () => { $("#banner").hidden = true; };
const isDirty = () => S.dirtyArgs.size > 0 || S.bodyDirty || S.dataDirty;

// ============================================================================
// Words: names people recognise instead of parameter names
// ============================================================================

const NICE_TEMPLATES = { swiss: "Free document", blank: "Blank", cv: "CV", dossier: "Application", letter: "Letter", onepager: "One-pager",
  poster: "Poster", report: "Report", slides: "Slides", summary: "Summary", thesis: "Thesis", worksheet: "Worksheet", minutes: "Minutes", article: "Article", invoice: "Invoice" };

const LABELS = {
  accent: "Accent colour", tokens: "Design tokens (code)", data: "Data source", toc: "Table of contents",
  "toc-depth": "Contents depth", "figures-list": "List of figures", "tables-list": "List of tables", "todos-list": "List of todos", watermark: "Watermark",
  "theorem-counter": "Theorem numbers",
  "short-title": "Short title", cc: "Copy to", "show-grid": "Show grid in the PDF", "page-numbers": "Page numbers",
  "two-sided": "Two-sided printing", "fold-marks": "Fold marks",
  "return-address": "Return address", "window-geometry": "Window position (code)", "sidebar-side": "Sidebar side",
  "sidebar-fill": "Grey sidebar", "head-fill": "Coloured head", institution: "Institution", authors: "Authors",
  "label-columns": "Date column width", "sidebar-columns": "Sidebar width", "sidebar-gap": "Space beside the sidebar", "profile-size": "Profile text size",
  "citation-style": "Citation style", "figure-placement": "Figure placement", "chapter-pagebreak": "Chapters on new pages",
  "chapter-style": "Chapter openings", "heading-style": "Heading style", "section-fill": "Section slides",
  "answer-style": "Answer space", attendees: "Present", absent: "Absent", "actions-list": "Table of action items", "points-table": "Points table", "declaration-position": "Declaration position",
  "title-page": "Title page", "column-rule": "Rule between columns", "column-break": "Sections start a new column",
  head: "Title block", meta: "Facts", lead: "Lead text", band: "Coloured head",
  landscape: "Landscape", hang: "Margin column width", draft: "Draft mode",
  bibliography: "Bibliography file", agenda: "Agenda", progress: "Progress bar", aspect: "Format",
  variant: "Exam variant", anonymous: "Anonymous", "skills-style": "Skill levels", "one-page": "One page only",
  number: "Invoice number", due: "Payable by", "qr-bill": "QR-bill (code)", "vat-rate": "VAT rate (%)", prices: "Prices", discount: "Discount", rounding: "Round the total to",
  signer: "Signed by", signature: "Signature image", references: "Reference line", language: "Language",
  "equation-numbering": "Equation numbers", "figure-numbering": "Figure numbers", "code-list": "List of code",
  "equations-list": "List of equations", "ai-tools": "AI tools", "mini-toc": "Contents per chapter",
  "binding-offset": "Binding offset", "revision-history": "Revision history", "management-summary": "Management summary",
  todos: "Todos", "cv-options": "CV settings (code)",
};
const label = (name) => LABELS[name] || (name[0].toUpperCase() + name.slice(1)).replace(/-/g, " ");

const GROUP_ORDER = [["content", "Content"], ["look", "Look"], ["design", "Design"], ["layout", "Page & layout"], ["structure", "Structure"], ["advanced", "Advanced"]];
const LOOK = new Set(["language", "accent", "head-fill", "heading-style", "section-fill", "sidebar-fill", "column-rule", "profile-size",
  "answer-style", "skills-style", "fold-marks", "progress", "page-numbers", "show-grid", "logo", "chapter-style", "watermark"]);
const LAYOUT = new Set(["paper", "landscape", "columns", "aspect", "sidebar", "sidebar-columns", "sidebar-gap", "label-columns", "hang",
  "two-sided", "sidebar-side", "window", "figure-placement", "head", "chapter-pagebreak", "column-break",
  "declaration-position", "one-page", "footnotes", "title-page", "header", "footer", "return-address", "binding-offset"]);
const STRUCTURE = new Set(["toc", "toc-depth", "figures-list", "tables-list", "numbering", "bibliography", "citation-style",
  "appendix", "abbreviations", "declaration", "agenda", "points-table", "grade", "solutions", "variant", "draft", "fields",
  "todos-list", "theorem-counter", "actions-list", "equation-numbering", "figure-numbering", "code-list", "equations-list",
  "todos", "glossary", "symbols", "index", "mini-toc"]);
const ADVANCED = new Set(["data", "tokens", "window-geometry"]);
function groupOf(name) {
  if (ADVANCED.has(name)) return "advanced";
  if (LOOK.has(name)) return "look";
  if (LAYOUT.has(name)) return "layout";
  if (STRUCTURE.has(name)) return "structure";
  return "content";
}

function prettyValue(v) {
  if (isStringLit(v)) {
    const s = fromStringLit(v);
    if (/^[a-z]\d$/i.test(s)) return s.toUpperCase();          // a4 -> A4
    return s.charAt(0).toUpperCase() + s.slice(1);
  }
  return { auto: "Auto", none: "None", true: "On", false: "Off" }[v] || v;
}

// '"a" (default) | "b". Explanation'  ->  'Explanation'
function cleanDoc(p) {
  let d = (p.doc || "").replace(/\s*Default:.*$/, "").trim();
  if (p.values && p.values.length) {
    const i = d.search(/[.;:]\s/);
    if (i >= 0 && d.slice(0, i).includes("|")) d = d.slice(i + 2).trim();
    else if (i < 0 && d.includes("|")) d = "";
  }
  d = d.replace(/"([^"\s]{1,24})"/g, "`$1`");   // quoted values read as code
  if (/^(content|string|content or markup string|markup)\.?$/i.test(d)) d = "";   // only the type: no help
  return d.charAt(0).toUpperCase() + d.slice(1);
}

// ============================================================================
// Loading and saving
// ============================================================================

async function boot() {
  S.lib = await api("/api/library");
  initLayout();
  await loadState();
  if (S.grid && S.state.main) await setGrid(true, true);
  setInterval(poll, 1500);
  window.addEventListener("beforeunload", (e) => {
    if (isDirty() || S.saving) { e.preventDefault(); e.returnValue = ""; }
  });
}

async function loadState(file) {
  S.state = await api("/api/state");
  if (!S.state.main) return showNew();
  $("#new").hidden = true;
  fillFiles(S.state.files);
  await openFile(file || S.state.main);
  await refreshBuild(true);
}

function fillFiles(files) {
  $("#file").replaceChildren(...files.map((f) => el("option", { value: f, text: f === S.state.main ? f + " · main" : f })));
  if (S.doc) $("#file").value = S.doc.file;
}

async function openFile(file, keepTab) {
  const tab = keepTab ? currentTab() : null;
  S.doc = await api("/api/doc?file=" + encodeURIComponent(file));
  // the settings and blocks of the release the document imports
  if (S.doc.main) S.lib = await api("/api/library");
  S.args = Object.assign({}, S.doc.args || {});
  S.dirtyArgs.clear();
  S.bodyDirty = S.dataDirty = S.conflict = false;
  hideBanner();
  $("#file").value = S.doc.file;
  const tpl = S.doc.template;
  $("#template-chip").textContent = tpl ? (NICE_TEMPLATES[tpl] || tpl) : (S.doc.main ? "No template" : "Part");
  setBody(S.doc.body);
  $("#body").placeholder = tpl === "dossier"
    ? "Write the cover letter here. The CV comes from the CV data tab, the documents are listed in Settings."
    : S.doc.data && !S.doc.data.error
    ? "Most of this document comes from " + S.doc.data.file + " — edit it in the CV data tab. Text written here is added after it."
    : "Start writing. Begin a line with = for a heading; leave an empty line between paragraphs.";
  renderSettings();
  renderData();
  updateIdentity();
  const hasData = S.doc.data && !S.doc.data.error;
  selectTab(tab || (hasData && tpl === "cv" ? "data" : "text"));
}

function updateIdentity() {
  // Title: the document's own title or name, else the folder.
  let title = "";
  const t = S.args.title;
  if (t && isStringLit(t)) title = fromStringLit(t);
  const data = S.doc && S.doc.data && S.doc.data.value;
  if (!title && data && typeof data.name === "string") title = data.name;
  if (!title && S.state) title = S.state.dir.split("/").pop();
  title = title.replace(/[*_#\\]/g, "").replace(/\s+/g, " ").trim();
  $("#doc-title").textContent = title;
  document.title = title + " · swiss ui";
  // The editor wears the document's accent colour.
  const m = /rgb\(\s*"(#[0-9a-fA-F]{6})"\s*\)/.exec(S.args.accent || "") || /accent:\s*rgb\(\s*"(#[0-9a-fA-F]{6})"/.exec(S.args.tokens || "");
  const hex = m ? m[1] : (S.lib.accent || "#e2001a");
  const n = parseInt(hex.slice(1), 16);
  const root = document.documentElement.style;
  root.setProperty("--accent", hex);
  root.setProperty("--accent-tint", "rgba(" + (n >> 16) + "," + ((n >> 8) & 255) + "," + (n & 255) + ",0.10)");
}

function changed() {
  if (S.conflict) return;
  setStatus("Editing…");
  clearTimeout(S.saveTimer);
  S.saveTimer = setTimeout(save, 500);
}

// Saves the open file; while a save runs, a second call waits for it.
// Resolves to false when the change could not be saved.
function save() {
  clearTimeout(S.saveTimer);
  if (S.inflight) { S.again = true; return S.inflight; }
  if (!isDirty() || S.conflict) return Promise.resolve(true);
  S.inflight = saveNow().finally(() => { S.inflight = null; });
  return S.inflight;
}

// Saves until nothing is left to save: before another file is opened.
async function flush() {
  while ((S.inflight || isDirty()) && !S.conflict) if (!(await save())) return false;
  return true;
}

async function saveNow() {
  const doc = S.doc;  // the answers belong to this file, even if another one is open by then
  let failed = false;
  S.saving = true;
  setStatus("Saving…", "busy");
  try {
    if (S.dataDirty) {
      S.dataDirty = false;
      const d = doc.data;
      let r;
      try { r = await api("/api/data", { json: { file: d.file, mtime: d.mtime, value: d.value } }); }
      catch (e) { if (S.doc === doc) S.dataDirty = true; throw e; }
      d.mtime = r.mtime;
      if (S.doc === doc) showBuild(r.build);
    }
    if (S.dirtyArgs.size || S.bodyDirty) {
      const names = [...S.dirtyArgs], args = {};
      for (const n of names) args[n] = S.args[n] === undefined ? null : S.args[n];
      const body = S.bodyDirty ? $("#body").value : null;
      S.dirtyArgs.clear();
      S.bodyDirty = false;
      let r;
      try { r = await api("/api/save", { json: { file: doc.file, mtime: doc.mtime, args, body } }); }
      catch (e) {
        // keep the change, so the next edit or ⌘S sends it again
        if (S.doc === doc) { names.forEach((n) => S.dirtyArgs.add(n)); if (body !== null) S.bodyDirty = true; }
        throw e;
      }
      doc.mtime = r.mtime;
      if (body !== null) doc.body = body;
      if (S.doc === doc) {
        for (const [k, v] of Object.entries(r.args || {})) if (!S.dirtyArgs.has(k)) S.args[k] = v;
        showBuild(r.build);
      }
    }
  } catch (e) {
    failed = true;
    if (S.doc !== doc) { /* that file is closed; its error no longer applies */ }
    else if (e.status === 409) conflict();
    else setStatus("Not saved — " + e.message, "error");
  } finally {
    S.saving = false;
    // after a failure, wait for the next edit instead of retrying in a loop
    if (!failed && (S.again || isDirty()) && !S.conflict) S.saveTimer = setTimeout(save, 100);
    S.again = false;
  }
  return !failed;
}

function conflict() {
  S.conflict = true;
  setStatus("Not saved", "error");
  showBanner(S.doc.file + " was changed in another program. Load that version to keep editing; the last change made here is dropped.",
    [el("button.btn", { type: "button", text: "Load the new version", onclick: () => openFile(S.doc.file, true).then(() => refreshBuild(true)) })]);
}

async function poll() {
  if (!S.doc || S.saving || document.hidden) return;
  try {
    const mt = await api("/api/mtimes");
    if (S.saving) return;  // a save started meanwhile: its mtimes are not in this answer
    const mine = S.doc.file in mt && mt[S.doc.file] !== S.doc.mtime;
    const data = S.doc.data && S.doc.data.file in mt && mt[S.doc.data.file] !== S.doc.data.mtime;
    if (!S.conflict && (mine || data)) {
      if (isDirty()) conflict();
      else { await openFile(S.doc.file, true); toast("Updated from disk"); }
    }
    const files = Object.keys(mt);
    if (files.join("|") !== S.state.files.join("|")) { S.state.files = files; fillFiles(files); }
    await refreshBuild(false);
  } catch (e) { /* the server is busy or gone: next round */ }
}

async function refreshBuild(force) {
  showBuild(await api("/api/build" + (force ? "?force=1" : "")));
}

function showBuild(b) {
  if (!b || b.version === S.shownVersion) return;
  S.shownVersion = b.version;
  S.build = b;
  const errs = (b.errors || []).filter((e) => e.kind === "error");
  if (b.state === "ok") setStatus("Saved");
  else if (b.state === "error") setStatus(errs.length === 1 ? "1 error" : errs.length + " errors", "error");
  renderErrors(b.errors || []);
  $("#pages").classList.toggle("stale", b.state === "error");
  $("#stale").hidden = b.state !== "error" || !b.pages;
  if (b.pages_version != null && b.pages_version !== S.pagesVersion) loadPages(b.pages_version, b.pages, b.hashes);
  else if (!b.pages) showNoPages(b);
}

// ============================================================================
// Preview
// ============================================================================

function showNoPages(b) {
  const failed = b && b.state === "error";
  $("#pages").replaceChildren(el("div.placeholder", {},
    el("b", { text: failed ? "No preview yet" : "Building…" }),
    failed ? "Fix the error shown under the text, and the pages appear here." : ""));
  $("#page-info").textContent = "–";
}

async function loadPages(version, count, hashes = []) {
  S.pagesVersion = version;
  // a page already shown with the same content keeps its picture: after an
  // edit in a long document only the few pages that changed are fetched
  const shown = new Map();
  S.pageUrls.forEach((u, i) => { if (u && S.pageHashes[i]) shown.set(S.pageHashes[i], u); });
  const fetched = [];
  const urls = await Promise.all(Array.from({ length: count }, (_, i) => {
    if (hashes[i] && shown.has(hashes[i])) return shown.get(hashes[i]);
    // the token makes the address unique per server, so no cache mixes servers up
    return api("/api/page?v=" + version + "&n=" + (i + 1), { raw: true })
      .then((r) => (r.ok ? r.blob() : null))
      .then((b) => { const u = b ? URL.createObjectURL(b) : null; if (u) fetched.push(u); return u; });
  }));
  if (version !== S.pagesVersion) { fetched.forEach((u) => URL.revokeObjectURL(u)); return; }
  const box = $("#pages");
  if (!count) return showNoPages(S.build);
  if (box.querySelector(".placeholder")) box.replaceChildren();
  const imgs = Array.from(box.querySelectorAll("img.page"));
  urls.forEach((u, i) => {
    let img = imgs[i];
    if (!img) { img = el("img.page", { alt: "Page " + (i + 1) }); box.append(img); }
    img.onload = () => { applyZoom(img); updatePageInfo(); };
    if (u && img.src !== u) img.src = u;
  });
  imgs.slice(count).forEach((img) => img.remove());
  const kept = new Set(urls);
  S.pageUrls.forEach((u) => u && !kept.has(u) && URL.revokeObjectURL(u));
  S.pageUrls = urls;
  S.pageHashes = urls.map((u, i) => (u ? hashes[i] : null));
  updatePageInfo();
}

const ZOOMS = [0.5, 0.75, 1, 1.25, 1.5, 2, 3];

function applyZoom(img) {
  const fit = S.zoom === "fit";
  $("#pages").classList.toggle("fit", fit);
  $("#zoom-label").textContent = fit ? "Fit" : Math.round(S.zoom * 100) + " %";
  const imgs = img ? [img] : document.querySelectorAll("img.page");
  imgs.forEach((i) => { i.style.width = fit ? "" : (i.naturalWidth * S.zoom) + "px"; });
}

function currentScale() {
  const img = $("img.page");
  return img && img.naturalWidth ? img.clientWidth / img.naturalWidth : 1;
}

function zoomStep(dir) {
  const cur = S.zoom === "fit" ? currentScale() : S.zoom;
  const next = dir > 0 ? ZOOMS.find((z) => z > cur + 0.01) : [...ZOOMS].reverse().find((z) => z < cur - 0.01);
  if (next) { S.zoom = next; store.set("zoom", next); applyZoom(); }
}

const pageEls = () => Array.from(document.querySelectorAll("img.page"));

function updatePageInfo() {
  const pages = pageEls();
  if (!pages.length) { $("#page-info").textContent = "–"; return; }
  const wrap = $("#pages-wrap");
  const mid = wrap.scrollTop + wrap.clientHeight / 3;
  let cur = 0;
  pages.forEach((p, i) => { if (p.offsetTop <= mid) cur = i; });
  $("#page-info").textContent = (cur + 1) + " / " + pages.length;
  $("#page-prev").disabled = cur === 0;
  $("#page-next").disabled = cur === pages.length - 1;
  S.currentPage = cur;
}

function goPage(delta) {
  const pages = pageEls();
  const p = pages[Math.max(0, Math.min(pages.length - 1, S.currentPage + delta))];
  if (p) $("#pages-wrap").scrollTo({ top: p.offsetTop - 24, behavior: "smooth" });
}

async function setGrid(on, quiet) {
  S.grid = on;
  store.set("grid", on);
  $("#grid-toggle").setAttribute("aria-pressed", String(on));
  if (!quiet) setStatus(on ? "Drawing the grid…" : "Removing the grid…", "busy");
  try {
    S.shownVersion = -1;
    showBuild(await api("/api/grid", { json: { on } }));
  } catch (e) { setStatus("Grid failed — " + e.message, "error"); }
}

// ============================================================================
// Errors
// ============================================================================

function errorLines() {
  const set = new Set();
  if (!S.build || !S.doc) return set;
  for (const e of S.build.errors || []) {
    if (e.kind === "error" && e.file === S.doc.file && e.line) {
      const l = e.line - (S.doc.body_line || 1);
      if (l >= 0) set.add(l);
    }
  }
  return set;
}

function renderErrors(errors) {
  const shown = errors.filter((e) => e.kind === "error" || (S.doc && e.file === S.doc.file)).slice(0, 20);
  $("#errors").replaceChildren(...shown.map((e) => {
    let where = e.file ? e.file + (e.line ? " · line " + e.line : "") : "Error";
    if (S.doc && e.file === S.doc.file && e.line && e.line < (S.doc.body_line || 1)) where = "Settings";
    return el("button.error" + (e.kind === "warning" ? ".warning" : ""), { type: "button", onclick: () => gotoError(e) },
      el("span.where", { text: where }), el("span.what", { text: e.message }));
  }));
  paintHighlight();
}

function gotoError(e) {
  setView("write");
  if (e.file && S.doc && e.file !== S.doc.file && S.state.files.includes(e.file)) {
    openFile(e.file).then(() => gotoLine(e.line - (S.doc.body_line || 1), e.col));
    return;
  }
  if (S.doc && e.file === S.doc.file) {
    const line = e.line - (S.doc.body_line || 1);
    if (line >= 0) { selectTab("text"); gotoLine(line, e.col); }
    else { setView("settings"); toast("The error is in the settings at the top of " + S.doc.file); }
  }
}

function gotoLine(line, col = 1) {
  const ta = $("#body");
  const lines = ta.value.split("\n");
  line = Math.max(0, line);
  let pos = 0;
  for (let i = 0; i < Math.min(line, lines.length); i++) pos += lines[i].length + 1;
  ta.focus();
  ta.setSelectionRange(pos + Math.max(0, col - 1), pos + (lines[line] || "").length);
  ta.scrollTop = Math.max(0, line * 22 - ta.clientHeight / 3);
  syncScroll();
}

// ============================================================================
// Settings
// ============================================================================

function currentParams() {
  const t = S.doc && S.doc.template && S.lib.templates[S.doc.template];
  return t ? t.params : [];
}

function setArg(name, expr, opts = {}) {
  const p = currentParams().find((x) => x.name === name);
  if (typeof expr === "string" && p && expr.trim() === p.default) expr = null;
  if (expr === null || expr === undefined || (typeof expr === "string" && expr.trim() === "")) delete S.args[name];
  else S.args[name] = expr;
  S.dirtyArgs.add(name);
  const field = document.querySelector('.field[data-name="' + name + '"]');
  if (field) {
    field.classList.toggle("set", name in S.args);
    const r = field.querySelector(".reset");
    if (r) r.hidden = !(name in S.args);
  }
  updateCounts();
  if (name === "accent" || name === "tokens" || name === "title") updateIdentity();
  if (opts.rerender) renderSettings();
  changed();
}

const groupState = (tpl) => store.get("groups:" + tpl, { content: true, look: true });

function renderSettings() {
  const box = $("#settings");
  const t = S.doc && S.doc.template && S.lib.templates[S.doc.template];
  if (!t) {
    box.replaceChildren(el("p.empty-note", {
      text: S.doc && !S.doc.main
        ? "This file is part of the document. Its settings are in " + S.state.main + " — choose it at the top."
        : "This file has no #show: line with a swiss template, so there are no settings to show.",
    }));
    return;
  }
  const q = $("#filter").value.trim().toLowerCase();
  const params = t.params.slice();
  const hasTokens = params.some((p) => p.name === "tokens");
  // The language lives in the tokens: offer it as its own setting.
  if (hasTokens) params.unshift({ name: "language", kind: "language", doc: "Labels, dates, quotes and hyphenation.", values: [] });
  const match = (p) => !q || p.name.includes(q) || label(p.name).toLowerCase().includes(q) || (p.doc || "").toLowerCase().includes(q);
  const open = groupState(S.doc.template);
  const groups = GROUP_ORDER.map(([key, title]) => {
    const ps = params.filter((p) => groupOf(p.name) === key && match(p));
    const nodes = [...ps.map(field), ...(key === "design" && hasTokens ? designFields(q) : [])];
    if (!nodes.length) return null;
    const set = nodes.filter((n) => n.classList.contains("set")).length;
    const d = el("details.group", { "data-group": key, open: q || open[key] || set > 0 ? true : null },
      el("summary", {}, title, el("span.count", { text: set ? set + " set" : "" })),
      ...nodes);
    d.addEventListener("toggle", () => {
      if (q) return;
      const st = groupState(S.doc.template);
      st[key] = d.open;
      store.set("groups:" + S.doc.template, st);
    });
    return d;
  }).filter(Boolean);
  box.replaceChildren(...[
    el("p.tpl-summary", { text: t.summary.charAt(0).toUpperCase() + t.summary.slice(1) + "." }),
    S.lib.upgrade ? el("p.release-note", {}, "This document uses swiss " + S.lib.version + ": these are its settings. ",
      el("code", { text: "swiss upgrade" }), " moves it to " + S.lib.upgrade + ", with its new settings.") : null,
    ...groups,
    groups.length ? null : el("p.empty-note", { text: "No setting matches “" + q + "”." })].filter(Boolean));
}

function rerenderSettings() {
  const sc = $("#settings").scrollTop;
  renderSettings();
  $("#settings").scrollTop = sc;
}

function updateCounts() {
  document.querySelectorAll(".group").forEach((g) => {
    const n = g.querySelectorAll(".field.set").length;
    g.querySelector(".count").textContent = n ? n + " set" : "";
  });
}

function field(p) {
  const val = p.kind === "language" ? languageOf() : S.args[p.name];
  const set = p.kind === "language" ? !!val : val !== undefined;
  const wrap = el("div.field" + (set ? ".set" : ""), { "data-name": p.name });
  const reset = el("button.link-btn.reset", { type: "button", text: "Reset", title: "Back to the default", hidden: !set || p.kind === "language",
    onclick: () => setArg(p.name, null, { rerender: true }) });
  const head = el("div.field-head", {}, el("span.field-label", { text: label(p.name), title: p.name }), el("span.grow"), reset);
  wrap.append(head);
  let control;
  switch (p.kind) {
    case "bool": control = boolControl(p, val); break;
    case "choice": control = /datetime/.test(p.doc) ? dateControl(p, val) : choiceControl(p, val, head); break;
    case "color": control = colorControl(p, val, head); break;
    case "file": control = fileControl(p, val, wrap); break;
    case "language": control = languageControl(); break;
    case "tokens": control = codeInput(p, val, true); break;
    case "band": control = bandControl(p, val, head); break;
    default: control = textControl(p, val, head, reset);
  }
  wrap.append(control);
  const doc = p.kind === "language" ? p.doc
    : p.name === "accent" ? "The one colour for rules, labels and highlights."
    : p.kind === "band" ? bandDoc(p)
    : cleanDoc(p);
  if (doc) wrap.append(el("div.field-doc", {}, richText(doc)));
  return wrap;
}

function codeInput(p, val, multiline) {
  const attrs = {
    value: val === undefined ? "" : val,
    placeholder: p.default && p.default !== "none" ? p.default : "",
    spellcheck: false,
    oninput: (e) => { if (e.target.tagName === "TEXTAREA") autoGrow(e.target); setArg(p.name, e.target.value); },
  };
  const ta = multiline || (val && (val.includes("\n") || val.length > 34));
  const node = ta ? el("textarea.code", Object.assign(attrs, { rows: 1 })) : el("input.code", Object.assign(attrs, { type: "text" }));
  if (ta) requestAnimationFrame(() => autoGrow(node));
  // the Design fields show the tokens too: redraw them when the code is done
  if (p.name === "tokens") node.addEventListener("change", rerenderSettings);
  return node;
}

function boolControl(p, val) {
  const on = (val === undefined ? p.default : val) === "true";
  const state = el("span.state", { text: on ? "On" : "Off" });
  return el("label.switch", {},
    el("input", { type: "checkbox", checked: on, "aria-label": label(p.name),
      onchange: (e) => { state.textContent = e.target.checked ? "On" : "Off"; setArg(p.name, e.target.checked ? "true" : "false"); } }),
    el("span.track"), state);
}

function choiceValues(p) {
  const values = p.values.slice();
  if (p.default && !values.includes(p.default)) values.unshift(p.default);
  return values;
}

function segmented(values, current, onPick, labelFn = prettyValue) {
  const seg = el("div.seg", { role: "group" });
  values.forEach((v) => {
    const b = el("button", { type: "button", "aria-pressed": String(v === current), text: labelFn(v) });
    b.addEventListener("click", () => {
      seg.querySelectorAll("button").forEach((x) => x.setAttribute("aria-pressed", String(x === b)));
      onPick(v);
    });
    seg.append(b);
  });
  return seg;
}

function choiceControl(p, val, head) {
  const values = choiceValues(p);
  const current = val === undefined ? p.default : val;
  const known = values.includes(current);
  const other = codeInput(p, known ? undefined : val, false);
  other.hidden = known;
  const short = values.length <= 4 && values.every((v) => String(prettyValue(v)).length <= 12);
  let control;
  if (short) {
    control = segmented(values, known ? current : null, (v) => { other.hidden = true; setArg(p.name, v); });
    head.insertBefore(el("button.link-btn", { type: "button", text: "Custom", title: "Enter another value as code",
      onclick: () => { other.hidden = !other.hidden; if (!other.hidden) other.focus(); } }), head.lastChild);
  } else {
    control = el("select", { "aria-label": label(p.name) },
      ...values.map((v) => el("option", { value: v, text: prettyValue(v) + (v === p.default ? " — default" : "") })),
      el("option", { value: "\u0000", text: "Other…" }));
    control.value = known ? current : "\u0000";
    control.addEventListener("change", () => {
      if (control.value === "\u0000") { other.hidden = false; other.focus(); return; }
      other.hidden = true;
      setArg(p.name, control.value);
    });
  }
  return el("div", {}, control, other);
}

function dateControl(p, val) {
  const values = choiceValues(p);
  const m = /datetime\(\s*year:\s*(\d+),\s*month:\s*(\d+),\s*day:\s*(\d+)\s*\)/.exec(val || "");
  const chosen = m ? new Date(+m[1], +m[2] - 1, +m[3]) : null;
  const current = val === undefined ? p.default : (m ? "date" : val);
  const picker = datePicker(chosen, (d) =>
    setArg(p.name, "datetime(year: " + d.getFullYear() + ", month: " + (d.getMonth() + 1) + ", day: " + d.getDate() + ")"));
  picker.hidden = current !== "date";
  const labels = { auto: "Today", none: "None", date: "Pick a date" };
  const seg = segmented([...values.filter((v) => v === "auto" || v === "none"), "date"], current, (v) => {
    picker.hidden = v !== "date";
    if (v === "date") picker.open();
    else setArg(p.name, v);
  }, (v) => labels[v] || prettyValue(v));
  return el("div", {}, seg, picker);
}

// A small calendar: a button with the chosen date, and a month grid under it.
// Weeks start on Monday; arrow keys move by day and week, Escape closes.
const sameDay = (a, b) => a && b && a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate();
const longDate = (d) => d.toLocaleDateString("en-GB", { day: "numeric", month: "long", year: "numeric" });

function datePicker(chosen, onPick) {
  let view = new Date((chosen || new Date()).getFullYear(), (chosen || new Date()).getMonth(), 1);
  const btn = el("button.date-btn", { type: "button", "aria-expanded": "false" });
  const cal = el("div.cal", { hidden: true, role: "group", "aria-label": "Calendar" });
  const box = el("div.date-pick", {}, btn, cal);

  function caption() { btn.textContent = chosen ? longDate(chosen) : "Choose a day"; }

  function draw(focusDay) {
    const y = view.getFullYear(), mo = view.getMonth();
    const first = (new Date(y, mo, 1).getDay() + 6) % 7;          // Monday = 0
    const days = new Date(y, mo + 1, 0).getDate();
    const today = new Date();
    const grid = el("div.cal-grid", {},
      ...["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"].map((w) => el("span.cal-wd", { text: w })),
      ...Array.from({ length: first }, () => el("span")));
    for (let d = 1; d <= days; d++) {
      const date = new Date(y, mo, d);
      const b = el("button.cal-day" + (sameDay(date, today) ? ".today" : ""), {
        type: "button", text: String(d), "aria-label": longDate(date),
        "aria-pressed": String(!!sameDay(date, chosen)), "data-day": d,
        onclick: () => { chosen = date; caption(); onPick(date); close(); btn.focus(); },
        onkeydown: (e) => {
          const step = { ArrowLeft: -1, ArrowRight: 1, ArrowUp: -7, ArrowDown: 7 }[e.key];
          if (!step) return;
          e.preventDefault();
          const next = new Date(y, mo, d + step);
          if (next.getMonth() !== mo) { view = new Date(next.getFullYear(), next.getMonth(), 1); draw(next.getDate()); }
          else cal.querySelector('[data-day="' + next.getDate() + '"]').focus();
        },
      });
      grid.append(b);
    }
    const move = (n) => { view = new Date(y, mo + n, 1); draw(); };
    cal.replaceChildren(
      el("div.cal-head", {},
        el("button.icon", { type: "button", text: "‹", title: "Previous month", "aria-label": "Previous month", onclick: () => move(-1) }),
        el("span.cal-month", { text: view.toLocaleDateString("en-GB", { month: "long", year: "numeric" }) }),
        el("button.icon", { type: "button", text: "›", title: "Next month", "aria-label": "Next month", onclick: () => move(1) })),
      grid,
      el("div.cal-foot", {}, el("button.link-btn", { type: "button", text: "Go to today", onclick: () => {
        const t = new Date();
        view = new Date(t.getFullYear(), t.getMonth(), 1);
        draw(t.getDate());
      } })));
    if (focusDay) cal.querySelector('[data-day="' + focusDay + '"]').focus();
  }

  function close() { cal.hidden = true; btn.setAttribute("aria-expanded", "false"); }
  box.open = () => {
    if (chosen) view = new Date(chosen.getFullYear(), chosen.getMonth(), 1);
    draw();
    cal.hidden = false;
    btn.setAttribute("aria-expanded", "true");
    (cal.querySelector('.cal-day[aria-pressed="true"]') || cal.querySelector(".cal-day.today") || cal.querySelector(".cal-day")).focus();
  };
  btn.addEventListener("click", () => (cal.hidden ? box.open() : close()));
  cal.addEventListener("keydown", (e) => { if (e.key === "Escape") { e.stopPropagation(); close(); btn.focus(); } });
  caption();
  return box;
}

const SWATCHES = ["#e2001a", "#0050b4", "#007a5e", "#e07000", "#6e2a8c", "#111111"];

function colorControl(p, val, head) {
  const m = /^rgb\(\s*"(#[0-9a-fA-F]{6})"\s*\)$/.exec((val || "").trim());
  const current = m ? m[1].toLowerCase() : (val === undefined ? (S.lib.accent || SWATCHES[0]).toLowerCase() : null);
  const code = codeInput(p, val, false);
  code.classList.add("color-code");
  code.hidden = !(val && !m);
  const row = el("div.colors");
  const pick = (hex) => {
    row.querySelectorAll(".swatch").forEach((b) => b.setAttribute("aria-pressed", String(b.dataset.c === hex)));
    code.value = 'rgb("' + hex + '")';
    setArg(p.name, p.name === "accent" && hex === (S.lib.accent || "").toLowerCase() ? null : code.value);
  };
  SWATCHES.forEach((c) => {
    const b = el("button.swatch", { type: "button", title: c, "aria-label": "Colour " + c, "data-c": c, "aria-pressed": String(c === current), onclick: () => pick(c) });
    b.style.background = c;
    row.append(b);
  });
  row.append(el("label.picker", { title: "Any colour" }, "+",
    el("input", { type: "color", value: current || "#e2001a", "aria-label": "Any colour", oninput: (e) => pick(e.target.value.toLowerCase()) })));
  head.insertBefore(el("button.link-btn", { type: "button", text: "Code", title: "Write the colour as Typst code",
    onclick: () => { code.hidden = !code.hidden; } }), head.lastChild);
  return el("div", {}, row, code);
}

function fileControl(p, val, wrap) {
  const text = codeInput(p, val, false);
  text.classList.add("input");
  text.placeholder = 'path("photo.jpg")';
  const choose = (name) => { text.value = 'path("' + name + '")'; setArg(p.name, text.value); };
  const btn = el("button.btn.quiet", { type: "button", text: "Choose…", onclick: () => pickFile(choose) });
  wrap.addEventListener("dragover", (e) => { if (hasFiles(e)) { e.preventDefault(); wrap.classList.add("dragover"); } });
  wrap.addEventListener("dragleave", () => wrap.classList.remove("dragover"));
  wrap.addEventListener("drop", (e) => {
    wrap.classList.remove("dragover");
    if (!hasFiles(e)) return;
    e.preventDefault();
    upload(e.dataTransfer.files[0]).then((n) => n && choose(n));
  });
  return el("div.file-row", {}, text, btn);
}

function textControl(p, val, head, reset) {
  // Text writes a Typst string (markup like *bold* works); code writes the expression.
  let asText = p.kind === "text" ? (val === undefined || isStringLit(val)) : (val !== undefined && isStringLit(val));
  const box = el("div");
  const toggle = el("button.link-btn", { type: "button" });
  function draw() {
    let input;
    if (asText) {
      const v = val === undefined ? "" : fromStringLit(val);
      const ph = p.default && !["none", '""', "auto"].includes(p.default) ? prettyValue(p.default) : "";
      input = el("textarea", { value: v, rows: 1, placeholder: ph, "aria-label": label(p.name),
        oninput: (e) => { val = e.target.value === "" ? undefined : toStringLit(e.target.value); autoGrow(e.target); setArg(p.name, val || null); } });
      requestAnimationFrame(() => autoGrow(input));
    } else {
      input = codeInput(p, val, false);
      input.addEventListener("input", (e) => { val = e.target.value === "" ? undefined : e.target.value; });
    }
    toggle.textContent = asText ? "Code" : "Text";
    toggle.title = asText ? "Write a Typst expression instead, e.g. [content] or a list" : "Write plain text (markup like *bold* works)";
    box.replaceChildren(input);
  }
  toggle.addEventListener("click", () => {
    if (!asText && val !== undefined && !isStringLit(val)) val = toStringLit(val);
    asText = !asText;
    draw();
    if (val !== undefined) setArg(p.name, val);
  });
  draw();
  if (p.kind === "text" || (val !== undefined && isStringLit(val))) head.insertBefore(toggle, reset);
  return box;
}

// ============================================================================
// Header and footer: three slots, as (left: .., middle: .., right: ..)
// ============================================================================

const SLOTS = [["left", "Left"], ["middle", "Middle"], ["right", "Right"]];
// What the buttons put into a slot: the values the library exports.
const SLOT_VALUES = [["logo", "Logo"], ["page-number", "Page number"], ["page-count", "Page count"],
  ["chapter", "Chapter"], ["doc-title", "Title"], ["today", "Date"]];

// A slot's expression as markup for the input: [Text #logo] -> "Text #logo".
function slotToMarkup(v) {
  const s = v.trim();
  if (s.startsWith("[") && s.endsWith("]")) return s.slice(1, -1);
  if (isStringLit(s)) return fromStringLit(s);
  if (/^[A-Za-z_][\w-]*$/.test(s)) return "#" + s;
  return "#(" + s + ")";
}
// ... and back: "#logo" -> logo, "Text" -> [Text].
function markupToSlot(m) {
  if (/^#[A-Za-z_][\w-]*$/.test(m.trim())) return m.trim().slice(1);
  return "[" + m + "]";
}

// "auto (title, chapter) | none | …" -> what the template puts there.
function bandDoc(p) {
  const own = /auto \(([^)]*)\)/.exec(p.doc || "");
  const where = p.name === "header" ? "From the second page, unless switched on for the first. " : "";
  return (own ? "Template's: " + own[1].replace(/^default, /, "") + ". " : "") + where
    + "Text in a slot is markup (*bold* works); Insert adds the logo, page number and more.";
}

function bandControl(p, val, head) {
  const dict = val === undefined ? null : parseDict(val);
  const mode = val === undefined ? "default" : val.trim() === "none" ? "off" : dict ? "custom" : "code";
  const box = el("div.band");
  const code = codeInput(p, mode === "code" ? val : undefined, false);
  const d = dict || { entries: [] };
  const write = () => setArg(p.name, d.entries.length ? dictFormat(d) : "(:)");
  let target = null;   // the slot input the value buttons write into

  const rows = SLOTS.map(([key, name]) => {
    const cur = dictGet(d, [key]);
    const empty = typeof cur === "string" && cur.trim() === "none";
    const input = el("input.input", { type: "text", "aria-label": label(p.name) + " " + name.toLowerCase(),
      value: typeof cur === "string" && !empty ? slotToMarkup(cur) : "",
      placeholder: empty ? "empty" : "the template's own", disabled: empty, spellcheck: false });
    input.addEventListener("focus", () => { target = input; });
    input.addEventListener("input", () => {
      dictSet(d, [key], input.value.trim() === "" ? undefined : markupToSlot(input.value));
      write();
    });
    const clear = el("button.link-btn", { type: "button", text: "Empty", "aria-pressed": String(empty),
      title: "Leave this slot empty instead of the template's own" });
    clear.addEventListener("click", () => {
      const on = clear.getAttribute("aria-pressed") !== "true";
      clear.setAttribute("aria-pressed", String(on));
      input.disabled = on;
      input.placeholder = on ? "empty" : "the template's own";
      if (on) input.value = "";
      dictSet(d, [key], on ? "none" : undefined);
      write();
    });
    input.dataset.slot = key;
    return el("div.band-row", {}, el("span.band-name", { text: name }), input, clear);
  });
  const values = el("div.band-values", {}, el("span.band-name", { text: "Insert" }), el("div.band-buttons", {},
    ...SLOT_VALUES.map(([v, name]) => el("button.btn.quiet.small", { type: "button", text: name,
      title: "Put #" + v + " into the slot you were writing in",
      onmousedown: (e) => e.preventDefault(),   // keep the focus in the slot
      onclick: () => {
        const input = target && !target.disabled ? target : rows.map((r) => r.querySelector("input")).find((i) => !i.disabled);
        if (!input) return;
        const at = input.selectionStart ?? input.value.length;
        const before = input.value.slice(0, at), after = input.value.slice(input.selectionEnd ?? at);
        const word = "#" + v + (after && !/^\s/.test(after) ? " " : "");
        input.value = before + (before && !/\s$/.test(before) ? " " : "") + word + after;
        input.dispatchEvent(new Event("input"));
        input.focus();
      } }))));
  const firstOn = dictGet(d, ["first"]);
  const first = el("label.switch", {},
    el("input", { type: "checkbox", checked: firstOn === "true", "aria-label": "Also on the first page",
      onchange: (e) => { dictSet(d, ["first"], e.target.checked ? "true" : undefined); write(); } }),
    el("span.track"), el("span.state", { text: "Also on the first page" }));
  const custom = el("div.band-custom", {}, ...rows, values, first);

  const show = (m) => { custom.hidden = m !== "custom"; code.hidden = m !== "code"; };
  // Without a header by default, "the template's" and "off" are the same.
  const none = p.default === "none";
  const modes = none ? ["off", "custom"] : ["default", "off", "custom"];
  const current = mode === "code" ? null : none && mode === "default" ? "off" : mode;
  const seg = segmented(modes, current, (m) => {
    show(m);
    if (m === "default" || (m === "off" && none)) setArg(p.name, null);
    else if (m === "off") setArg(p.name, "none");
    else write();
  }, (m) => ({ default: "Template's", off: "Off", custom: "Custom" }[m]));
  head.insertBefore(el("button.link-btn", { type: "button", text: "Code", title: "Write the " + p.name + " as Typst code",
    onclick: () => { code.hidden = !code.hidden; } }), head.lastChild);
  show(mode);
  box.append(seg, custom, code);
  return box;
}

function languageOf() {
  const v = dictGet(parseDict(S.args.tokens || ""), ["lang"]);
  return typeof v === "string" && isStringLit(v) ? fromStringLit(v) : null;
}

function languageControl() {
  const names = { en: "English", de: "Deutsch", fr: "Français", it: "Italiano", es: "Español" };
  const seg = segmented(S.lib.languages, languageOf() || "en", (lang) => {
    if (!setTokens([[["lang"], lang === "en" ? undefined : toStringLit(lang)]])) {
      toast("The tokens are written as code: change the language under Advanced");
      return;
    }
    const lf = document.querySelector('.field[data-name="language"]');
    if (lf) lf.classList.toggle("set", !!languageOf());
    updateCounts();
  }, (l) => l.toUpperCase());
  seg.querySelectorAll("button").forEach((b, i) => { b.title = names[S.lib.languages[i]] || ""; });
  return seg;
}

// ============================================================================
// Design tokens as a form
// ============================================================================

// A Typst dictionary literal as { entries: [[key, value], ...] }, where a value
// is a nested dictionary or the text of its expression. null when the
// expression is not a plain dictionary (e.g. a variable from a house style).
function parseDict(src) {
  const s = src || "";
  let i = 0;
  const ws = () => {
    for (;;) {
      while (i < s.length && /\s/.test(s[i])) i++;
      if (s.startsWith("//", i)) { while (i < s.length && s[i] !== "\n") i++; }
      else if (s.startsWith("/*", i)) { const k = s.indexOf("*/", i); i = k < 0 ? s.length : k + 2; }
      else return;
    }
  };
  const looksLikeDict = () => /^\(\s*(:\s*\)|(?:[A-Za-z_][\w-]*|"[^"]*")\s*:)/.test(s.slice(i));
  const raw = () => {
    const a = i;
    let depth = 0;
    while (i < s.length) {
      const c = s[i];
      if (c === '"') { i++; while (i < s.length && s[i] !== '"') i += s[i] === "\\" ? 2 : 1; i++; continue; }
      if ("([{".includes(c)) depth++;
      else if (")]}".includes(c)) { if (depth === 0) break; depth--; }
      else if (c === "," && depth === 0) break;
      i++;
    }
    return s.slice(a, i).trim();
  };
  const dict = () => {
    i++;
    ws();
    const d = { entries: [] };
    if (s[i] === ":") { i++; ws(); if (s[i] !== ")") throw new Error(); i++; return d; }
    for (;;) {
      ws();
      if (s[i] === ")") { i++; return d; }
      const m = /^(?:[A-Za-z_][\w-]*|"[^"]*")/.exec(s.slice(i));
      if (!m) throw new Error();
      i += m[0].length;
      const key = m[0][0] === '"' ? m[0].slice(1, -1) : m[0];
      ws();
      if (s[i] !== ":") throw new Error();
      i++;
      ws();
      const val = s[i] === "(" && looksLikeDict() ? dict() : raw();
      if (val === "") throw new Error();
      d.entries.push([key, val]);
      ws();
      if (s[i] === ",") { i++; continue; }
      if (s[i] === ")") { i++; return d; }
      throw new Error();
    }
  };
  try {
    ws();
    if (i === s.length) return { entries: [] };
    if (s[i] !== "(" || !looksLikeDict()) return null;
    const d = dict();
    ws();
    return i === s.length ? d : null;
  } catch (e) { return null; }
}

function dictGet(d, path) {
  let cur = d;
  for (const k of path) {
    if (!cur || typeof cur !== "object") return undefined;
    const e = cur.entries.find((x) => x[0] === k);
    if (!e) return undefined;
    cur = e[1];
  }
  return cur;
}

// value: the expression text, or undefined to remove the key
function dictSet(d, path, value) {
  const [k, ...rest] = path;
  let idx = d.entries.findIndex((x) => x[0] === k);
  if (!rest.length) {
    if (value === undefined) { if (idx >= 0) d.entries.splice(idx, 1); }
    else if (idx >= 0) d.entries[idx][1] = value;
    else d.entries.push([k, value]);
    return;
  }
  let child = idx >= 0 ? d.entries[idx][1] : null;
  if (!child || typeof child !== "object") {
    if (value === undefined) return;
    child = { entries: [] };
    if (idx >= 0) d.entries[idx][1] = child; else { d.entries.push([k, child]); idx = d.entries.length - 1; }
  }
  dictSet(child, rest, value);
  if (!child.entries.length) d.entries.splice(d.entries.findIndex((x) => x[0] === k), 1);
}

const dictKey = (k) => (/^[A-Za-z_][\w-]*$/.test(k) ? k : JSON.stringify(k));
const dictInline = (d) => (d.entries.length
  ? "(" + d.entries.map(([k, v]) => dictKey(k) + ": " + (typeof v === "string" ? v : dictInline(v))).join(", ") + ")"
  : "(:)");
// one line when short, else one key per line
function dictFormat(d) {
  const one = dictInline(d);
  if (one.length <= 72) return one;
  return "(\n" + d.entries.map(([k, v]) => "    " + dictKey(k) + ": " + (typeof v === "string" ? v : dictInline(v)) + ",").join("\n") + "\n  )";
}

// Change several tokens at once; false when the tokens are not a plain dictionary.
function setTokens(pairs) {
  const d = parseDict(S.args.tokens || "");
  if (!d) return false;
  for (const [path, v] of pairs) dictSet(d, path, v);
  const v = d.entries.length ? dictFormat(d) : null;
  setArg("tokens", v);
  const t = document.querySelector('.field[data-name="tokens"] .code');
  if (t && document.activeElement !== t) { t.value = v || ""; autoGrow(t); }
  return true;
}

// Defaults: the library's, except where a template brings its own.
const OWN_TOKENS = {
  slides: ["paper", "unit", "gutter", "margin", "size", "pitch"],
  summary: ["margin", "size", "pitch"],
  poster: ["unit", "gutter", "margin", "size", "pitch", "stroke"],
};
function tokenDefault(path) {
  if ((OWN_TOKENS[S.doc.template] || []).includes(path[0])) return undefined;
  const top = S.lib.tokens && S.lib.tokens[path[0]];
  if (!top) return undefined;
  return path.length === 1 ? top.default : dictGet(parseDict(top.default), path.slice(1));
}

const PT = { pt: 1, mm: 72 / 25.4, cm: 72 / 2.54, in: 72 };
const toPt = (raw) => { const m = /^(\d*\.?\d+)(pt|mm|cm|in)$/.exec(raw || ""); return m ? +m[1] * PT[m[2]] : null; };
const showLen = (raw, unit) => { const m = /^(\d*\.?\d+)(pt|mm|cm|in)$/.exec(raw || ""); return m && m[2] === unit ? m[1] : (raw || ""); };
function normLen(text, unit) {
  const t = text.trim().replace(",", ".");
  if (!t) return undefined;
  if (/^\d*\.?\d+$/.test(t)) return t + unit;
  if (/^\d*\.?\d+\s*(pt|mm|cm|in)$/.test(t)) return t.replace(/\s+/g, "");
  return null;
}

const ascending = (xs) => xs.every((x, i) => i === 0 || x > xs[i - 1]);

const DESIGN = [
  { sub: "Type" },
  { label: "Type sizes", path: ["size"], kind: "lengths", unit: "pt",
    keys: ["small", "body", "large", "display"], names: ["Small", "Body", "Large", "Display"],
    doc: "The four sizes, in pt. Each is larger than the one before.",
    check: (v) => (ascending(v.filter((x) => x !== null)) ? "" : "The sizes must grow from small to display.") },
  { sub: "Grid" },
  { label: "Base unit", path: [], kind: "lengths", unit: "mm", keys: ["unit"], names: [""],
    doc: "The baseline grid: every vertical distance is a multiple of it." },
  { label: "Gutter", path: [], kind: "lengths", unit: "mm", keys: ["gutter"], names: [""],
    doc: "The space between the 12 columns." },
  { label: "Margins", path: ["margin"], kind: "lengths", unit: "mm",
    keys: ["left", "right", "top", "bottom"], names: ["Left", "Right", "Top", "Bottom"],
    doc: "Left and right differ: the page is asymmetric.",
    check: (v) => (v[0] !== null && v[1] !== null && Math.abs(v[0] - v[1]) < 0.01 ? "Left and right must differ." : "") },
  { sub: "Colour and lines" },
  { label: "Grey", path: ["gray"], kind: "gray", doc: "Secondary text: captions, dates, notes." },
  { label: "Rule weights", path: ["stroke"], kind: "lengths", unit: "pt",
    keys: ["hair", "regular", "heavy"], names: ["Hair", "Regular", "Heavy"],
    presets: { Light: ["0.3pt", "0.5pt", "1.5pt"], Regular: null, Strong: ["0.75pt", "1pt", "3pt"] },
    doc: "Every line uses one of these three, in pt.",
    check: (v) => (v.filter((x) => x !== null).every((x, i, a) => i === 0 || x >= a[i - 1]) ? "" : "Hair ≤ regular ≤ heavy.") },
  { sub: "Text" },
  { label: "Hyphenation", path: ["hyphenate"], kind: "bool", doc: "Break long words at the end of a line." },
  { label: "Region", path: ["region"], kind: "choice", values: ["none", "ch", "de", "at", "fr", "it"],
    names: ["None", "Switzerland", "Germany", "Austria", "France", "Italy"], unset: "none",
    doc: "Quotes and numbers as written in that country: Switzerland sets 1’000.50 and «quotes»." },
  { label: "Figures", path: ["figures"], kind: "choice", values: ["proportional", "tabular"], names: ["Proportional", "Tabular"],
    doc: "Tabular figures all have the same width, so numbers line up in columns." },
  { label: "Emphasis", path: ["emphasis"], kind: "choice", values: ["accent", "bold"], names: ["Accent colour", "Bold"],
    doc: "How `_text_` is set. Never italic." },
  { label: "Links", path: ["links"], kind: "choice", values: ["plain", "accent", "underline"], names: ["Plain", "Accent", "Underline"] },
  { label: "List marker", path: ["marker"], kind: "choice", values: ["–", "•", "▪"], names: ["–", "•", "▪"],
    doc: "The bullet of `-` lists, in the accent colour." },
  { sub: "Rules" },
  { label: "Check the style rules", path: ["strict"], kind: "bool",
    doc: "Four ascending sizes, asymmetric margins, 12 columns. Off lets the document break them on purpose." },
];

function designFields(q) {
  const model = parseDict(S.args.tokens || "");
  if (!model) {
    if (q && !"design tokens".includes(q)) return [];
    return [el("p.empty-note", { text: "The design tokens are written as code here, so they can only be changed under Advanced." })];
  }
  const out = [];
  let sub = null;
  for (const spec of DESIGN) {
    if (spec.sub) { sub = spec.sub; continue; }
    if (!((spec.path[0] || spec.keys[0]) in S.lib.tokens)) continue;  // not in this release
    if (q && !(spec.label + " " + (spec.doc || "") + " " + spec.path.join(" ") + " " + (spec.keys || []).join(" ")).toLowerCase().includes(q)) continue;
    if (sub) { out.push(el("div.sub", { text: sub })); sub = null; }
    out.push(designField(spec, model));
  }
  return out;
}

function designField(spec, model) {
  const paths = spec.keys ? spec.keys.map((k) => [...spec.path, k]) : [spec.path];
  const isSet = () => { const d = parseDict(S.args.tokens || ""); return !!d && paths.some((p) => dictGet(d, p) !== undefined); };
  const wrap = el("div.field" + (isSet() ? ".set" : ""), { "data-token": paths[0].join(".") });
  const mark = () => {
    wrap.classList.toggle("set", isSet());
    reset.hidden = !isSet();
    updateCounts();
  };
  const reset = el("button.link-btn.reset", { type: "button", text: "Reset", title: "Back to the default", hidden: !isSet(),
    onclick: () => { setTokens(paths.map((p) => [p, undefined])); rerenderSettings(); } });
  const head = el("div.field-head", {}, el("span.field-label", { text: spec.label }), el("span.grow"), reset);
  wrap.append(head);
  const write = (pairs) => { setTokens(pairs); mark(); };
  const cur = dictGet(model, paths[0]);
  const def = tokenDefault(paths[0]);

  if (spec.kind === "lengths") {
    const warn = el("div.warn", { hidden: true });
    const inputs = spec.keys.map((k, i) => {
      const path = paths[i];
      const raw = dictGet(model, path);
      const d = tokenDefault(path);
      const input = el("input", { type: "text", inputmode: "decimal", value: raw === undefined ? "" : showLen(typeof raw === "string" ? raw : "", spec.unit),
        placeholder: d ? showLen(d, spec.unit) : "auto", "aria-label": spec.label + (spec.names[i] ? ": " + spec.names[i] : ""), spellcheck: false });
      return { k, path, input, d };
    });
    const apply = () => {
      const vals = inputs.map(({ input }) => normLen(input.value, spec.unit));
      const bad = vals.findIndex((v) => v === null);
      inputs.forEach(({ input }, i) => input.parentNode.classList.toggle("invalid", vals[i] === null));
      let msg = bad >= 0 ? "Write a number, e.g. 9 or 9.5, or a length like 4mm." : "";
      if (!msg && spec.check) msg = spec.check(inputs.map(({ d }, i) => toPt(vals[i] === undefined ? d : vals[i])));
      warn.textContent = msg;
      warn.hidden = !msg;
      if (!msg) write(inputs.map(({ path }, i) => [path, vals[i]]));
    };
    inputs.forEach(({ input }) => input.addEventListener("input", apply));
    const row = el("div.lens.lens-" + spec.keys.length, {}, ...inputs.map(({ input }, i) => el("label.len", {},
      spec.names[i] ? el("span.len-name", { text: spec.names[i] }) : null,
      el("span.len-in", {}, input, el("span.len-unit", { text: spec.unit })))));
    if (spec.presets) {
      const now = inputs.map(({ input }) => normLen(input.value, spec.unit));
      const current = Object.keys(spec.presets).find((n) => {
        const p = spec.presets[n];
        return p ? p.every((v, i) => now[i] === v) : now.every((v) => v === undefined);
      });
      wrap.append(segmented(Object.keys(spec.presets), current || null, (name) => {
        const p = spec.presets[name];
        write(paths.map((path, i) => [path, p ? p[i] : undefined]));
        rerenderSettings();
      }, (n) => n));
      row.classList.add("after-seg");
    }
    wrap.append(row, warn);
  } else if (spec.kind === "choice") {
    const val = typeof cur === "string" && isStringLit(cur) ? fromStringLit(cur) : (def && isStringLit(def) ? fromStringLit(def) : spec.values[0]);
    const dflt = def && isStringLit(def) ? fromStringLit(def) : spec.unset || spec.values[0];
    wrap.append(segmented(spec.values, val, (v) => write([[paths[0], v === dflt ? undefined : toStringLit(v)]]),
      (v) => spec.names[spec.values.indexOf(v)]));
  } else if (spec.kind === "bool") {
    const dflt = (def || "true") === "true";
    const on = cur === undefined ? dflt : cur === "true";
    const state = el("span.state", { text: on ? "On" : "Off" });
    wrap.append(el("label.switch", {},
      el("input", { type: "checkbox", checked: on, "aria-label": spec.label,
        onchange: (e) => { state.textContent = e.target.checked ? "On" : "Off"; write([[paths[0], e.target.checked === dflt ? undefined : String(e.target.checked)]]); } }),
      el("span.track"), state));
  } else if (spec.kind === "gray") {
    const hexOf = (v) => { const m = /rgb\(\s*"(#[0-9a-fA-F]{6})"\s*\)/.exec(v || ""); return m ? m[1].toLowerCase() : null; };
    const dflt = hexOf(def) || "#6e6e6e";
    const current = cur === undefined ? dflt : hexOf(cur);
    const row = el("div.colors");
    const pick = (hex) => {
      row.querySelectorAll(".swatch").forEach((b) => b.setAttribute("aria-pressed", String(b.dataset.c === hex)));
      write([[paths[0], hex === dflt ? undefined : 'rgb("' + hex + '")']]);
    };
    [dflt, "#555555", "#888888"].forEach((c) => {
      const b = el("button.swatch", { type: "button", title: c, "aria-label": "Grey " + c, "data-c": c, "aria-pressed": String(c === current), onclick: () => pick(c) });
      b.style.background = c;
      row.append(b);
    });
    row.append(el("label.picker", { title: "Any grey" }, "+",
      el("input", { type: "color", value: current || dflt, "aria-label": "Any grey", oninput: (e) => {
        // the rules know black, grey and one accent: a colour becomes its grey
        const n = parseInt(e.target.value.slice(1), 16);
        const l = Math.round(0.299 * (n >> 16) + 0.587 * ((n >> 8) & 255) + 0.114 * (n & 255));
        const hex = "#" + l.toString(16).padStart(2, "0").repeat(3);
        e.target.value = hex;
        pick(hex);
      } })));
    wrap.append(row);
  }
  if (spec.doc) wrap.append(el("div.field-doc", {}, richText(spec.doc)));
  return wrap;
}

// ============================================================================
// Text editor
// ============================================================================

function setBody(text) {
  $("#body").value = text;
  paintHighlight();
}

function bodyChanged() {
  S.bodyDirty = true;
  paintHighlight();
  changed();
}

let paintPending = false;
function paintHighlight() {
  if (paintPending) return;
  paintPending = true;
  requestAnimationFrame(() => {
    paintPending = false;
    $("#hl").innerHTML = highlight($("#body").value, errorLines());
    syncScroll();
  });
}

function syncScroll() {
  const ta = $("#body");
  const hl = $("#hl");
  hl.scrollTop = ta.scrollTop;
  hl.scrollLeft = ta.scrollLeft;
}

function highlight(src, errLines) {
  return src.split("\n").map((line, i) => {
    const html = hlLine(line);
    return errLines.has(i) ? '<span class="err">' + (html || " ") + "</span>" : html;
  }).join("\n") + "\n";
}

function hlLine(line) {
  let m = /^(\s*)(=+)(\s.*)?$/.exec(line);
  if (m) return escHtml(m[1]) + '<span class="hm">' + m[2] + '</span><span class="h">' + hlInline(m[3] || "") + "</span>";
  m = /^(\s*)([-+]|\d+\.)(\s)/.exec(line);
  if (m) return escHtml(m[1]) + '<span class="mk">' + escHtml(m[2]) + "</span>" + m[3] + hlInline(line.slice(m[0].length));
  return hlInline(line);
}

function closeParen(s, j) {
  let depth = 0;
  for (let k = j; k < s.length; k++) {
    const c = s[k];
    if (c === '"') { k++; while (k < s.length && s[k] !== '"') k += s[k] === "\\" ? 2 : 1; continue; }
    if (c === "(") depth++;
    else if (c === ")" && --depth === 0) return k + 1;
  }
  return s.length;
}

function codeSpan(t) {
  let out = "", last = 0;
  t.replace(/"(?:[^"\\]|\\.)*"?/g, (m, i) => {
    out += escHtml(t.slice(last, i)) + '<span class="str">' + escHtml(m) + "</span>";
    last = i + m.length;
    return m;
  });
  return '<span class="code">' + out + escHtml(t.slice(last)) + "</span>";
}

function hlInline(s) {
  let out = "", i = 0;
  const wrap = (cls, text) => '<span class="' + cls + '">' + escHtml(text) + "</span>";
  while (i < s.length) {
    const c = s[i];
    if (s.startsWith("//", i) && s[i - 1] !== ":") { out += wrap("cm", s.slice(i)); break; }
    if (c === "\\" && i + 1 < s.length) { out += wrap("esc", s.slice(i, i + 2)); i += 2; continue; }
    if (c === "#" && /[A-Za-z_(]/.test(s[i + 1] || "")) {
      let j = i + 1;
      while (j < s.length && /[\w.-]/.test(s[j])) j++;
      out += wrap("fn", s.slice(i, j));
      if (s[j] === "(") { const k = closeParen(s, j); out += codeSpan(s.slice(j, k)); j = k; }
      i = j;
      continue;
    }
    if (c === "*") {
      const k = s.indexOf("*", i + 1);
      if (k > i + 1) { out += wrap("b", s.slice(i, k + 1)); i = k + 1; continue; }
    }
    if (c === "_" && !/\w/.test(s[i - 1] || "")) {
      const k = s.indexOf("_", i + 1);
      if (k > i + 1 && !/\w/.test(s[k + 1] || "")) { out += wrap("em", s.slice(i, k + 1)); i = k + 1; continue; }
    }
    if (c === "$") {
      const k = s.indexOf("$", i + 1);
      if (k > i) { out += wrap("math", s.slice(i, k + 1)); i = k + 1; continue; }
    }
    if (c === "@" && /\w/.test(s[i + 1] || "") && !/\w/.test(s[i - 1] || "")) {
      let j = i + 1;
      while (j < s.length && /[\w:.-]/.test(s[j])) j++;
      while (/[.:-]/.test(s[j - 1])) j--;   // a full stop after a reference is text
      out += wrap("ref", s.slice(i, j));
      i = j;
      continue;
    }
    out += escHtml(c);
    i++;
  }
  return out;
}

// Replace a range through the browser's editing commands, so ⌘Z undoes it.
function replaceRange(a, b, text) {
  const ta = $("#body");
  ta.focus();
  ta.setSelectionRange(a, b);
  let ok = false;
  try {
    ok = text ? document.execCommand("insertText", false, text) : (a === b || document.execCommand("delete"));
  } catch (e) { ok = false; }
  if (!ok) ta.setRangeText(text, a, b, "end");
}

const WORD = /[\p{L}\p{N}'’-]/u;

// Bold, accent, footnote …: like a word processor. A selection is wrapped
// and stays selected; with no selection the word at the cursor is wrapped
// and the cursor stays in it; on an empty spot the cursor goes between the
// markers. Pressed again on wrapped text, the markers come off.
function wrapSelection(before, after) {
  const ta = $("#body");
  const v = ta.value;
  let a = ta.selectionStart, b = ta.selectionEnd;
  const caret = a === b ? a : null;
  if (caret !== null) {
    while (a > 0 && WORD.test(v[a - 1])) a--;
    while (b < v.length && WORD.test(v[b])) b++;
  }
  const inner = v.slice(a, b);
  // already wrapped, markers outside the text: *word*
  if (v.slice(a - before.length, a) === before && v.slice(b, b + after.length) === after && (inner || caret !== null)) {
    replaceRange(a - before.length, b + after.length, inner);
    if (caret !== null) ta.setSelectionRange(caret - before.length, caret - before.length);
    else ta.setSelectionRange(a - before.length, b - before.length);
    return bodyChanged();
  }
  // already wrapped, markers inside the selection
  if (caret === null && inner.length > before.length + after.length && inner.startsWith(before) && inner.endsWith(after)) {
    const text = inner.slice(before.length, inner.length - after.length);
    replaceRange(a, b, text);
    ta.setSelectionRange(a, a + text.length);
    return bodyChanged();
  }
  replaceRange(a, b, before + inner + after);
  if (caret !== null) {
    const at = inner ? caret + before.length : a + before.length;
    ta.setSelectionRange(at, at);
  } else {
    ta.setSelectionRange(a + before.length, a + before.length + inner.length);
  }
  bodyChanged();
}

// Headings and lists: switch the line prefix on or off for every line of
// the selection; the cursor (or the selection) stays on the same text.
function prefixLines(prefix, strip) {
  const ta = $("#body");
  const v = ta.value;
  const s0 = ta.selectionStart, s1 = ta.selectionEnd;
  const a = v.lastIndexOf("\n", s0 - 1) + 1;
  let b = v.indexOf("\n", s1);
  if (b < 0) b = v.length;
  const old = v.slice(a, b).split("\n");
  // on, unless every line with text already has the prefix
  const filled = old.filter((l) => l.trim());
  const turnOn = !filled.length || !filled.every((l) => l.startsWith(prefix));
  const edits = old.map((l) => {
    const m = l.match(strip);
    const cut = m ? m[0].length : 0;
    const add = turnOn && (l.trim() || old.length === 1) ? prefix : "";
    return { cut, add, text: add + l.slice(cut) };
  });
  // where does an old position end up?
  const map = (pos) => {
    let start = a, shift = 0;
    for (const [i, e] of edits.entries()) {
      const end = start + old[i].length;
      if (pos <= end) {
        const col = pos - start;
        return pos + shift + (col <= e.cut ? e.add.length - col : e.add.length - e.cut);
      }
      shift += e.add.length - e.cut;
      start = end + 1;
    }
    return pos + shift;
  };
  const n0 = map(s0), n1 = map(s1);
  replaceRange(a, b, edits.map((e) => e.text).join("\n"));
  ta.setSelectionRange(n0, n1);
  bodyChanged();
}

function insertText(text) {
  const ta = $("#body");
  const i = text.indexOf("\u0000");
  const clean = text.replace("\u0000", "");
  const a = ta.selectionStart;
  replaceRange(a, ta.selectionEnd, clean);
  const at = i >= 0 ? a + i : a + clean.length;
  ta.setSelectionRange(at, at);
  bodyChanged();
}

// Uploads land in the document folder; Typst finds a path from the file it is written in.
const fromDoc = (name) => "../".repeat(S.doc.file.split("/").length - 1) + name;
const figure = (name) => '\n#figure(\n  image("' + fromDoc(name) + '", width: 100%),\n  caption: [\u0000],\n)\n';

const COMMANDS = {
  h1: () => prefixLines("= ", /^=+\s*/),
  h2: () => prefixLines("== ", /^=+\s*/),
  bold: () => wrapSelection("*", "*"),
  accent: () => wrapSelection("_", "_"),
  list: () => prefixLines("- ", /^[-+]\s+/),
  enum: () => prefixLines("+ ", /^[-+]\s+/),
  // A selected address becomes the link; selected text becomes the link
  // text, and the cursor waits after https:// for the address.
  link: () => {
    const ta = $("#body");
    const v = ta.value;
    let a = ta.selectionStart, b = ta.selectionEnd;
    if (a === b) {   // the word at the cursor becomes the link text
      while (a > 0 && WORD.test(v[a - 1])) a--;
      while (b < v.length && WORD.test(v[b])) b++;
    }
    const sel = v.slice(a, b);
    if (/^https?:\/\/\S+$/.test(sel)) {
      replaceRange(a, b, '#link("' + sel + '")');
      const at = a + sel.length + 9;
      ta.setSelectionRange(at, at);
    } else {
      replaceRange(a, b, '#link("https://")[' + sel + "]");
      ta.setSelectionRange(a + 15, a + 15);
    }
    bodyChanged();
  },
  // The footnote goes at the cursor (after a selection), the cursor inside it.
  footnote: () => {
    const ta = $("#body");
    const b = ta.selectionEnd;
    ta.setSelectionRange(b, b);
    insertText("#footnote[\u0000]");
  },
  pagebreak: () => insertText("\n#pagebreak()\n"),
  image: () => pickFile((name) => insertText(figure(name))),
};

const hasFiles = (e) => e.dataTransfer && Array.from(e.dataTransfer.types || []).includes("Files");

async function upload(file, name) {
  setStatus("Adding " + (name || file.name) + "…", "busy");
  try {
    const r = await api("/api/upload?name=" + encodeURIComponent(name || file.name), { body: file });
    toast("Added " + r.name + " to the document folder");
    setStatus("Saved");
    return r.name;
  } catch (e) {
    setStatus("Could not add the file — " + e.message, "error");
    return null;
  }
}

function pickFile(done) {
  const input = $("#file-input");
  input.value = "";
  input.onchange = async () => {
    const f = input.files[0];
    if (!f) return;
    const name = await upload(f);
    if (name) done(name);
  };
  input.click();
}

// ---- insert menu -----------------------------------------------------------

function renderBlocks() {
  const q = $("#blocks-filter").value.trim().toLowerCase();
  // names that start with the query first, then names containing it, then descriptions
  const rank = (b) => (b.name.startsWith(q) ? 0 : b.name.includes(q) ? 1 : (b.summary || "").toLowerCase().includes(q) ? 2 : 3);
  // blocks of one kind of document (slides, exercises, margin notes) only there
  const here = (b) => !b.templates || b.templates.includes(S.doc && S.doc.template);
  const list = S.lib.blocks.filter((b) => here(b) && (!q || rank(b) < 3)).sort((a, b) => (q ? rank(a) - rank(b) : 0));
  const box = $("#blocks-list");
  box.replaceChildren(...list.map((b, i) => el("button" + (i === 0 ? ".active" : ""), {
    type: "button", role: "menuitem",
    onclick: () => { closeMenu(); insertText(b.snippet); },
  }, el("div.sig", { text: b.name }), b.summary ? el("div.desc", { text: b.summary }) : null,
    el("div.ex", { text: b.snippet }))));  // what goes into the text
  if (!list.length) box.append(el("div.none", { text: "No block matches “" + q + "”." }));
}
function openMenu() {
  $("#blocks").hidden = false;
  $("#blocks-btn").setAttribute("aria-expanded", "true");
  $("#blocks-filter").value = "";
  renderBlocks();
  $("#blocks-filter").focus();
}
function closeMenu() {
  $("#blocks").hidden = true;
  $("#blocks-btn").setAttribute("aria-expanded", "false");
}
function moveActive(dir) {
  const items = Array.from(document.querySelectorAll("#blocks-list button"));
  if (!items.length) return;
  let i = items.findIndex((b) => b.classList.contains("active"));
  items.forEach((b) => b.classList.remove("active"));
  i = (i + dir + items.length) % items.length;
  items[i].classList.add("active");
  items[i].scrollIntoView({ block: "nearest" });
}

// ============================================================================
// CV data
// ============================================================================

const KEY_LABELS = {
  name: "Name", role: "Role", photo: "Photo", contact: "Contact", profile: "Profile", "profile-title": "Profile heading",
  sections: "Sections", sidebar: "Sidebar", title: "Title", text: "Text", entries: "Entries", date: "Date", label: "Label",
  org: "Organisation", location: "Location", bullets: "Bullet points", tags: "Tags", level: "Level",
};
const keyLabel = (k) => KEY_LABELS[k] || String(k);
const ENTRY_ORDER = ["date", "label", "title", "org", "location", "level", "text", "bullets", "tags"];

function dataChanged() {
  S.dataDirty = true;
  if (S.doc.template === "cv" || S.doc.template === "dossier") updateIdentity();
  changed();
}

function renderData() {
  const d = S.doc && S.doc.data;
  $("#tab-data").hidden = !d;
  if (!d) return;
  const box = $("#data");
  if (d.error) {
    box.replaceChildren(el("p.error-text", { text: d.file + " cannot be read: " + d.error }),
      el("p.muted", { text: "Choose " + d.file + " in the file menu at the top and fix it there." }));
    return;
  }
  const v = d.value;
  const rerender = () => {
    const scroll = $("#panel-data").scrollTop;
    renderData();
    $("#panel-data").scrollTop = scroll;
  };
  const parts = [el("p.data-note", { text: "Content of " + d.file + "." + (d.comments ? " Saving here rewrites the file without its # comments." : "") })];
  const docs = Object.fromEntries(S.lib.yaml.top);

  // the person: plain fields first
  for (const k of Object.keys(v)) {
    if (v[k] !== null && typeof v[k] === "object") continue;
    parts.push(kvRow(v, k, rerender, { long: k === "profile", photo: k === "photo", doc: docs[k] }));
  }
  parts.push(addFieldRow(v, Object.keys(docs).filter((k) => !(k in v)), rerender, (k) =>
    (k === "sections" || k === "sidebar" ? [{ title: "", entries: [] }] : k === "contact" ? { Email: "" } : "")));

  for (const k of Object.keys(v)) {
    const val = v[k];
    if (val === null || typeof val !== "object") continue;
    if (k === "contact" && !Array.isArray(val)) parts.push(contactBlock(v, val, rerender));
    else if ((k === "sections" || k === "sidebar") && Array.isArray(val)) parts.push(sectionsBlock(v, k, val, rerender));
    else parts.push(genericBlock(v, k, val, rerender));
  }
  box.replaceChildren(...parts.filter(Boolean));
  requestAnimationFrame(() => box.querySelectorAll("textarea").forEach(autoGrow));
}

function scalarInput(obj, key, opts = {}) {
  const v = obj[key];
  const str = v === null || v === undefined ? "" : String(v);
  const long = opts.long || str.includes("\n") || str.length > 64;
  const attrs = {
    value: str, placeholder: opts.placeholder || "", "aria-label": opts.aria || keyLabel(key),
    oninput: (e) => {
      const t = e.target.value;
      obj[key] = typeof v === "number" && t.trim() !== "" && !isNaN(Number(t)) ? Number(t) : t;
      if (long) autoGrow(e.target);
      if (opts.onInput) opts.onInput();
      dataChanged();
    },
    onkeydown: opts.onKeyDown,
  };
  return long ? el("textarea", Object.assign(attrs, { rows: 1 })) : el("input.input", Object.assign(attrs, { type: "text" }));
}

const delBtn = (title, onclick) => el("button.del", { type: "button", title, "aria-label": title, text: "×", onclick });

function kvRow(obj, key, rerender, opts = {}) {
  let input = scalarInput(obj, key, opts);
  if (opts.photo) {
    input = el("div.photo-row", {}, input,
      el("button.btn.quiet", { type: "button", text: "Choose…", onclick: () => pickFile((n) => { obj[key] = n; dataChanged(); rerender(); }) }));
  }
  return el("div.kv", {}, el("div.k", {}, keyLabel(key), opts.doc ? el("span.k-doc", { text: opts.doc }) : null), input,
    delBtn("Remove " + keyLabel(key), () => { delete obj[key]; dataChanged(); rerender(); }));
}

// "+ Add a field" with the known names, and "Other…" for a name of your own.
function addFieldRow(obj, suggestions, rerender, initial, allowOther = true) {
  if (!suggestions.length && !allowOther) return null;
  const name = el("input.input", { type: "text", placeholder: "Name of the field", hidden: true, "aria-label": "Name of the new field" });
  const add = (k) => {
    k = (k || "").trim();
    if (!k || k in obj) return false;
    obj[k] = initial(k);
    dataChanged();
    rerender();
    return true;
  };
  const sel = el("select", { "aria-label": "Add a field" },
    el("option", { value: "", text: "+ Add a field" }),
    ...suggestions.map((k) => el("option", { value: k, text: keyLabel(k) })),
    allowOther ? el("option", { value: "\u0000", text: "Other…" }) : null);
  sel.addEventListener("change", () => {
    if (sel.value === "\u0000") { sel.value = ""; name.hidden = false; name.focus(); return; }
    if (!add(sel.value)) sel.value = "";
  });
  name.addEventListener("keydown", (e) => {
    if (e.key === "Enter") { e.preventDefault(); add(name.value); }
    else if (e.key === "Escape") { name.value = ""; name.hidden = true; }
  });
  name.addEventListener("blur", () => { if (!add(name.value)) { name.value = ""; name.hidden = true; } });
  return el("div.add-row.add-field", {}, sel, name);
}

function blockHead(title, note, obj, key, rerender) {
  return el("div.dsec-head", {}, el("h3", { text: title }), note ? el("span.muted", { text: note }) : null, el("span.grow"),
    obj ? delBtn("Remove " + title, () => { delete obj[key]; dataChanged(); rerender(); }) : null);
}

function contactBlock(root, contact, rerender) {
  const box = el("div.dsec", {}, blockHead("Contact", "E-mail addresses and web links become clickable", root, "contact", rerender));
  for (const k of Object.keys(contact)) box.append(kvRow(contact, k, rerender));
  box.append(addFieldRow(contact, S.lib.yaml.contact.filter((k) => !(k in contact)), rerender, () => ""));
  return box;
}

function sectionsBlock(root, key, list, rerender) {
  const title = key === "sidebar" ? "Sidebar" : "Sections";
  const note = key === "sidebar" ? "Narrow column next to the main part" : "Experience, education, skills …";
  const box = el("div.dsec", {}, blockHead(title, note, root, key, rerender));
  list.forEach((sec, i) => box.append(sectionCard(list, sec, i, rerender)));
  box.append(el("div.add-row", {}, el("button.add-btn", { type: "button", text: "+ Section", onclick: () => {
    list.push({ title: "", entries: [] });
    dataChanged();
    rerender();
    focusLast(".section-card .kv input");
  } })));
  return box;
}

function moveTools(list, i, rerender, what) {
  return el("div.card-tools", {},
    el("button.icon", { type: "button", text: "↑", title: "Move up", "aria-label": "Move " + what + " up", disabled: i === 0,
      onclick: () => { [list[i - 1], list[i]] = [list[i], list[i - 1]]; dataChanged(); rerender(); } }),
    el("button.icon", { type: "button", text: "↓", title: "Move down", "aria-label": "Move " + what + " down", disabled: i === list.length - 1,
      onclick: () => { [list[i + 1], list[i]] = [list[i], list[i + 1]]; dataChanged(); rerender(); } }),
    delBtn("Remove this " + what, () => { list.splice(i, 1); dataChanged(); rerender(); }));
}

function sectionCard(list, sec, i, rerender) {
  if (!sec || typeof sec !== "object" || Array.isArray(sec)) return genericBlock(list, i, sec, rerender);
  const open = !S.closedSections.has(sec);
  const entries = Array.isArray(sec.entries) ? sec.entries : null;
  const name = el("span.what", { text: sec.title || "Untitled section" });
  const count = el("span.muted", { text: entries ? entries.length + (entries.length === 1 ? " entry" : " entries") : "" });
  const card = el("div.card.section-card" + (open ? ".open" : ""));
  const toggle = el("button.card-toggle", { type: "button", "aria-expanded": String(open), onclick: () => {
    if (S.closedSections.has(sec)) S.closedSections.delete(sec); else S.closedSections.add(sec);
    rerender();
  } }, name, count);
  card.append(el("div.card-head", {}, toggle, moveTools(list, i, rerender, "section")));
  if (!open) return card;
  const body = el("div.card-body");
  const docs = Object.fromEntries(S.lib.yaml.section);
  for (const k of Object.keys(sec)) {
    if (k === "entries" && entries) continue;
    if (sec[k] !== null && typeof sec[k] === "object") { body.append(genericBlock(sec, k, sec[k], rerender)); continue; }
    body.append(kvRow(sec, k, rerender, { long: k === "text", onInput: k === "title" ? () => { name.textContent = sec.title || "Untitled section"; } : null }));
  }
  if (entries) {
    const listBox = el("div.cards-list");
    entries.forEach((en, j) => listBox.append(entryCard(entries, en, j, rerender)));
    body.append(listBox);
  }
  body.append(el("div.add-row", {},
    el("button.add-btn", { type: "button", text: "+ Entry", onclick: () => {
      if (!Array.isArray(sec.entries)) sec.entries = [];
      const en = { date: "", title: "", org: "", text: "" };
      sec.entries.push(en);
      S.openEntries.add(en);
      dataChanged();
      rerender();
      focusLast(".card.open .card-body .kv input");
    } }),
    addFieldRow(sec, Object.keys(docs).filter((k) => !(k in sec)), rerender, (k) => (k === "entries" ? [] : ""), false)));
  card.append(body);
  return card;
}

function entrySummary(en) {
  const what = el("span.what");
  if (en.title) what.append(el("b", { text: en.title }), [en.org, en.location].filter(Boolean).length ? el("span", { text: " · " + [en.org, en.location].filter(Boolean).join(", ") }) : "");
  else if (en.text) what.append(String(en.text).slice(0, 90));
  else if (Array.isArray(en.bullets) && en.bullets.length && en.bullets[0]) what.append(String(en.bullets[0]));
  else what.append(el("span.empty", { text: "Empty entry" }));
  return [el("span.when", { text: en.date || en.label || "" }), what];
}

function entryCard(list, en, i, rerender) {
  if (!en || typeof en !== "object" || Array.isArray(en)) return genericBlock(list, i, en, rerender);
  const open = S.openEntries.has(en);
  const card = el("div.card" + (open ? ".open" : ""));
  const toggle = el("button.card-toggle", { type: "button", "aria-expanded": String(open), onclick: () => {
    if (S.openEntries.has(en)) S.openEntries.delete(en); else S.openEntries.add(en);
    rerender();
  } }, ...entrySummary(en));
  card.append(el("div.card-head", {}, toggle, moveTools(list, i, rerender, "entry")));
  if (!open) return card;
  const body = el("div.card-body");
  const refresh = () => toggle.replaceChildren(...entrySummary(en));
  const rank = (k) => { const r = ENTRY_ORDER.indexOf(k); return r < 0 ? 99 : r; };
  for (const k of Object.keys(en).sort((a, b) => rank(a) - rank(b))) {
    if (k === "bullets" && Array.isArray(en[k])) body.append(bulletsRow(en, rerender, refresh));
    else if (k === "tags" && Array.isArray(en[k])) body.append(tagsRow(en, rerender));
    else if (k === "level") body.append(levelRow(en, rerender, refresh));
    else if (en[k] !== null && typeof en[k] === "object") body.append(genericBlock(en, k, en[k], rerender));
    else body.append(kvRow(en, k, rerender, { long: k === "text", onInput: refresh }));
  }
  const missing = ENTRY_ORDER.filter((k) => !(k in en) && !(k === "label" && "date" in en) && !(k === "date" && "label" in en));
  body.append(addFieldRow(en, missing, rerender, (k) => (k === "bullets" ? [""] : k === "tags" ? [] : k === "level" ? 3 : ""), false));
  card.append(body);
  return card;
}

// A skill level: five buttons that write a whole number, as the CV wants it.
function levelRow(en, rerender, refresh) {
  const seg = segmented(["1", "2", "3", "4", "5"], String(en.level), (v) => { en.level = Number(v); refresh(); dataChanged(); }, (v) => v);
  return el("div.kv", {}, el("div.k", {}, "Level", el("span.k-doc", { text: "1 to 5; shown as squares with skills-style \"squares\"" })), seg,
    delBtn("Remove the level", () => { delete en.level; dataChanged(); rerender(); }));
}

function bulletsRow(en, rerender, refresh) {
  const list = en.bullets;
  const box = el("div.bullets");
  const draw = (focusIndex) => {
    box.replaceChildren(...list.map((b, i) => el("div.bullet", {},
      scalarInput(list, i, {
        placeholder: "A result or a responsibility", aria: "Bullet point " + (i + 1), long: true,
        onInput: refresh,
        onKeyDown: (e) => {
          if (e.key === "Enter") { e.preventDefault(); list.splice(i + 1, 0, ""); dataChanged(); draw(i + 1); }
          else if (e.key === "Backspace" && e.target.value === "" && list.length > 1) { e.preventDefault(); list.splice(i, 1); dataChanged(); draw(Math.max(0, i - 1)); }
        },
      }),
      delBtn("Remove this point", () => { list.splice(i, 1); dataChanged(); draw(); refresh(); }))));
    box.append(el("div", {}, el("button.add-btn", { type: "button", text: "+ Point", onclick: () => { list.push(""); dataChanged(); draw(list.length - 1); } })));
    requestAnimationFrame(() => box.querySelectorAll("textarea").forEach(autoGrow));
    if (focusIndex !== undefined) { const ins = box.querySelectorAll("textarea"); if (ins[focusIndex]) ins[focusIndex].focus(); }
  };
  draw();
  return el("div.kv", {}, el("div.k", {}, "Bullet points", el("span.k-doc", { text: "Enter adds a point" })), box,
    delBtn("Remove the bullet points", () => { delete en.bullets; dataChanged(); rerender(); }));
}

function tagsRow(en, rerender) {
  const input = el("input.input", { type: "text", value: en.tags.join(", "), placeholder: "Separate with commas", "aria-label": "Tags",
    oninput: (e) => { en.tags = e.target.value.split(",").map((s) => s.trim()).filter(Boolean); dataChanged(); } });
  return el("div.kv", {}, el("div.k", { text: "Tags" }), input, delBtn("Remove the tags", () => { delete en.tags; dataChanged(); rerender(); }));
}

// Anything else: a plain nested editor.
function genericBlock(parent, key, val, rerender) {
  const title = typeof key === "number" ? "Item " + (key + 1) : keyLabel(key);
  const box = el("div.dsec", {}, blockHead(title, null, Array.isArray(parent) ? null : parent, key, rerender));
  if (Array.isArray(val)) {
    val.forEach((item, i) => {
      if (item !== null && typeof item === "object") box.append(genericBlock(val, i, item, rerender));
      else box.append(el("div.kv", {}, el("div.k", { text: String(i + 1) }), scalarInput(val, i, { aria: title + " " + (i + 1) }),
        delBtn("Remove", () => { val.splice(i, 1); dataChanged(); rerender(); })));
    });
    box.append(el("div.add-row", {}, el("button.add-btn", { type: "button", text: "+ Item", onclick: () => {
      const first = val[0];
      val.push(first && typeof first === "object" && !Array.isArray(first) ? Object.fromEntries(Object.keys(first).map((k) => [k, ""])) : "");
      dataChanged();
      rerender();
    } })));
  } else if (val && typeof val === "object") {
    for (const k of Object.keys(val)) {
      if (val[k] !== null && typeof val[k] === "object") box.append(genericBlock(val, k, val[k], rerender));
      else box.append(kvRow(val, k, rerender));
    }
    box.append(addFieldRow(val, [], rerender, () => ""));
  } else {
    box.append(el("div.kv", {}, el("div.k", { text: "Value" }), scalarInput(parent, key)));
  }
  return box;
}

function focusLast(selector) {
  requestAnimationFrame(() => {
    const all = document.querySelectorAll("#data " + selector);
    if (all.length) all[all.length - 1].focus();
  });
}

// ============================================================================
// Layout: panes, tabs, narrow views
// ============================================================================

function currentTab() {
  const t = document.querySelector(".tab.on");
  return t ? t.dataset.tab : "text";
}

function selectTab(name) {
  if (name === "data" && $("#tab-data").hidden) name = "text";
  document.querySelectorAll(".tab").forEach((t) => {
    t.classList.toggle("on", t.dataset.tab === name);
    t.setAttribute("aria-selected", String(t.dataset.tab === name));
  });
  $("#panel-text").hidden = name !== "text";
  $("#panel-data").hidden = name !== "data";
  $("#tab-hint").textContent = name === "text" ? "⌘B bold · ⌘I accent · ⌘K link" : "";
  if (name === "text") paintHighlight();
}

function setView(view) {
  $("#app").dataset.view = view;
  document.querySelectorAll(".views button").forEach((b) => b.classList.toggle("on", b.dataset.view === view));
  if (view === "preview") requestAnimationFrame(updatePageInfo);
}

function initLayout() {
  const root = document.documentElement.style;
  const w = store.get("widths", null);
  if (w) { root.setProperty("--w-settings", w.settings + "px"); root.setProperty("--w-preview", w.preview + "px"); }
  const app = $("#app");
  const remember = () => {
    const cs = getComputedStyle(app).gridTemplateColumns.split(" ").map(parseFloat);
    store.set("widths", { settings: cs[0], preview: cs[4] });
  };
  document.querySelectorAll(".divider").forEach((d) => {
    const apply = (clientX) => {
      const r = app.getBoundingClientRect();
      if (d.dataset.left === "settings") root.setProperty("--w-settings", Math.max(220, Math.min(560, clientX - r.left)) + "px");
      else root.setProperty("--w-preview", Math.max(280, Math.min(r.width - 560, r.right - clientX)) + "px");
    };
    d.addEventListener("pointerdown", (e) => {
      e.preventDefault();
      d.setPointerCapture(e.pointerId);
      d.classList.add("drag");
      document.body.classList.add("resizing");
      const move = (ev) => apply(ev.clientX);
      d.addEventListener("pointermove", move);
      d.addEventListener("pointerup", () => {
        d.removeEventListener("pointermove", move);
        d.classList.remove("drag");
        document.body.classList.remove("resizing");
        remember();
        updatePageInfo();
      }, { once: true });
    });
    d.addEventListener("dblclick", () => {
      root.removeProperty("--w-settings");
      root.removeProperty("--w-preview");
      store.set("widths", null);
    });
    d.addEventListener("keydown", (e) => {
      if (e.key !== "ArrowLeft" && e.key !== "ArrowRight") return;
      e.preventDefault();
      const r = d.getBoundingClientRect();
      apply(r.left + (e.key === "ArrowLeft" ? -24 : 24));
      remember();
    });
  });
  applyZoom();
  $("#grid-toggle").setAttribute("aria-pressed", String(S.grid));
}

// ============================================================================
// New document
// ============================================================================

function showNew() {
  $("#new").hidden = false;
  const empty = S.state.empty;
  const where = S.state.dir.replace(S.state.home, "~");
  $("#folder-row").hidden = empty;
  $("#new-where").textContent = empty
    ? "It goes into " + where + "."
    : "This folder already has files, so the document gets its own folder inside " + where + ".";
  $("#cards").replaceChildren(...S.lib.scaffolds.map((s) => el("button.tcard", { type: "button", onclick: () => createDoc(s.name) },
    el("div.thumb", {}, s.image ? el("img", { src: "/shots/" + s.image, alt: "", loading: "lazy" }) : null),
    el("div.tname", { text: NICE_TEMPLATES[s.name] || s.name }),
    el("div.tdesc", { text: s.summary.charAt(0).toUpperCase() + s.summary.slice(1) }))));
  if (!empty) requestAnimationFrame(() => $("#folder").focus());
}

async function createDoc(name) {
  const err = $("#new-error");
  err.hidden = true;
  const folder = S.state.empty ? "" : ($("#folder").value.trim() || name);
  try {
    await api("/api/new", { json: { template: name, folder } });
    await loadState();
    if (S.grid) await setGrid(true, true);
    toast("Created " + (NICE_TEMPLATES[name] || name));
  } catch (e) {
    err.textContent = e.message;
    err.hidden = false;
  }
}

// ============================================================================
// Wiring
// ============================================================================

document.addEventListener("DOMContentLoaded", () => {
  const ta = $("#body");
  ta.addEventListener("input", bodyChanged);
  ta.addEventListener("scroll", syncScroll);
  ta.addEventListener("keydown", (e) => {
    const mod = e.metaKey || e.ctrlKey;
    const k = e.key.toLowerCase();
    if (e.key === "Tab" && !mod && !e.shiftKey) { e.preventDefault(); insertText("  "); }
    else if (mod && k === "b") { e.preventDefault(); COMMANDS.bold(); }
    else if (mod && k === "i") { e.preventDefault(); COMMANDS.accent(); }
    else if (mod && k === "k") { e.preventDefault(); COMMANDS.link(); }
  });
  ta.addEventListener("paste", async (e) => {
    const f = Array.from(e.clipboardData.files || []).find((x) => x.type.startsWith("image/"));
    if (!f) return;
    e.preventDefault();
    const ext = (f.type.split("/")[1] || "png").replace("jpeg", "jpg").replace("svg+xml", "svg");
    const name = await upload(f, "pasted-" + new Date().toISOString().slice(0, 19).replace(/[-:T]/g, "") + "." + ext);
    if (name) insertText(figure(name));
  });
  const editor = $("#editor");
  editor.addEventListener("dragover", (e) => { if (hasFiles(e)) { e.preventDefault(); $("#drop-hint").hidden = false; } });
  editor.addEventListener("dragleave", (e) => { if (!editor.contains(e.relatedTarget)) $("#drop-hint").hidden = true; });
  editor.addEventListener("drop", async (e) => {
    $("#drop-hint").hidden = true;
    if (!hasFiles(e)) return;
    e.preventDefault();
    for (const f of Array.from(e.dataTransfer.files)) {
      const name = await upload(f);
      if (name) insertText(/\.(png|jpe?g|gif|svg|webp)$/i.test(name) ? figure(name) : '"' + fromDoc(name) + '"');
    }
  });

  document.addEventListener("keydown", (e) => {
    if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === "s") { e.preventDefault(); save(); }
    if (e.key === "Escape" && !$("#blocks").hidden) { closeMenu(); $("#blocks-btn").focus(); }
  });
  document.querySelectorAll(".toolbar [data-cmd]").forEach((b) => b.addEventListener("click", () => COMMANDS[b.dataset.cmd]()));
  $("#blocks-btn").addEventListener("click", (e) => { e.stopPropagation(); if ($("#blocks").hidden) openMenu(); else closeMenu(); });
  $("#blocks-filter").addEventListener("input", renderBlocks);
  $("#blocks-filter").addEventListener("keydown", (e) => {
    if (e.key === "ArrowDown") { e.preventDefault(); moveActive(1); }
    else if (e.key === "ArrowUp") { e.preventDefault(); moveActive(-1); }
    else if (e.key === "Enter") { e.preventDefault(); const a = $("#blocks-list button.active"); if (a) a.click(); }
  });
  document.addEventListener("click", (e) => { if (!e.target.closest(".menu-wrap")) closeMenu(); });
  document.querySelectorAll(".tab").forEach((t) => t.addEventListener("click", () => selectTab(t.dataset.tab)));
  document.querySelectorAll(".views button").forEach((b) => b.addEventListener("click", () => setView(b.dataset.view)));
  $("#filter").addEventListener("input", renderSettings);
  $("#zoom-in").addEventListener("click", () => zoomStep(1));
  $("#zoom-out").addEventListener("click", () => zoomStep(-1));
  $("#zoom-label").addEventListener("click", () => { S.zoom = "fit"; store.set("zoom", "fit"); applyZoom(); });
  $("#page-prev").addEventListener("click", () => goPage(-1));
  $("#page-next").addEventListener("click", () => goPage(1));
  $("#pages-wrap").addEventListener("scroll", () => requestAnimationFrame(updatePageInfo));
  $("#grid-toggle").addEventListener("click", () => setGrid(!S.grid));
  $("#status").addEventListener("click", () => {
    const first = S.build && (S.build.errors || []).find((e) => e.kind === "error");
    if ($("#status").classList.contains("is-error") && first) gotoError(first);
  });
  $("#file").addEventListener("change", async (e) => {
    if (await flush()) await openFile(e.target.value);
    else e.target.value = S.doc.file;  // the change here is not saved yet: stay on this file
  });
  $("#open-pdf").addEventListener("click", async () => {
    if (!(await flush())) return;  // the PDF would not show the last change
    try { const r = await api("/api/open", { json: {} }); toast("Opened " + r.pdf); } catch (err) { setStatus(err.message, "error"); }
  });
  window.addEventListener("resize", () => requestAnimationFrame(updatePageInfo));
  boot().catch((e) => setStatus("Cannot reach swiss ui — is it still running? (" + e.message + ")", "error"));
});
