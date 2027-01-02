// The language switch of the findings website (MH-2644). Loaded in the head: the page is large, and the switch and the
// remembered choice have to work before all of it has arrived. Without JavaScript the switch is an ordinary link.
(function () {
  "use strict";
  var KEY = "bih-law-language";
  var here = document.documentElement.lang;
  // Only the bare address follows the remembered choice: a link someone shares opens as it was sent.
  try {
    var inside = document.referrer.indexOf(location.origin + "/") === 0;
    if (!location.search && !location.hash && !inside && localStorage.getItem(KEY) === "bs" && here === "en") {
      location.replace(document.currentScript.getAttribute("data-other"));
    }
  } catch (e) { /* storage blocked: nothing is remembered */ }
  // Same search, filters, sort and finding in the other language.
  function carry(event) {
    var link = event.target.closest && event.target.closest("#other-language");
    if (!link) return;
    try { localStorage.setItem(KEY, link.hreflang); } catch (e) { /* as above */ }
    link.href = link.href.split(/[?#]/)[0] + location.search + location.hash;
  }
  document.addEventListener("click", carry);
  document.addEventListener("auxclick", carry);
})();
