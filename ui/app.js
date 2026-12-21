// swiss ui — browser side. Plain JavaScript, no dependencies.
//
// The server owns the files: this page sends changed settings (as Typst
// expressions), the text after the #show line, or the CV data, and gets
// back the build result. Pages are SVGs rendered by Typst.
"use strict";

const TOKEN = document.querySelector('meta[name="swiss-token"]').content;
const $ = (sel) => document.querySelector(sel);

const S = {
  lib: null,          // library description (templates, params, blocks)
  state: null,        // folder, files
  doc: null,          // current file model from the server
  args: {},           // setting name -> Typst expression (what the file has now, plus edits)
  dirtyArgs: new Set(),
  bodyDirty: false,
  dataDirty: false,
  saving: false,
  again: false,
  conflict: false,
  shownVersion: -1,
  pagesVersion: -1,
  pageUrls: [],
  saveTimer: null,
};

// ---- helpers ------------------------------------------------------------------

async function api(path, opts = {}) {
  const init = { method: opts.method || "GET", headers: { "X-Swiss-Token": TOKEN } };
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
    else if (k in e && k !== "list" && k !== "type") e[k] = v;
    else e.setAttribute(k, v === true ? "" : v);
  }
  for (const c of children.flat()) {
    if (c === null || c === undefined || c === false) continue;
    e.append(c instanceof Node ? c : document.createTextNode(String(c)));
  }
  return e;
}

