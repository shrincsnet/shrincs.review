// Step-through figures for /shrincs/. External file (CSP: script-src 'self'), no dependencies.
// THE CONTRACT, in fifteen lines. components/shrincs/Stepper.astro renders the frame and the controls for you.
//  1 Root: data-steps and data-steps-count="N" (steps 1..N). Any number of roots on a page; each runs on its own.
//  2 Parts: any descendant with data-on="3" (step 3 only), "2-5", "3-" (3 to the end), "-2" or a list "1,4-5".
//  3 At each step a part has exactly one class: is-wait (before its first step), is-on (during), is-past (after).
//  4 styles/steps.css dims is-wait to 30% and this script makes it inert; is-on and is-past are drawn in full.
//  5 data-on-hide: hidden while waiting (keeps its place). data-on-keep: untouched while waiting (it only lights up).
//  6 Emphasis: your own rule on .is-on, or the helper classes steps-draw (connector: SVG stroke or HTML border)
//    and steps-box (a box), which turn accent while on.
//  7 JavaScript off: no state classes exist and every part shows as written, so base styles are the FINAL picture.
//  8 Texts: data-steps-text="k" holds the title and sentence of step k; all but the current get aria-hidden.
//  9 Controls (optional, inside the root): buttons data-steps-prev, data-steps-next, data-steps-play (Play, Pause,
//    Replay), data-steps-restart; data-steps-counter shows "3 / 7"; data-steps-live announces a manual step.
// 10 Keyboard: the buttons are ordinary buttons; left and right arrows step while focus is inside the root.
// 11 Playback: once, from step 1, when half the root is in view; data-steps-interval ms per step (default 1400);
//    stops on the last step; pauses while the tab is hidden or the root is out of view; any control ends it.
// 12 prefers-reduced-motion: no autoplay, no Play button, no transitions; manual stepping only.
// 13 The root gets data-steps-ready, data-step, data-playing and a "steps:change" event (detail { step, count }).
// 14 Page: <Base scripts={["/js/shrincs-steps.js"]}>, once. A missing control or text is skipped, never an error.
(function (root) {
  "use strict";
  var DEFAULT_MS = 1400;

  // "3" -> [[3,3]]; "2-5" -> [[2,5]]; "3-" -> [[3,Infinity]]; "-2" -> [[1,2]]; "1,4-5" -> [[1,1],[4,5]]. Bad parts are dropped.
  function parse(spec) {
    var out = [];
    String(spec === null || spec === undefined ? "" : spec).split(",").forEach(function (part) {
      var m = /^\s*(?:(\d+)|(\d*)\s*-\s*(\d*))\s*$/.exec(part);
      if (!m) return;
      if (m[1] !== undefined) { out.push([parseInt(m[1], 10), parseInt(m[1], 10)]); return; }
      if (m[2] === "" && m[3] === "") return;
      out.push([m[2] === "" ? 1 : parseInt(m[2], 10), m[3] === "" ? Infinity : parseInt(m[3], 10)]);
    });
    return out;
  }
  // "on" inside any range; "past" once its first range has started and it is not on; otherwise "wait".
  function stateOf(ranges, step) {
    var first = Infinity, on = false;
    ranges.forEach(function (r) { if (r[0] < first) first = r[0]; if (step >= r[0] && step <= r[1]) on = true; });
    return on ? "on" : (step > first ? "past" : "wait");
  }
  function int(v) { var n = parseInt(v || "", 10); return n > 0 ? n : 0; }
  function all(el, sel) { return Array.prototype.slice.call(el.querySelectorAll(sel)); }

  function init(fig) {
    if (fig.hasAttribute("data-steps-ready")) return;
    var parts = all(fig, "[data-on]").map(function (el) { return { el: el, ranges: parse(el.getAttribute("data-on")), keep: el.hasAttribute("data-on-keep") }; });
    var texts = all(fig, "[data-steps-text]");
    var count = int(fig.getAttribute("data-steps-count")) || texts.length || 1;
    var ms = int(fig.getAttribute("data-steps-interval")) || DEFAULT_MS;
    var prevBtn = fig.querySelector("[data-steps-prev]"), nextBtn = fig.querySelector("[data-steps-next]");
    var playBtn = fig.querySelector("[data-steps-play]"), restartBtn = fig.querySelector("[data-steps-restart]");
    var counter = fig.querySelector("[data-steps-counter]"), live = fig.querySelector("[data-steps-live]");
    var mq = root.matchMedia ? root.matchMedia("(prefers-reduced-motion: reduce)") : null;
    var step = 1, timer = null, inView = false, resume = false, autoDone = false;
    function reduced() { return !!(mq && mq.matches); }

    function label() {
      if (!playBtn) return;
      var text = timer ? "Pause" : (step >= count ? "Replay" : "Play");
      var aria = timer ? "Pause the steps" : (step >= count ? "Replay the steps from the first" : "Play the steps");
      if (playBtn.textContent !== text) playBtn.textContent = text;
      playBtn.setAttribute("aria-label", aria);
      playBtn.hidden = reduced();
    }
    function render(announce) {
      fig.setAttribute("data-step", String(step));
      parts.forEach(function (p) {
        var s = stateOf(p.ranges, step);
        p.el.classList.toggle("is-wait", s === "wait");
        p.el.classList.toggle("is-on", s === "on");
        p.el.classList.toggle("is-past", s === "past");
        if (s === "wait" && !p.keep) p.el.setAttribute("inert", ""); else p.el.removeAttribute("inert");
      });
      var current = null;
      texts.forEach(function (t) {
        var is = int(t.getAttribute("data-steps-text")) === step;
        t.classList.toggle("is-current", is);
        if (is) { t.removeAttribute("aria-hidden"); current = t; } else t.setAttribute("aria-hidden", "true");
      });
      if (counter) counter.textContent = step + " / " + count;
      if (prevBtn) prevBtn.setAttribute("aria-disabled", step <= 1 ? "true" : "false");
      if (nextBtn) nextBtn.setAttribute("aria-disabled", step >= count ? "true" : "false");
      label();
      if (announce && live) {
        var lines = current ? Array.prototype.map.call(current.children, function (c) { return (c.textContent || "").replace(/\s+/g, " ").trim(); }).filter(Boolean) : [];
        if (current && !lines.length) lines = [(current.textContent || "").replace(/\s+/g, " ").trim()];
        live.textContent = "Step " + step + " of " + count + (lines.length ? ". " + lines.join(": ") : "");
      }
      if (typeof root.CustomEvent === "function") fig.dispatchEvent(new root.CustomEvent("steps:change", { detail: { step: step, count: count } }));
    }
    function go(n, announce) {
      var to = Math.max(1, Math.min(count, n));
      if (to === step) return;
      step = to;
      render(announce);
    }
    function stop() {
      if (timer) root.clearTimeout(timer);
      timer = null;
      fig.setAttribute("data-playing", "false");
      label();
    }
    function tick() {
      // Schedule first, so the Play button reads "Pause" for as long as there is a next step.
      timer = step + 1 < count ? root.setTimeout(tick, ms) : null;
      go(step + 1, false);
      if (!timer) stop();
    }
    function play() {
      if (timer || reduced() || count < 2) return;
      if (step >= count) go(1, false);
      timer = root.setTimeout(tick, ms);
      fig.setAttribute("data-playing", "true");
      label();
    }
    // A reader's own action: autoplay is over for this figure.
    function manual() { autoDone = true; resume = false; stop(); }
    // Start, pause or resume to match what the reader can see.
    function sync() {
      if (!inView || document.hidden) { if (timer) { stop(); resume = true; } return; }
      if (reduced()) return;
      if (!autoDone) { autoDone = true; play(); } else if (resume) { resume = false; play(); }
    }

    if (prevBtn) prevBtn.addEventListener("click", function () { manual(); go(step - 1, true); });
    if (nextBtn) nextBtn.addEventListener("click", function () { manual(); go(step + 1, true); });
    if (restartBtn) restartBtn.addEventListener("click", function () { manual(); go(1, true); });
    if (playBtn) playBtn.addEventListener("click", function () { if (timer) manual(); else { autoDone = true; resume = false; play(); } });
    fig.addEventListener("keydown", function (e) {
      if (e.altKey || e.ctrlKey || e.metaKey || e.shiftKey || (e.key !== "ArrowLeft" && e.key !== "ArrowRight")) return;
      var t = e.target, tag = t && t.tagName ? String(t.tagName).toLowerCase() : "";
      if (tag === "input" || tag === "textarea" || tag === "select" || (t && t.isContentEditable)) return;
      e.preventDefault();
      manual();
      go(step + (e.key === "ArrowLeft" ? -1 : 1), true);
    });

    all(fig, "[data-steps-controls]").forEach(function (c) { c.hidden = false; });
    fig.setAttribute("data-steps-ready", "");
    fig.setAttribute("data-playing", "false");
    if (reduced()) fig.setAttribute("data-motion", "reduced");
    render(false);
    // Transitions start one frame later, so the jump from the server's final picture to step 1 is not animated.
    if (root.requestAnimationFrame) root.requestAnimationFrame(function () { root.requestAnimationFrame(function () { fig.setAttribute("data-steps-anim", ""); }); });
    else fig.setAttribute("data-steps-anim", "");

    if (mq && mq.addEventListener) mq.addEventListener("change", function () {
      if (reduced()) { manual(); fig.setAttribute("data-motion", "reduced"); } else fig.removeAttribute("data-motion");
      label();
    });
    document.addEventListener("visibilitychange", sync);
    if ("IntersectionObserver" in root) {
      var thresholds = [];
      for (var i = 0; i <= 20; i++) thresholds.push(i / 20);
      new root.IntersectionObserver(function (entries) {
        var e = entries[entries.length - 1];
        var vh = e.rootBounds ? e.rootBounds.height : (root.innerHeight || 0);
        // Half of the figure, or (for a figure taller than the screen) half of the screen.
        inView = e.isIntersecting && (e.intersectionRatio >= 0.5 || (vh > 0 && e.intersectionRect.height >= vh * 0.5));
        sync();
      }, { threshold: thresholds }).observe(fig);
    }
  }

  root.ShrincsSteps = { parse: parse, stateOf: stateOf };
  if (typeof document === "undefined") return;
  function boot() { all(document, "[data-steps]").forEach(init); }
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", boot);
  else boot();
})(typeof window !== "undefined" ? window : globalThis);
