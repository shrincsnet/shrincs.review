// Merkle hero animation (external, CSP script-src 'self'). The server renders a complete static frame; this
// script only toggles classes and text on it. Same model as site/src/lib/merkle.ts (kept in step by a test).
// No animation under prefers-reduced-motion: reduce; a Pause/Play button otherwise (WCAG 2.2.2).
(function (root) {
  var LEAVES = 8, BUILD = 9, TICK_MS = 700;
  function nodes() {
    var out = [], j, k;
    for (j = 0; j < 7; j++) out.push({ id: "s" + j, level: j, parent: j ? "s" + (j - 1) : null, leaf: false });
    for (k = 0; k < LEAVES; k++) out.push({ id: "l" + k, level: k < 7 ? k + 1 : 7, parent: "s" + Math.min(k, 6), leaf: true, k: k });
    return out;
  }
  function path(k) { var a = ["l" + k]; for (var j = Math.min(k, 6); j >= 0; j--) a.push("s" + j); return a; }
  function auth(k) {
    var a = [k < 6 ? "s" + (k + 1) : (k === 6 ? "l7" : "l6")];
    for (var j = Math.min(k, 6) - 1; j >= 0; j--) a.push("l" + j);
    return a;
  }
  function cycleLength() { var c = BUILD; for (var k = 0; k < LEAVES; k++) c += 4 + path(k).length; return c + 3; }
  function frame(tick) {
    var all = nodes(), D = [], k, i;
    for (k = 0; k < LEAVES; k++) D.push(4 + path(k).length);
    var t = tick % cycleLength(), reveal = 99, cur = -1, sub = 0, phase = "done", spent = {};
    if (t < BUILD) { phase = "build"; reveal = t; }
    else {
      var t2 = t - BUILD;
      for (k = 0; k < LEAVES; k++) { if (t2 < D[k]) { cur = k; sub = t2; phase = "sign"; break; } t2 -= D[k]; spent["l" + k] = true; }
    }
    var lit = {}, au = {}, P = cur >= 0 ? path(cur) : [], rootOk = false;
    if (cur >= 0) {
      if (sub >= 1) auth(cur).forEach(function (id) { au[id] = true; });
      var n = Math.max(0, Math.min(P.length, sub - 1));
      for (i = 0; i < n; i++) lit[P[i]] = true;
      rootOk = sub >= 2 + P.length;
    }
    var cls = {}, leafText = {}, edgeOn = [];
    all.forEach(function (nd) {
      var c = [];
      if (nd.level > reveal) c.push("is-hidden");
      if (spent[nd.id]) c.push("is-spent");
      if (au[nd.id] && !lit[nd.id]) c.push("is-auth");
      if (lit[nd.id]) c.push("is-lit");
      if (cur >= 0 && nd.id === "l" + cur) c.push("is-cur");
      if (nd.id === "s0" && rootOk) c.push("is-ok");
      cls[nd.id] = c;
      if (nd.parent && lit[nd.id] && lit[nd.parent]) edgeOn.push(nd.id);
      if (nd.leaf) leafText[nd.id] = spent[nd.id] ? "#" + nd.k + " spent" : "#" + nd.k;
    });
    var r1, r2;
    if (phase === "build") { r1 = "BUILD · level " + Math.min(reveal, 7) + " of 7"; r2 = "Unbalanced tree: each level adds one leaf, so later counters sit deeper."; }
    else if (phase === "sign") {
      var d = P.length - 1;
      if (rootOk) { r1 = "VERIFY · counter " + cur + " · VALID"; r2 = "The recomputed root matches sf_root in the public key. Counter " + cur + " is now spent."; }
      else if (sub === 0) { r1 = "SIGN · counter " + cur + " · one-time key #" + cur; r2 = "Next unused leaf. Its counter is recorded before signing."; }
      else { r1 = "AUTH PATH · depth " + d + " · " + d + " sibling hash" + (d === 1 ? "" : "es"); r2 = "Hashing up from leaf #" + cur + " to the root."; }
    } else { r1 = "ALL " + LEAVES + " LEAVES SPENT"; r2 = "This key can only sign statelessly now (SLH-DSA path, 5,777 bytes)."; }
    return { cls: cls, edgeOn: edgeOn, leafText: leafText, r1: r1, r2: r2, phase: phase };
  }
  var STATE = ["is-hidden", "is-spent", "is-auth", "is-lit", "is-cur", "is-ok"];
  function apply(fig, f) {
    Object.keys(f.cls).forEach(function (id) {
      var g = fig.querySelector('[data-node="' + id + '"]');
      if (!g) return;
      STATE.forEach(function (c) { g.classList.toggle(c, f.cls[id].indexOf(c) >= 0); });
      var e = fig.querySelector('[data-edge="' + id + '"]');
      if (e) { e.classList.toggle("is-on", f.edgeOn.indexOf(id) >= 0); e.classList.toggle("is-hidden", f.cls[id].indexOf("is-hidden") >= 0); }
      var t = fig.querySelector('[data-leaf-text="' + id + '"]');
      if (t && f.leafText[id]) t.textContent = f.leafText[id];
    });
    var r1 = fig.querySelector("[data-readout-1]"), r2 = fig.querySelector("[data-readout-2]");
    if (r1) r1.textContent = f.r1;
    if (r2) r2.textContent = f.r2;
    fig.setAttribute("data-phase", f.phase);
  }
  function init(fig) {
    if (fig.getAttribute("data-animated") !== "true") return;
    var reduce = root.matchMedia && root.matchMedia("(prefers-reduced-motion: reduce)").matches;
    if (reduce) { fig.setAttribute("data-motion", "reduced"); return; }
    var btn = fig.querySelector("[data-merkle-toggle]"), tick = 0, timer = null;
    function step() { apply(fig, frame(tick)); tick += 1; }
    function play() { if (timer) return; timer = root.setInterval(step, TICK_MS); fig.setAttribute("data-playing", "true"); if (btn) { btn.setAttribute("aria-pressed", "false"); btn.textContent = "Pause"; btn.setAttribute("aria-label", "Pause the animation"); } }
    function pause() { if (timer) root.clearInterval(timer); timer = null; fig.setAttribute("data-playing", "false"); if (btn) { btn.setAttribute("aria-pressed", "true"); btn.textContent = "Play"; btn.setAttribute("aria-label", "Play the animation"); } }
    if (btn) { btn.hidden = false; btn.addEventListener("click", function () { if (timer) pause(); else play(); }); }
    step();
    play();
  }
  root.MerkleHeroFrame = frame;
  if (typeof document === "undefined") return;
  function boot() { Array.prototype.forEach.call(document.querySelectorAll("[data-merkle-hero]"), init); }
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", boot);
  else boot();
})(typeof window !== "undefined" ? window : globalThis);
