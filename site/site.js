// typst-swiss docs: search, the grid switch, the menu and copy buttons.
(function () {
  "use strict";
  var root = document.documentElement.getAttribute("data-root") || "";

  // ---- Show grid (button or G) ----------------------------------------
  var gridButton = document.getElementById("grid-toggle");
  function setGrid(on) {
    document.documentElement.classList.toggle("show-grid", on);
    gridButton.setAttribute("aria-pressed", on ? "true" : "false");
    gridButton.textContent = on ? "Hide grid" : "Show grid";
    try { localStorage.setItem("swiss-grid", on ? "1" : "0"); } catch (e) {}
  }
  setGrid(document.documentElement.classList.contains("show-grid"));
  gridButton.addEventListener("click", function () {
    setGrid(!document.documentElement.classList.contains("show-grid"));
  });

  // ---- Version switch: closes on Escape and outside; keeps the section ----
  var versions = document.querySelector(".versions");
  if (versions) {
    document.addEventListener("click", function (e) {
      if (versions.open && !versions.contains(e.target)) versions.open = false;
    });
    versions.addEventListener("keydown", function (e) {
      if (e.key === "Escape") { versions.open = false; versions.querySelector("summary").focus(); }
    });
    var page = location.pathname.split("/").pop() || "index.html";
    versions.querySelectorAll("li a").forEach(function (a) {
      a.addEventListener("click", function () {
        // the same page in the other version: stay at the same section
        if (location.hash && a.getAttribute("href").split("/").pop() === page) {
          a.setAttribute("href", a.getAttribute("href") + location.hash);
        }
      });
    });
  }

  // ---- Menu on narrow screens --------------------------------------------
  var menu = document.getElementById("menu-toggle");
  menu.addEventListener("click", function () {
    var open = document.body.classList.toggle("menu-open");
    menu.setAttribute("aria-expanded", open ? "true" : "false");
    menu.textContent = open ? "Close" : "Menu";
  });

  // ---- Copy buttons ------------------------------------------------------
  document.querySelectorAll(".code .copy").forEach(function (b) {
    b.addEventListener("click", function () {
      var text = b.parentNode.querySelector("pre").innerText.replace(/\n$/, "");
      var done = function () {
        b.textContent = "Copied"; b.classList.add("done");
        setTimeout(function () { b.textContent = "Copy"; b.classList.remove("done"); }, 1600);
      };
      if (navigator.clipboard) navigator.clipboard.writeText(text).then(done, function () {});
    });
  });

  // ---- Search ---------------------------------------------------------------
  var input = document.getElementById("q");
  var list = document.getElementById("results");
  var hits = [];
  var active = -1;

  function esc(s) {
    return s.replace(/[&<>"]/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]; });
  }
  // Highlight the terms in plain text: matched on the text itself, then
  // every piece escaped, so terms never match inside entities or tags.
  function mark(s, terms) {
    var words = terms.filter(Boolean).map(function (t) {
      return t.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
    });
    if (!words.length) return esc(s);
    return s.split(new RegExp("(" + words.join("|") + ")", "ig")).map(function (part, i) {
      return i % 2 ? "<mark>" + esc(part) + "</mark>" : esc(part);
    }).join("");
  }
  function snippet(text, terms) {
    var low = text.toLowerCase(), at = low.indexOf(terms[0]);
    var start = Math.max(0, at - 50);
    return (start > 0 ? "… " : "") + text.slice(start, start + 140) + (start + 140 < text.length ? " …" : "");
  }
  function search(q) {
    var terms = q.toLowerCase().split(/\s+/).filter(Boolean);
    if (!terms.length) return [];
    var found = [];
    (window.SEARCH_INDEX || []).forEach(function (e) {
      var h = (e.h + " " + e.p).toLowerCase(), k = (e.k || "").toLowerCase(), x = e.x.toLowerCase(), score = 0;
      for (var i = 0; i < terms.length; i++) {
        var t = terms[i];
        if (h.indexOf(t) >= 0) score += 10;
        else if (k.indexOf(t) >= 0) score += 8;   // the words a section is also known by
        else if (x.indexOf(t) >= 0) score += 1;
        else return;
      }
      var name = e.h.toLowerCase().replace(/^`|`$/g, "");
      if (name === q.toLowerCase() || name.split(/,\s*/).indexOf(q.toLowerCase()) >= 0) score += e.s ? 30 : 20;
      found.push({ e: e, score: score });
    });
    found.sort(function (a, b) { return b.score - a.score; });
    return found.slice(0, 12).map(function (f) { return { e: f.e, terms: terms }; });
  }
  function hide() {
    list.hidden = true;
    input.setAttribute("aria-expanded", "false");
  }
  function select(i) {
    var links = list.querySelectorAll("a");
    links.forEach(function (a, k) { a.setAttribute("aria-selected", k === i ? "true" : "false"); });
    active = i;
    if (links[i]) links[i].scrollIntoView({ block: "nearest" });
  }
  // Before typing: what people look for first, so the box shows what exists.
  function suggest() {
    var s = window.SEARCH_SUGGEST || [];
    if (!s.length) { hide(); return; }
    list.innerHTML = '<li class="hint">Often looked for</li>' + s.map(function (e) {
      return '<li><a role="option" href="' + root + e.u + '"><b>' + esc(e.h) + "</b></a></li>";
    }).join("");
    hits = s;
    list.hidden = false;
    input.setAttribute("aria-expanded", "true");
    select(-1);
  }
  function show() {
    var q = input.value.trim();
    if (!q) { suggest(); return; }
    hits = search(q);
    if (!hits.length) {
      list.innerHTML = '<li class="none">Nothing found for “' + esc(q) + '”. Try a setting such as accent or photo.</li>';
    } else {
      list.innerHTML = hits.map(function (h) {
        var where = h.e.h === h.e.p ? h.e.p : h.e.p + " › " + (h.e.s ? "setting " : "") + h.e.h;
        return '<li><a role="option" href="' + root + h.e.u + '"><b>' + mark(where, h.terms) + "</b><small>" +
          mark(snippet(h.e.x, h.terms), h.terms) + "</small></a></li>";
      }).join("");
    }
    list.hidden = false;
    input.setAttribute("aria-expanded", "true");
    select(hits.length ? 0 : -1);
  }
  input.addEventListener("input", show);
  input.addEventListener("focus", show);
  input.addEventListener("keydown", function (ev) {
    var links = list.querySelectorAll("a");
    if (ev.key === "ArrowDown") { ev.preventDefault(); select(Math.min(active + 1, links.length - 1)); }
    else if (ev.key === "ArrowUp") { ev.preventDefault(); select(Math.max(active - 1, 0)); }
    else if (ev.key === "Enter" && links[active]) { ev.preventDefault(); location.href = links[active].href; hide(); }
    else if (ev.key === "Escape") { hide(); input.blur(); }
  });
  document.addEventListener("click", function (ev) {
    if (!ev.target.closest(".search")) hide();
  });

  // ---- The page you are on, in view in the navigation -----------------------
  var nav = document.getElementById("nav");
  var current = nav && nav.querySelector('a[aria-current="page"]');
  if (current && nav.scrollHeight > nav.clientHeight) {
    var item = current.parentNode;
    var below = item.offsetTop + item.offsetHeight - nav.clientHeight;
    if (below > 0) nav.scrollTop = Math.min(item.offsetTop - 3 * 24, below + 3 * 24);
  }

  // ---- The section you are reading, marked in the navigation --------------
  var subLinks = Array.prototype.slice.call(document.querySelectorAll("#nav .sub a"));
  if (subLinks.length) {
    var heads = subLinks.map(function (a) { return document.getElementById(a.getAttribute("href").slice(1)); });
    var ticking = false;
    var markHere = function () {
      ticking = false;
      var line = window.innerHeight / 3, k = -1;   // the upper third of the window
      heads.forEach(function (h, i) { if (h && h.getBoundingClientRect().top < line) k = i; });
      // at the very end of the page, the last section
      if (window.innerHeight + window.scrollY >= document.documentElement.scrollHeight - 2) k = heads.length - 1;
      subLinks.forEach(function (a, i) {
        if (i === k) a.setAttribute("aria-current", "location"); else a.removeAttribute("aria-current");
      });
    };
    window.addEventListener("scroll", function () {
      if (!ticking) { ticking = true; requestAnimationFrame(markHere); }
    }, { passive: true });
    markHere();
  }

  // "/" searches, "g" switches the grid (not while typing).
  document.addEventListener("keydown", function (ev) {
    var typing = /^(INPUT|TEXTAREA|SELECT)$/.test(document.activeElement.tagName);
    if (typing || ev.metaKey || ev.ctrlKey || ev.altKey) return;
    if (ev.key === "/") { ev.preventDefault(); input.focus(); input.select(); }
    else if (ev.key === "g" || ev.key === "G") { setGrid(!document.documentElement.classList.contains("show-grid")); }
  });
})();
