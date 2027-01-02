// Search and filters for the findings website (MH-656). Every finding is in the page; this only hides cards.
(function () {
  "use strict";
  document.documentElement.classList.add("js");
  var results = document.getElementById("results");
  var form = document.getElementById("controls");
  if (!results || !form) return;
  var cards = Array.prototype.slice.call(results.querySelectorAll("article.finding"));
  var q = document.getElementById("q");
  var sort = document.getElementById("sort");
  var count = document.getElementById("count");
  var empty = document.getElementById("empty");
  var selects = Array.prototype.slice.call(form.querySelectorAll("select[data-facet]"));
  var total = cards.length;
  var statusRank = { certified: 0, candidate: 1, rejected: 2 };

  // Serbian Cyrillic to Bosnian Latin, diacritics dropped, lower case (as scripts/corpus/legal_domains.py fold)
  var CYR = "абвгдђежзијклљмнњопрстћуфхцчџш";
  var LAT = ["a", "b", "v", "g", "d", "dj", "e", "z", "z", "i", "j", "k", "l", "lj", "m", "n", "nj", "o", "p",
             "r", "s", "t", "c", "u", "f", "h", "c", "c", "dz", "s"];
  var MAP = { "đ": "dj" };
  for (var i = 0; i < CYR.length; i++) MAP[CYR[i]] = LAT[i];
  function fold(s) {
    s = s.toLowerCase();
    var out = "";
    for (var j = 0; j < s.length; j++) {
      var ch = s[j];
      out += MAP.hasOwnProperty(ch) ? MAP[ch] : ch;
    }
    return out.normalize("NFD").replace(/[̀-ͯ]/g, "");
  }
  var folded = null;
  function texts() {
    if (!folded) folded = cards.map(function (c) { return fold(c.textContent.replace(/\s+/g, " ")); });
    return folded;
  }

  function state() {
    var s = { q: q.value.trim(), sort: sort.value };
    selects.forEach(function (sel) { s[sel.name] = sel.value; });
    return s;
  }

  function apply(updateUrl) {
    var s = state();
    var terms = fold(s.q).split(/\s+/).filter(Boolean);
    var t = terms.length ? texts() : null;
    var shown = 0;
    cards.forEach(function (c, k) {
      var ok = selects.every(function (sel) {
        return !sel.value || c.getAttribute("data-" + sel.name).split("|").indexOf(sel.value) >= 0;
      });
      if (ok && terms.length) ok = terms.every(function (term) { return t[k].indexOf(term) >= 0; });
      c.hidden = !ok;
      if (ok) shown++;
    });
    count.textContent = document.body.getAttribute(shown === total ? "data-count-all" : "data-count-match")
      .replace("{shown}", shown).split("{total}").join(total);
    empty.hidden = shown > 0;
    if (updateUrl) writeUrl(s);
  }

  function order() {
    var by = sort.value;
    var sorted = cards.slice().sort(function (a, b) {
      if (by === "new") {
        var d = b.getAttribute("data-found").localeCompare(a.getAttribute("data-found"));
        if (d) return d;
        return b.id.localeCompare(a.id);
      }
      if (by === "status") {
        var r = statusRank[a.getAttribute("data-status")] - statusRank[b.getAttribute("data-status")];
        if (r) return r;
      }
      return a.id.localeCompare(b.id);
    });
    var frag = document.createDocumentFragment();
    sorted.forEach(function (c) { frag.appendChild(c); });
    results.appendChild(frag);
  }

  function writeUrl(s) {
    var p = new URLSearchParams();
    Object.keys(s).forEach(function (k) {
      if (s[k] && !(k === "sort" && s[k] === "status")) p.set(k, s[k]);
    });
    var qs = p.toString();
    history.replaceState(null, "", location.pathname + (qs ? "?" + qs : "") + location.hash);
  }

  function readUrl() {
    var p = new URLSearchParams(location.search);
    q.value = p.get("q") || "";
    sort.value = p.get("sort") || "status";
    if (!sort.value) sort.value = "status";
    selects.forEach(function (sel) {
      var v = p.get(sel.name) || "";
      sel.value = v;
      if (sel.value !== v) sel.value = "";  // a value the page does not offer
    });
  }

  function clearAll() {
    q.value = "";
    selects.forEach(function (sel) { sel.value = ""; });
    apply(true);
  }

  function showHash() {
    var id = decodeURIComponent(location.hash.slice(1));
    if (!id) return;
    var c = document.getElementById(id);
    if (!c || !c.classList.contains("finding")) return;
    if (c.hidden) clearAll();
    var d = c.querySelector("details");
    if (d) d.open = true;
    c.scrollIntoView();
  }

  var timer = null;
  q.addEventListener("input", function () {
    clearTimeout(timer);
    timer = setTimeout(function () { apply(true); }, 150);
  });
  selects.forEach(function (sel) { sel.addEventListener("change", function () { apply(true); }); });
  sort.addEventListener("change", function () { order(); apply(true); });
  form.addEventListener("reset", function (e) {
    e.preventDefault();
    sort.value = "status";
    order();
    clearAll();
  });
  document.getElementById("reset2").addEventListener("click", clearAll);
  window.addEventListener("hashchange", showHash);

  readUrl();
  if (sort.value !== "status") order();
  apply(false);
  showHash();
})();