// Typst string literal <-> plain text
function isStringLit(expr) {
  return typeof expr === "string" && /^"(?:[^"\\]|\\.)*"$/s.test(expr.trim());
}
function fromStringLit(expr) {
  const s = expr.trim().slice(1, -1);
  return s.replace(/\\(u\{[0-9a-fA-F]+\}|.)/gs, (_, c) => {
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
function pretty(value) {
  return isStringLit(value) ? fromStringLit(value) : value;
}

function setStatus(text, kind = "") {
  const s = $("#status");
  s.textContent = text;
  s.className = "status " + kind;
}

function showBanner(text, actions = []) {
  const b = $("#banner");
  b.replaceChildren(el("span", { text }), ...actions);
  b.hidden = false;
}
function hideBanner() { $("#banner").hidden = true; }

const isDirty = () => S.dirtyArgs.size > 0 || S.bodyDirty || S.dataDirty;

// ---- loading ------------------------------------------------------------------------

async function boot() {
  S.lib = await api("/api/library");
  await loadState();
  setInterval(poll, 1500);
  window.addEventListener("beforeunload", (e) => {
    if (isDirty() || S.saving) { e.preventDefault(); e.returnValue = ""; }
  });
}

async function loadState(file) {
  S.state = await api("/api/state");
  if (!S.state.main) return showNew();
  $("#new").hidden = true;
  const files = $("#file");
  files.replaceChildren(...S.state.files.map((f) =>
    el("option", { value: f, text: f === S.state.main ? f + "  (main)" : f })));
  await openFile(file || S.state.main);
  await refreshBuild(true);
}

async function openFile(file) {
  S.doc = await api("/api/doc?file=" + encodeURIComponent(file));
  S.args = Object.assign({}, S.doc.args || {});
  S.dirtyArgs.clear();
  S.bodyDirty = false;
  S.dataDirty = false;
  S.conflict = false;
  hideBanner();
  $("#file").value = S.doc.file;
  const tpl = S.doc.template;
  $("#template").replaceChildren(
    tpl ? el("span", {}, "Template ", el("b", { text: tpl }), " · ", S.lib.templates[tpl].summary)
      : el("span", { text: S.doc.main ? "No template line in this file" : "Part of the document" }));
  $("#body").value = S.doc.body;
  renderSettings();
  renderData();
  selectTab(S.doc.data && !S.doc.data.error && S.doc.template === "cv" ? "data" : "text");
}

// ---- saving ---------------------------------------------------------------------------

function changed() {
  if (S.conflict) return;
  setStatus("Editing…");
  clearTimeout(S.saveTimer);
  S.saveTimer = setTimeout(save, 600);
}

async function save() {
  clearTimeout(S.saveTimer);
  if (S.saving) { S.again = true; return; }
  if (!isDirty() || S.conflict) return;
  S.saving = true;
  setStatus("Saving…", "busy");
  try {
    if (S.dataDirty) {
      S.dataDirty = false;
      const d = S.doc.data;
      const r = await api("/api/data", { json: { file: d.file, mtime: d.mtime, value: d.value } });
      d.mtime = r.mtime;
      showBuild(r.build);
    }
    if (S.dirtyArgs.size || S.bodyDirty) {
      const args = {};
      for (const n of S.dirtyArgs) args[n] = S.args[n] === undefined ? null : S.args[n];
      const body = S.bodyDirty ? $("#body").value : null;
      S.dirtyArgs.clear();
      S.bodyDirty = false;
      const r = await api("/api/save", { json: { file: S.doc.file, mtime: S.doc.mtime, args, body } });
      S.doc.mtime = r.mtime;
      if (body !== null) S.doc.body = body;
      // keep local edits made meanwhile, take the rest from the file
      for (const [k, v] of Object.entries(r.args || {})) if (!S.dirtyArgs.has(k)) S.args[k] = v;
      showBuild(r.build);
    }
  } catch (e) {
    if (e.status === 409) {
      S.conflict = true;
      showBanner("This file was changed in another program. Reload to see that version; your last edits here are not saved.",
        [el("button.button", { type: "button", text: "Reload", onclick: () => openFile(S.doc.file).then(() => refreshBuild(true)) })]);
      setStatus("Not saved", "error");
    } else {
      setStatus("Not saved: " + e.message, "error");
    }
  } finally {
    S.saving = false;
    if (S.again || isDirty()) { S.again = false; if (!S.conflict) S.saveTimer = setTimeout(save, 100); }
  }
}

async function poll() {
  if (!S.doc || S.saving || document.hidden) return;
  try {
    const mt = await api("/api/mtimes");
    if (!S.conflict && S.doc.file in mt && mt[S.doc.file] !== S.doc.mtime) {
      if (isDirty()) {
        S.conflict = true;
        showBanner("This file was changed in another program.",
          [el("button.button", { type: "button", text: "Reload", onclick: () => openFile(S.doc.file) })]);
      } else {
        const keepTab = currentTab();
        await openFile(S.doc.file);
        selectTab(keepTab);
      }
    }
    if (!S.dataDirty && S.doc.data && S.doc.data.file in mt && mt[S.doc.data.file] !== S.doc.data.mtime && !isDirty()) {
      const keepTab = currentTab();
      await openFile(S.doc.file);
      selectTab(keepTab);
    }
    const files = Object.keys(mt);
    if (files.join("|") !== S.state.files.join("|")) {
      S.state.files = files;
      $("#file").replaceChildren(...files.map((f) =>
        el("option", { value: f, text: f === S.state.main ? f + "  (main)" : f })));
      $("#file").value = S.doc.file;
    }
    await refreshBuild(false);
  } catch (e) { /* server gone or busy: try again next time */ }
}

async function refreshBuild(force) {
  const b = await api("/api/build" + (force ? "?force=1" : ""));
  showBuild(b);
}

function showBuild(b) {
  if (!b || b.version === S.shownVersion) return;
  S.shownVersion = b.version;
  const errs = (b.errors || []).filter((e) => e.kind === "error");
  if (b.state === "ok") setStatus("Saved · built in " + b.seconds.toFixed(1) + " s");
  else if (b.state === "error") setStatus(errs.length === 1 ? "1 error" : errs.length + " errors", "error");
  renderErrors(b.errors || []);
  $("#pages").classList.toggle("stale", b.state === "error");
  if (b.pages_version != null && b.pages_version !== S.pagesVersion) loadPages(b.pages_version, b.pages);
}

// ---- preview ----------------------------------------------------------------------------

async function loadPages(version, count) {
  S.pagesVersion = version;
  const urls = await Promise.all(Array.from({ length: count }, (_, i) =>
    // the token makes the URL unique per server, so no browser cache can mix up servers
    api("/api/page?v=" + version + "&n=" + (i + 1) + "&s=" + TOKEN.slice(0, 8), { raw: true })
      .then((r) => (r.ok ? r.blob() : null))
      .then((b) => (b ? URL.createObjectURL(b) : null))));
  if (version !== S.pagesVersion) { urls.forEach((u) => u && URL.revokeObjectURL(u)); return; }
  const box = $("#pages");
  if (!count) box.replaceChildren(el("p.placeholder", { text: "No pages yet." }));
  const imgs = Array.from(box.querySelectorAll("img.page"));
  if (box.querySelector(".placeholder")) box.replaceChildren();
  urls.forEach((u, i) => {
    let img = imgs[i];
    if (!img) { img = el("img.page", { alt: "Page " + (i + 1) }); box.append(img); }
    img.onload = () => applyZoom(img);
    img.src = u || "";
  });
  imgs.slice(count).forEach((img) => img.remove());
  S.pageUrls.forEach((u) => u && URL.revokeObjectURL(u));
  S.pageUrls = urls;
  $("#pages-info").textContent = count === 1 ? "1 page" : count + " pages";
}

function applyZoom(img) {
  const z = $("#zoom").value;
  $("#pages").classList.toggle("fit", z === "fit");
  const imgs = img ? [img] : document.querySelectorAll("img.page");
  imgs.forEach((i) => { i.style.width = z === "fit" ? "" : (i.naturalWidth * parseFloat(z)) + "px"; });
}

// ---- errors ---------------------------------------------------------------------------------

function renderErrors(errors) {
  const box = $("#errors");
  box.replaceChildren(...errors.filter((e) => e.kind === "error" || e.file === S.doc.file).slice(0, 20).map((e) => {
    const where = e.file ? e.file + (e.line ? ":" + e.line : "") : "";
    return el("button.error" + (e.kind === "warning" ? ".warning" : ""), {
      type: "button",
      onclick: () => gotoError(e),
    }, el("b", { text: where || e.kind }), e.message);
  }));
}

function gotoError(e) {
  if (e.file && e.file !== S.doc.file && S.state.files.includes(e.file)) {
    openFile(e.file).then(() => gotoLine(e.line - 1));
    return;
  }
  if (e.file === S.doc.file) {
    selectTab("text");
    const line = e.line - (S.doc.body_line || 1);
    if (line >= 0) gotoLine(line, e.col);
    else { const f = $("#filter"); f.value = ""; renderSettings(); setStatus("The error is in the settings (line " + e.line + ")", "error"); }
  }
}

function gotoLine(line, col = 1) {
  const ta = $("#body");
  const lines = ta.value.split("\n");
  let pos = 0;
  for (let i = 0; i < Math.min(line, lines.length); i++) pos += lines[i].length + 1;
  const end = pos + (lines[line] || "").length;
  ta.focus();
  ta.setSelectionRange(pos + Math.max(0, col - 1), end);
  const lh = parseFloat(getComputedStyle(ta).lineHeight) || 20;
  ta.scrollTop = Math.max(0, line * lh - ta.clientHeight / 3);
}

// ---- settings form -------------------------------------------------------------------------

function setArg(name, expr, rerender = false) {
  const p = currentParams().find((x) => x.name === name);
  if (expr !== null && expr !== undefined && p && expr.trim() === p.default) expr = null;
  if (expr === null || expr === undefined || expr.trim() === "") delete S.args[name];
  else S.args[name] = expr;
  S.dirtyArgs.add(name);
  const field = document.querySelector('.field[data-name="' + name + '"]');
  if (field) {
    field.classList.toggle("set", name in S.args);
    const r = field.querySelector(".reset");
    if (r) r.hidden = !(name in S.args);
  }
  if (rerender) renderSettings();
  changed();
}

function currentParams() {
  const t = S.doc && S.doc.template && S.lib.templates[S.doc.template];
  return t ? t.params : [];
}

function renderSettings() {
  const box = $("#settings");
  const t = S.doc && S.doc.template && S.lib.templates[S.doc.template];
  if (!t) {
    box.replaceChildren(el("p.empty-note", {
      text: S.doc && !S.doc.main
        ? "This file is part of the document. Its settings are in " + S.state.main + "."
        : "This file has no #show: line with a swiss template.",
    }));
    return;
  }
  const q = $("#filter").value.trim().toLowerCase();
  const params = t.params.filter((p) => !q || p.name.includes(q) || p.doc.toLowerCase().includes(q));
  const used = params.filter((p) => p.name in S.args);
  const rest = params.filter((p) => !(p.name in S.args));
  box.replaceChildren(
    el("p.summary", { text: t.summary + "." }),
    used.length ? el("div.group-title", { text: "In this document" }) : null,
    ...used.map(field),
    rest.length ? el("div.group-title", { text: used.length ? "More settings" : "Settings" }) : null,
    ...rest.map(field),
    params.length ? null : el("p.empty-note", { text: "No setting matches “" + q + "”." }),
  );
}

function field(p) {
  const val = S.args[p.name];
  const set = val !== undefined;
  const wrap = el("div.field" + (set ? ".set" : ""), { "data-name": p.name });
  const reset = el("button.reset", { type: "button", title: "Back to the default", text: "× reset", hidden: !set,
    onclick: () => setArg(p.name, null, true) });
  const head = el("div.field-head", {}, el("span.field-name", { text: p.name }), el("span.spacer"), reset);
  wrap.append(head);
  if (p.doc) wrap.append(el("div.field-doc", { text: p.doc + (p.default ? "  Default: " + p.default + "." : "") }));
  else if (p.default) wrap.append(el("div.field-doc", { text: "Default: " + p.default }));

  const kind = p.kind;
  if (kind === "bool") wrap.append(boolControl(p, val));
  else if (kind === "choice") wrap.append(choiceControl(p, val));
  else if (kind === "color") wrap.append(colorControl(p, val));
  else if (kind === "file") wrap.append(fileControl(p, val));
  else if (kind === "tokens") wrap.append(tokensControl(p, val));
  else {
    const c = textControl(p, val, kind);
    // Text fields can switch to code; code fields only when they hold a string.
    if (kind === "text" || (val !== undefined && isStringLit(val))) head.insertBefore(c.toggle, reset);
    wrap.append(c);
  }
  return wrap;
}

function codeInput(p, val, multiline) {
  const attrs = {
    value: val === undefined ? "" : val,
    placeholder: p.default || "",
    spellcheck: false,
    oninput: (e) => setArg(p.name, e.target.value),
  };
  if (multiline || (val && val.includes("\n"))) {
    const ta = el("textarea.code", Object.assign(attrs, { rows: Math.min(10, Math.max(2, (val || "").split("\n").length)) }));
    return ta;
  }
  return el("input.code", Object.assign(attrs, { type: "text" }));
}

function boolControl(p, val) {
  const on = (val === undefined ? p.default : val) === "true";
  return el("label.check", {},
    el("input", { type: "checkbox", checked: on, onchange: (e) => setArg(p.name, e.target.checked ? "true" : "false") }),
    on ? "on" : "off");
}

function choiceControl(p, val) {
  const values = p.values.slice();
  if (p.default && !values.includes(p.default)) values.unshift(p.default);
  const current = val === undefined ? p.default : val;
  const known = values.includes(current);
  const sel = el("select", {}, ...values.map((v) =>
    el("option", { value: v, text: pretty(v) + (v === p.default ? "  (default)" : "") })),
  el("option", { value: "\u0000other", text: "Other…" }));
  sel.value = known ? current : "\u0000other";
  const other = codeInput(p, known ? undefined : val, false);
  other.hidden = known;
  sel.addEventListener("change", () => {
    if (sel.value === "\u0000other") { other.hidden = false; other.focus(); return; }
    other.hidden = true;
    setArg(p.name, sel.value);
  });
  return el("div", {}, sel, other);
}

const SWATCHES = ["#e2001a", "#0050b4", "#007a5e", "#f08c00", "#6e2a8c", "#111111"];

function colorControl(p, val) {
  const m = /^rgb\(\s*"(#[0-9a-fA-F]{6})"\s*\)$/.exec((val || "").trim());
  const hex = m ? m[1].toLowerCase() : (S.lib.accent || "#e2001a");
  const text = codeInput(p, val, false);
  const picker = el("input", { type: "color", value: hex, title: "Pick a colour",
    oninput: (e) => { text.value = 'rgb("' + e.target.value + '")'; setArg(p.name, text.value); markSwatch(); } });
  const sw = el("div.swatches", {}, ...SWATCHES.map((c) => el("button.swatch", {
    type: "button", title: c, "data-c": c,
    onclick: () => { picker.value = c; text.value = 'rgb("' + c + '")'; setArg(p.name, text.value); markSwatch(); },
  })));
  sw.querySelectorAll(".swatch").forEach((b) => { b.style.background = b.dataset.c; });
  function markSwatch() {
    sw.querySelectorAll(".swatch").forEach((b) => b.classList.toggle("on", b.dataset.c === picker.value.toLowerCase()));
  }
  markSwatch();
  text.addEventListener("input", () => {
    const mm = /^rgb\(\s*"(#[0-9a-fA-F]{6})"\s*\)$/.exec(text.value.trim());
    if (mm) { picker.value = mm[1]; markSwatch(); }
  });
  return el("div", {}, el("div.row", {}, picker, text), sw);
}

function fileControl(p, val) {
  const text = codeInput(p, val, false);
  text.placeholder = p.default === "none" ? 'path("file.jpg")' : (p.default || "");
  const btn = el("button.small-btn", { type: "button", text: "Choose file…", onclick: () =>
    pickFile((name) => { text.value = 'path("' + name + '")'; setArg(p.name, text.value); }) });
  return el("div.row", {}, text, btn);
}

function textControl(p, val, kind) {
  // Text mode writes a Typst string; code mode writes the expression as is.
  let asText = kind === "text" ? (val === undefined || isStringLit(val)) : (val !== undefined && isStringLit(val));
  const box = el("div");
  const toggle = el("button.mode", { type: "button" });
  function draw() {
    let input;
    if (asText) {
      const v = val === undefined ? "" : fromStringLit(val);
      input = el("textarea", { value: v, rows: Math.min(8, Math.max(1, Math.ceil(v.length / 38), v.split("\n").length)),
        placeholder: p.default && p.default !== "none" ? pretty(p.default) : "",
        oninput: (e) => { val = e.target.value === "" ? undefined : toStringLit(e.target.value); setArg(p.name, val || null); autoGrow(e.target); } });
    } else {
      input = codeInput(p, val, val && val.length > 40);
      input.addEventListener("input", (e) => { val = e.target.value === "" ? undefined : e.target.value; });
    }
    toggle.textContent = asText ? "as code" : "as text";
    toggle.title = asText ? "Write a Typst expression, e.g. [content] or a list" : "Write plain text (markup like *bold* works)";
    box.replaceChildren(input);
  }
  toggle.addEventListener("click", () => {
    if (!asText && val !== undefined && !isStringLit(val)) val = toStringLit(val);
    asText = !asText;
    draw();
    if (val !== undefined) setArg(p.name, val);
  });
  draw();
  box.toggle = toggle;  // placed in the field head by field()
  return box;
}

function autoGrow(ta) {
  ta.style.height = "auto";
  ta.style.height = Math.min(240, ta.scrollHeight + 2) + "px";
}

function tokensControl(p, val) {
  const cur = /lang:\s*"([a-z]{2})"/.exec(val || "");
  const sel = el("select", {}, ...S.lib.languages.map((l) =>
    el("option", { value: l, text: { en: "English", de: "German", fr: "French", it: "Italian" }[l] || l })));
  sel.value = cur ? cur[1] : "en";
  const code = codeInput(p, val, true);
  code.placeholder = "(size: (body: 10pt), lang: \"de\", region: \"ch\")";
  sel.addEventListener("change", () => {
    let v = (code.value || "").trim();
    const lang = 'lang: "' + sel.value + '"';
    if (!v || v === "(:)") v = "(" + lang + ")";
    else if (/lang:\s*"[^"]*"/.test(v)) v = v.replace(/lang:\s*"[^"]*"/, lang);
    else v = v.replace(/^\(\s*/, "(" + lang + ", ").replace(/,\s*\)$/, ")");
    code.value = v;
    setArg(p.name, v);
  });
  return el("div", {}, el("label.row", {}, "Language ", sel), code);
}

// ---- text editor ---------------------------------------------------------------------------

function bodyChanged() {
  S.bodyDirty = true;
  changed();
}

function wrapSelection(before, after, placeholder = "") {
  const ta = $("#body");
  const { selectionStart: a, selectionEnd: b, value } = ta;
  const sel = value.slice(a, b) || placeholder;
  ta.setRangeText(before + sel + after, a, b, "end");
  if (a === b) ta.setSelectionRange(a + before.length, a + before.length + sel.length);
  ta.focus();
  bodyChanged();
}

function prefixLines(prefix, strip) {
  const ta = $("#body");
  const v = ta.value;
  const a = v.lastIndexOf("\n", ta.selectionStart - 1) + 1;
  let b = v.indexOf("\n", ta.selectionEnd);
  if (b < 0) b = v.length;
  const lines = v.slice(a, b).split("\n").map((l) => {
    const bare = l.replace(strip, "");
    return l.startsWith(prefix) ? bare : prefix + bare;
  });
  ta.setRangeText(lines.join("\n"), a, b, "select");
  ta.focus();
  bodyChanged();
}

function insertText(text) {
  const ta = $("#body");
  const i = text.indexOf("\u0000");
  const clean = text.replace("\u0000", "");
  const a = ta.selectionStart;
  ta.setRangeText(clean, a, ta.selectionEnd, "end");
  if (i >= 0) ta.setSelectionRange(a + i, a + i);
  ta.focus();
  bodyChanged();
}

const COMMANDS = {
  h1: () => prefixLines("= ", /^=+\s*/),
  h2: () => prefixLines("== ", /^=+\s*/),
  bold: () => wrapSelection("*", "*", "bold text"),
  accent: () => wrapSelection("_", "_", "highlighted text"),
  list: () => prefixLines("- ", /^[-+]\s+/),
  enum: () => prefixLines("+ ", /^[-+]\s+/),
  link: () => {
    const ta = $("#body");
    const sel = ta.value.slice(ta.selectionStart, ta.selectionEnd);
    if (/^https?:\/\//.test(sel)) wrapSelection('#link("', '")');
    else wrapSelection('#link("https://")[', "]", "link text");
  },
  footnote: () => wrapSelection("#footnote[", "]", "Footnote text."),
  pagebreak: () => insertText("\n#pagebreak()\n"),
  image: () => pickFile((name) => insertText('\n#figure(\n  image("' + name + '", width: 100%),\n  caption: [\u0000],\n)\n')),
};

function pickFile(done) {
  const input = $("#file-input");
  input.value = "";
  input.onchange = async () => {
    const f = input.files[0];
    if (!f) return;
    setStatus("Copying " + f.name + "…", "busy");
    try {
      const r = await api("/api/upload?name=" + encodeURIComponent(f.name), { body: f });
      setStatus("Added " + r.name);
      done(r.name);
    } catch (e) { setStatus("Upload failed: " + e.message, "error"); }
  };
  input.click();
}

function renderBlocks() {
  const menu = $("#blocks");
  menu.replaceChildren(...S.lib.blocks.map((b) => el("button", {
    type: "button",
    onclick: () => { closeMenu(); insertText(b.snippet); },
  }, el("div.sig", { text: b.signature }), b.summary ? el("div.desc", { text: b.summary }) : null)));
}
function closeMenu() { $("#blocks").hidden = true; $("#blocks-btn").setAttribute("aria-expanded", "false"); }

// ---- data form (CV data.yaml) ----------------------------------------------------------------

function dataChanged() {
  S.dataDirty = true;
  changed();
}

function keyDocs(kind) {
  const y = S.lib.yaml;
  return Object.fromEntries((kind === "top" ? y.top : kind === "section" ? y.section : kind === "entry" ? y.entry : []));
}

function hintFor(key, parentHint) {
  if (parentHint === "top" && (key === "sections" || key === "sidebar")) return "sections";
  if (parentHint === "top" && key === "contact") return "contact";
  if (parentHint === "section" && key === "entries") return "entries";
  if (key === "bullets" || key === "tags") return "strings";
  return null;
}

function newItem(listHint, list) {
  if (listHint === "sections") return { title: "", entries: [] };
  if (listHint === "entries") return { date: "", title: "", org: "", text: "" };
  if (listHint === "strings") return "";
  const first = list[0];
  if (first && typeof first === "object" && !Array.isArray(first)) return Object.fromEntries(Object.keys(first).map((k) => [k, ""]));
  return "";
}

const LONG_KEYS = new Set(["profile", "text"]);

function renderData() {
  const d = S.doc && S.doc.data;
  $("#tab-data").hidden = !d;
  if (!d) return;
  const box = $("#data");
  if (d.error) {
    $("#data-note").textContent = "";
    box.replaceChildren(el("p.error-text", { text: d.file + ": " + d.error }), el("p.muted", { text: "Fix it in the Text view of " + d.file + " (choose it at the top)." }));
    return;
  }
  $("#data-note").textContent = "Content from " + d.file + ". " +
    (d.comments ? "Changes here rewrite the file; its # comments are not kept." : "");
  box.replaceChildren(renderDict(d.value, "top", () => renderData()));
}

function scalarInput(obj, key, longHint) {
  const v = obj[key];
  const str = v === null || v === undefined ? "" : String(v);
  const long = longHint || str.includes("\n") || str.length > 70;
  const attrs = {
    value: str,
    oninput: (e) => {
      const t = e.target.value;
      obj[key] = typeof v === "number" && t.trim() !== "" && !isNaN(Number(t)) ? Number(t) : t;
      if (long) autoGrow(e.target);
      dataChanged();
    },
  };
  const input = long ? el("textarea", Object.assign(attrs, { rows: Math.max(2, Math.ceil(str.length / 60)) })) : el("input", Object.assign(attrs, { type: "text" }));
  return input;
}

function renderDict(obj, hint, rerender) {
  const docs = keyDocs(hint);
  const box = el("div");
  const blocks = [];
  for (const key of Object.keys(obj)) {
    const v = obj[key];
    const childHint = hintFor(key, hint);
    const remove = el("button.icon-btn", { type: "button", title: "Remove " + key, text: "×",
      onclick: () => { delete obj[key]; dataChanged(); rerender(); } });
    if (Array.isArray(v) || (v && typeof v === "object")) {
      const block = el("div.block", {}, el("div.block-title", {}, el("span", { text: key }), docs[key] ? el("span.muted", { text: docs[key] }) : null, el("span.spacer"), remove));
      block.append(Array.isArray(v) ? renderList(v, childHint, rerender) : renderDict(v, childHint || "map", rerender));
      blocks.push(block);
    } else {
      box.append(el("div.kv", {},
        el("label", {}, key, docs[key] && hint !== "entry" ? el("span.k-doc", { text: docs[key] }) : null),
        scalarInput(obj, key, LONG_KEYS.has(key)), remove));
    }
  }
  box.append(...blocks);
  box.append(addField(obj, hint, docs, rerender));
  return box;
}

function addField(obj, hint, docs, rerender) {
  const known = Object.keys(docs).filter((k) => !(k in obj));
  const contactKeys = hint === "contact" ? S.lib.yaml.contact.filter((k) => !(k in obj)) : [];
  const sel = el("select", { "aria-label": "Field to add" },
    el("option", { value: "", text: "+ add field" }),
    ...known.map((k) => el("option", { value: k, text: k + (docs[k] ? " — " + docs[k] : "") })),
    ...contactKeys.map((k) => el("option", { value: k, text: k })),
    el("option", { value: "\u0000other", text: "Other…" }));
  const name = el("input", { type: "text", placeholder: "field name", hidden: true });
  function add(k) {
    if (!k || k in obj) return;
    obj[k] = (k === "sections" || k === "sidebar") ? [{ title: "", entries: [] }]
      : k === "entries" ? [{ date: "", title: "", text: "" }]
      : (k === "bullets" || k === "tags") ? [""]
      : k === "contact" ? { Email: "" } : "";
    dataChanged();
    rerender();
  }
  sel.addEventListener("change", () => {
    if (sel.value === "\u0000other") { name.hidden = false; name.focus(); return; }
    add(sel.value);
  });
  name.addEventListener("keydown", (e) => { if (e.key === "Enter") add(name.value.trim()); });
  return el("div.add-field", {}, sel, name);
}

function renderList(list, hint, rerender) {
  const box = el("div");
  list.forEach((item, i) => {
    const tools = [
      el("button.icon-btn", { type: "button", title: "Move up", text: "↑", disabled: i === 0,
        onclick: () => { [list[i - 1], list[i]] = [list[i], list[i - 1]]; dataChanged(); rerender(); } }),
      el("button.icon-btn", { type: "button", title: "Move down", text: "↓", disabled: i === list.length - 1,
        onclick: () => { [list[i + 1], list[i]] = [list[i], list[i + 1]]; dataChanged(); rerender(); } }),
      el("button.icon-btn", { type: "button", title: "Remove", text: "×",
        onclick: () => { list.splice(i, 1); dataChanged(); rerender(); } }),
    ];
    if (item && typeof item === "object" && !Array.isArray(item)) {
      const itemHint = hint === "sections" ? "section" : hint === "entries" ? "entry" : "map";
      const title = item.title || item.date || item.label || item.name || (hint === "sections" ? "Section" : "Item " + (i + 1));
      box.append(el("div.card" + (hint === "sections" ? ".section" : ""), {},
        el("div.card-head", {}, el("span.title", { text: title }), ...tools),
        renderDict(item, itemHint, rerender)));
    } else if (Array.isArray(item)) {
      box.append(el("div.card", {}, el("div.card-head", {}, el("span.title", { text: "List" }), ...tools), renderList(item, null, rerender)));
    } else {
      box.append(el("div.list-item", {}, scalarInput(list, i, false), ...tools));
    }
  });
  const label = hint === "sections" ? "+ add section" : hint === "entries" ? "+ add entry" : "+ add item";
  box.append(el("button.small-btn.add", { type: "button", text: label,
    onclick: () => { list.push(newItem(hint, list)); dataChanged(); rerender(); } }));
  return box;
}

// ---- tabs ---------------------------------------------------------------------------------------

function currentTab() {
  const t = document.querySelector(".tab.active");
  return t ? t.dataset.tab : "text";
}
function selectTab(name) {
  if (name === "data" && $("#tab-data").hidden) name = "text";
  document.querySelectorAll(".tab").forEach((t) => t.classList.toggle("active", t.dataset.tab === name));
  $("#panel-text").hidden = name !== "text";
  $("#panel-data").hidden = name !== "data";
}

// ---- new document ---------------------------------------------------------------------------

const NICE_NAMES = { blank: "Blank", cv: "CV", letter: "Letter", onepager: "One-pager", poster: "Poster",
  report: "Report", slides: "Slides", summary: "Summary", thesis: "Thesis", worksheet: "Worksheet" };

function showNew() {
  $("#new").hidden = false;
  const empty = S.state.empty;
  $("#folder-row").hidden = empty;
  $("#new-where").textContent = empty
    ? "The document is created in " + S.state.dir.replace(S.state.home, "~") + "."
    : "This folder is not empty: the document goes into a new folder inside " + S.state.dir.replace(S.state.home, "~") + ".";
  $("#cards").replaceChildren(...S.lib.scaffolds.map((s) => el("button.tcard", {
    type: "button",
    onclick: () => createDoc(s.name),
  },
  s.image ? el("img", { src: "/shots/" + s.image, alt: "", loading: "lazy" }) : el("div.noimg"),
  el("div.tname", { text: NICE_NAMES[s.name] || s.name }),
  el("div.tdesc", { text: s.summary }))));
}

async function createDoc(name) {
  const err = $("#new-error");
  err.hidden = true;
  const folder = S.state.empty ? "" : ($("#folder").value.trim() || name);
  try {
    await api("/api/new", { json: { template: name, folder } });
    await loadState();
  } catch (e) {
    err.textContent = e.message;
    err.hidden = false;
  }
}

// ---- wiring ---------------------------------------------------------------------------------

document.addEventListener("DOMContentLoaded", () => {
  $("#body").addEventListener("input", bodyChanged);
  $("#body").addEventListener("keydown", (e) => {
    const mod = e.metaKey || e.ctrlKey;
    if (e.key === "Tab" && !mod && !e.shiftKey) { e.preventDefault(); insertText("  "); }
    else if (mod && e.key.toLowerCase() === "b") { e.preventDefault(); COMMANDS.bold(); }
    else if (mod && e.key.toLowerCase() === "i") { e.preventDefault(); COMMANDS.accent(); }
    else if (mod && e.key.toLowerCase() === "k") { e.preventDefault(); COMMANDS.link(); }
  });
  document.addEventListener("keydown", (e) => {
    if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === "s") { e.preventDefault(); save(); }
    if (e.key === "Escape") closeMenu();
  });
  document.querySelectorAll(".toolbar [data-cmd]").forEach((b) =>
    b.addEventListener("click", () => COMMANDS[b.dataset.cmd]()));
  $("#blocks-btn").addEventListener("click", (e) => {
    e.stopPropagation();
    const m = $("#blocks");
    if (m.hidden) { renderBlocks(); m.hidden = false; $("#blocks-btn").setAttribute("aria-expanded", "true"); }
    else closeMenu();
  });
  document.addEventListener("click", (e) => { if (!e.target.closest(".menu-wrap")) closeMenu(); });
  document.querySelectorAll(".tab").forEach((t) => t.addEventListener("click", () => selectTab(t.dataset.tab)));
  $("#filter").addEventListener("input", renderSettings);
  $("#zoom").addEventListener("change", () => applyZoom());
  $("#file").addEventListener("change", async (e) => {
    await save();
    await openFile(e.target.value);
  });
  $("#open-pdf").addEventListener("click", async () => {
    await save();
    try { await api("/api/open", { json: {} }); } catch (err) { setStatus(err.message, "error"); }
  });
  boot().catch((e) => setStatus("Cannot reach swiss ui: " + e.message, "error"));
});
