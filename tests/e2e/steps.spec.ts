import AxeBuilder from "@axe-core/playwright";
import { expect, test, type Page } from "@playwright/test";

// The step kit for /shrincs/ (site/public/js/shrincs-steps.js, site/src/styles/steps.css,
// site/src/components/shrincs/Stepper.astro), checked on its demo page with the worked example
// (FigMerkleSteps.astro) placed twice and one minimal figure. If the demo page is removed, point ROUTE at /shrincs/
// and FIRST / SECOND at two stepped figures there, and drop the test of the minimal figure.
const ROUTE = "/shrincs/p2-kit/";
const FIRST = "#fig-merkle-steps";
const SECOND = "#fig-merkle-steps-narrow";
const MINIMAL = "#fig-kit-minimal";
const COUNT = 6;
const STEP_MS = 1400;
const CSP = "default-src 'self'; script-src 'self'; style-src 'self'; img-src 'self' data:; font-src 'self'";
const PINNED_SPEC = /^https:\/\/github\.com\/[A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+\/blob\/[0-9a-f]{40}\/SHRINCS\.md#[a-z0-9_-]+$/;
const TITLES = ["Recompute the leaf", "Read the sibling hashes", "Hash with sibling 1", "Hash with sibling 2", "Hash with sibling 3", "Compare with the public key"];

/** Serve HTML with production's CSP and collect console and page errors. */
async function withCsp(page: Page) {
  const problems: string[] = [];
  page.on("console", (m) => { if (m.type() === "error") problems.push(m.text()); });
  page.on("pageerror", (e) => problems.push(String(e)));
  await page.route("**/*", async (route) => {
    const res = await route.fetch();
    const headers = { ...res.headers() };
    if ((headers["content-type"] ?? "").includes("text/html")) headers["content-security-policy"] = CSP;
    await route.fulfill({ response: res, headers });
  });
  return problems;
}

test("demo page: noindex, two stepped figures, sourced captions, no inline styles, no banned word", async ({ page }) => {
  const res = await page.goto(ROUTE);
  expect(res?.status()).toBe(200);
  await expect(page.locator("h1")).toHaveText("Stepped figures");
  await expect(page.locator("meta[name='robots']")).toHaveAttribute("content", "noindex, nofollow");
  await expect(page.locator("figure[data-steps]")).toHaveCount(3);
  await expect(page.locator("script[src='/js/shrincs-steps.js']")).toHaveCount(1);
  for (const id of [FIRST, SECOND]) {
    const fig = page.locator(id);
    await expect(fig).toHaveAttribute("data-steps-count", String(COUNT));
    await expect(fig.locator(".steps-list > li .steps-title")).toHaveText(TITLES);
    await expect(fig.locator("[role='img'] :is(a, button, input, select, textarea, summary, [tabindex])")).toHaveCount(0);
    const hrefs = await fig.locator("figcaption a").evaluateAll((as) => as.map((a) => a.getAttribute("href") ?? ""));
    expect(hrefs.length).toBe(4);
    for (const href of hrefs) expect(PINNED_SPEC.test(href) || href === "/baseline/", href).toBe(true);
  }
  // The script changes classes and attributes only: no style attribute anywhere (CSP: style-src 'self').
  await expect(page.locator("figure [style]")).toHaveCount(0);
  // The pattern is assembled from pieces so that this file does not itself contain the word.
  const banned = new RegExp(`${["quan", "tum"].join("")}|\\b${["p", "qc"].join("")}\\b`, "i");
  expect(await page.content()).not.toMatch(banned);
});

test("no JavaScript: the final picture, every step text visible as a numbered list, no controls", async ({ page, javaScriptEnabled }) => {
  test.skip(javaScriptEnabled, "no-JS project only");
  await page.goto(ROUTE);
  for (const id of [FIRST, SECOND]) {
    const fig = page.locator(id);
    await expect(fig).not.toHaveAttribute("data-steps-ready", /.*/);
    await expect(fig).toHaveAttribute("data-step", String(COUNT));
    const items = fig.locator(".steps-list > li");
    await expect(items).toHaveCount(COUNT);
    for (let i = 0; i < COUNT; i++) await expect(items.nth(i)).toBeVisible();
    await expect(fig.locator("[data-steps-controls]")).toBeHidden();
    // Every part is drawn in full: nothing waits, nothing is dimmed or hidden.
    await expect(fig.locator(".is-wait, .is-on, .is-past")).toHaveCount(0);
    const parts = await fig.locator("[data-on]").evaluateAll((els) => els.map((e) => { const s = getComputedStyle(e); return `${s.opacity} ${s.visibility}`; }));
    expect(parts.length).toBeGreaterThan(20);
    expect(new Set(parts)).toEqual(new Set(["1 visible"]));
    // The final state: the path is lit, the root is green and marked as equal to the public key.
    await expect(fig.locator(".mks-ok")).toBeVisible();
    await expect(fig.locator(".mkt-rs")).toHaveText("= public key");
    expect(await fig.locator("line.steps-draw[data-on$='-']").first().evaluate((e) => getComputedStyle(e).strokeWidth)).toBe("2px");
  }
  // The numbers of the list are drawn (CSS counter), one row per step.
  const tops = await page.locator(`${FIRST} .steps-list > li`).evaluateAll((els) => els.map((e) => Math.round(e.getBoundingClientRect().top)));
  expect(new Set(tops).size).toBe(COUNT);
});

test("Next, Back and the arrow keys move the step, the counter and the parts; the second figure does not move", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  const problems = await withCsp(page);
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.clock.install(); // timers advance only when the test says so
  await page.goto(ROUTE);
  const fig = page.locator(FIRST), other = page.locator(SECOND);
  const next = fig.locator("[data-steps-next]"), back = fig.locator("[data-steps-prev]"), counter = fig.locator("[data-steps-counter]");
  await expect(fig).toHaveAttribute("data-steps-ready", "");
  await expect(fig.locator("[data-steps-controls]")).toBeVisible();
  await expect(fig).toHaveAttribute("data-step", "1");
  await expect(counter).toHaveText(`1 / ${COUNT}`);
  await expect(back).toHaveAttribute("aria-disabled", "true");
  // Step 1: only the leaf is known. Siblings and computed nodes wait (dimmed, inert); the root's "= public key" is hidden.
  await expect(fig.locator(".fa-node--key")).toHaveClass(/is-on/);
  await expect(fig.locator(".mkt-tree .fa-node--auth.is-wait[inert]")).toHaveCount(3);
  await expect(fig.locator(".mkt-tree .fa-node--auth").first()).toHaveCSS("opacity", "0.3");
  await expect(fig.locator(".mkt-rs")).toHaveCSS("visibility", "hidden");
  await expect(fig.locator(".steps-list > li.is-current .steps-title")).toHaveText(TITLES[0]!);
  await expect(fig.locator(".steps-list > li[aria-hidden='true']")).toHaveCount(COUNT - 1);
  // A part with data-on-keep is never dimmed or inert.
  await expect(fig.locator(".mks-row").first()).toHaveClass(/is-wait/);
  await expect(fig.locator(".mks-row").first()).toHaveCSS("opacity", "1");
  await expect(fig.locator(".mks-row[inert]")).toHaveCount(0);

  await next.click();
  await expect(fig).toHaveAttribute("data-step", "2");
  await expect(counter).toHaveText(`2 / ${COUNT}`);
  await expect(fig).toHaveAttribute("data-playing", "false"); // a manual control stops autoplay
  await expect(fig.locator(".mkt-tree .fa-node--auth.is-on")).toHaveCount(3);
  await expect(fig.locator(".mkt-tree .fa-node--auth[inert]")).toHaveCount(0);
  await expect(fig.locator("[data-steps-live]")).toHaveText(`Step 2 of ${COUNT}. ${TITLES[1]}: The signature also carries 3 sibling hashes, one for each level between the leaf and the root, 16 bytes each. Nothing else of the tree is sent.`);
  await expect(back).toHaveAttribute("aria-disabled", "false");

  await next.click();
  await expect(fig).toHaveAttribute("data-step", "3");
  // Hashing the leaf with sibling 1: both edges into node a are lit.
  await expect(fig.locator("line.steps-draw.is-on")).toHaveCount(2);
  await next.click();
  // One step later the sibling's edge is done (is-past) and the two edges into node b are lit, with the path's first edge.
  await expect(fig.locator("line.steps-draw.is-past")).toHaveCount(1);
  await expect(fig.locator("line.steps-draw.is-on")).toHaveCount(3);

  await back.click();
  await back.click();
  await expect(fig).toHaveAttribute("data-step", "2");
  await expect(counter).toHaveText(`2 / ${COUNT}`);

  // Keyboard: the buttons are ordinary buttons, and the arrow keys step while focus is inside the figure.
  await next.focus();
  await page.keyboard.press("ArrowRight");
  await expect(fig).toHaveAttribute("data-step", "3");
  await page.keyboard.press("ArrowLeft");
  await page.keyboard.press("ArrowLeft");
  await page.keyboard.press("ArrowLeft"); // already at the first step: stays there
  await expect(fig).toHaveAttribute("data-step", "1");
  await page.keyboard.press("Enter");
  await expect(fig).toHaveAttribute("data-step", "2");
  for (let i = 0; i < COUNT; i++) await page.keyboard.press("ArrowRight");
  await expect(fig).toHaveAttribute("data-step", String(COUNT));
  await expect(counter).toHaveText(`${COUNT} / ${COUNT}`);
  await expect(next).toHaveAttribute("aria-disabled", "true");
  await expect(next).toBeFocused(); // the button at its end stays focusable, so the arrow keys keep working
  await expect(fig.locator(".mks-ok")).toHaveCSS("visibility", "visible");
  await expect(fig.locator(".is-wait")).toHaveCount(0);

  // Nothing above touched the second figure, and time has not moved for it.
  await page.clock.runFor(STEP_MS * 3);
  await expect(fig).toHaveAttribute("data-step", String(COUNT));
  await expect(other).toHaveAttribute("data-step", "1");
  await expect(other.locator("[data-steps-counter]")).toHaveText(`1 / ${COUNT}`);
  expect(problems).toEqual([]);
});

test("Play runs once to the last step and stops; Pause and Replay; a figure out of view waits", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  const problems = await withCsp(page);
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.clock.install();
  await page.goto(ROUTE);
  const fig = page.locator(FIRST), other = page.locator(SECOND);
  const play = fig.locator("[data-steps-play]");
  // The first figure is more than half in view: it starts by itself. The second is below the fold: it waits.
  await expect(fig).toHaveAttribute("data-playing", "true");
  await expect(play).toHaveText("Pause");
  await expect(play).toHaveAttribute("aria-label", "Pause the steps");
  await expect(fig).toHaveAttribute("data-step", "1");
  await expect(other).toHaveAttribute("data-playing", "false");
  await page.clock.runFor(STEP_MS);
  await expect(fig).toHaveAttribute("data-step", "2");
  await expect(fig).toHaveAttribute("data-playing", "true");
  await expect(play).toHaveText("Pause"); // still playing between steps
  await page.clock.runFor(STEP_MS * (COUNT - 2));
  await expect(fig).toHaveAttribute("data-step", String(COUNT));
  await expect(fig).toHaveAttribute("data-playing", "false");
  await expect(play).toHaveText("Replay");
  await expect(play).toHaveAttribute("aria-label", "Replay the steps from the first");
  await page.clock.runFor(STEP_MS * 4); // it stops at the end and waits: no loop
  await expect(fig).toHaveAttribute("data-step", String(COUNT));
  await expect(other).toHaveAttribute("data-step", "1");

  await play.click(); // Replay: back to the first step and on
  await expect(fig).toHaveAttribute("data-step", "1");
  await expect(fig).toHaveAttribute("data-playing", "true");
  await page.clock.runFor(STEP_MS * 2);
  await expect(fig).toHaveAttribute("data-step", "3");
  await play.click(); // Pause
  await expect(fig).toHaveAttribute("data-playing", "false");
  await expect(play).toHaveText("Play");
  await page.clock.runFor(STEP_MS * 3);
  await expect(fig).toHaveAttribute("data-step", "3");

  // Scrolled into view, the second figure plays on its own; the first does not move.
  await other.scrollIntoViewIfNeeded();
  await expect(other).toHaveAttribute("data-playing", "true");
  await page.clock.runFor(STEP_MS * (COUNT - 1));
  await expect(other).toHaveAttribute("data-step", String(COUNT));
  await expect(other).toHaveAttribute("data-playing", "false");
  await expect(fig).toHaveAttribute("data-step", "3");
  expect(problems).toEqual([]);
});

test("playback pauses while the figure is out of view and goes on when it is back", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.clock.install();
  await page.goto(ROUTE);
  const fig = page.locator(FIRST);
  await expect(fig).toHaveAttribute("data-playing", "true");
  await page.clock.runFor(STEP_MS * 2);
  await expect(fig).toHaveAttribute("data-step", "3");
  await page.locator("footer").scrollIntoViewIfNeeded();
  await expect(fig).toHaveAttribute("data-playing", "false");
  await page.clock.runFor(STEP_MS * 4);
  await expect(fig).toHaveAttribute("data-step", "3");
  await page.evaluate(() => window.scrollTo(0, 0));
  await expect(fig).toHaveAttribute("data-playing", "true");
  await page.clock.runFor(STEP_MS * 3);
  await expect(fig).toHaveAttribute("data-step", String(COUNT));
  await expect(fig).toHaveAttribute("data-playing", "false");
});

test("the smallest figure: a custom interval, a list range, the helper classes on HTML, and no empty legend strip", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.clock.install();
  await page.goto(ROUTE);
  const fig = page.locator(MINIMAL);
  const boxes = fig.locator(".kit-box"), links = fig.locator(".kit-link");
  // The accent token as the browser computes it, read from a legend swatch of the first figure.
  const accent = await page.locator(`${FIRST} .fig-sw--key`).evaluate((e) => getComputedStyle(e).backgroundColor);
  await expect(fig).toHaveAttribute("data-steps-interval", "700");
  await expect(fig).toHaveAttribute("data-steps-count", "3");
  await expect(fig.locator(".fig-legend:visible")).toHaveCount(0);
  await expect(fig).toHaveAttribute("data-step", "1");
  await expect(fig).toHaveAttribute("data-playing", "false"); // below the fold: it has not started
  // Step 1: A is lit; B waits, dimmed; the connectors are hidden but keep their place.
  await expect(boxes.nth(0)).toHaveClass(/is-on/);
  await expect(boxes.nth(1)).toHaveCSS("opacity", "0.3");
  await expect(links.nth(0)).toHaveCSS("visibility", "hidden");
  expect((await links.nth(0).boundingBox())!.width).toBeGreaterThan(20);
  await fig.scrollIntoViewIfNeeded();
  await expect(fig).toHaveAttribute("data-playing", "true");
  await page.clock.runFor(700);
  await expect(fig).toHaveAttribute("data-step", "2");
  await expect(boxes.nth(0)).toHaveClass(/is-past/); // between the two entries of "1,3": it has been on
  await expect(boxes.nth(1)).toHaveClass(/is-on/);
  await expect(links.nth(0)).toHaveCSS("visibility", "visible");
  await page.clock.runFor(700);
  await expect(fig).toHaveAttribute("data-step", "3");
  await expect(fig).toHaveAttribute("data-playing", "false");
  await expect(boxes.nth(0)).toHaveClass(/is-on/);
  await expect(boxes.nth(1)).toHaveClass(/is-past/);
  // Colours (these assertions retry, so the quarter-second transitions can finish): A and C lit, B not, the line drawn.
  await expect(boxes.nth(0)).toHaveCSS("border-top-color", accent);
  await expect(boxes.nth(2)).toHaveCSS("border-top-color", accent);
  await expect(links.nth(1)).toHaveCSS("border-top-color", accent);
  await expect(boxes.nth(1)).not.toHaveCSS("border-top-color", accent);
});

test("reduced motion: no autoplay, no Play button, manual stepping, no transitions", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  const problems = await withCsp(page);
  await page.emulateMedia({ reducedMotion: "reduce" });
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto(ROUTE);
  const fig = page.locator(FIRST);
  await expect(fig).toHaveAttribute("data-steps-ready", "");
  await expect(fig).toHaveAttribute("data-motion", "reduced");
  await expect(fig).toHaveAttribute("data-playing", "false");
  await expect(fig.locator("[data-steps-play]")).toBeHidden();
  await page.waitForTimeout(STEP_MS + 400); // real time: longer than one step
  await expect(fig).toHaveAttribute("data-step", "1");
  await fig.locator("[data-steps-next]").click();
  await expect(fig).toHaveAttribute("data-step", "2");
  await expect(fig.locator("[data-steps-counter]")).toHaveText(`2 / ${COUNT}`);
  await expect(fig.locator(".mkt-tree .fa-node--auth").first()).toHaveCSS("transition-duration", "0s");
  await expect(fig.locator(".mkt-tree .fa-node--auth").first()).toHaveCSS("opacity", "1");
  expect(problems).toEqual([]);
});

test("with motion allowed, parts change over a quarter of a second", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await page.goto(ROUTE);
  const fig = page.locator(FIRST);
  await expect(fig).toHaveAttribute("data-steps-anim", "");
  const d = await fig.locator(".mkt-tree .fa-node--auth").first().evaluate((e) => getComputedStyle(e).transitionDuration);
  expect(d.split(",")[0]!.trim()).toBe("0.25s");
});

test("phone, 390px: controls fit on one row with 44px targets, nothing scrolls sideways or leaves its figure", async ({ page, javaScriptEnabled }) => {
  await page.emulateMedia({ reducedMotion: "reduce" });
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto(ROUTE);
  const m = await page.evaluate(() => {
    const shown = (el: Element) => { const s = getComputedStyle(el); const r = el.getBoundingClientRect(); return s.display !== "none" && r.width > 1 && r.height > 1; };
    const all = [...document.querySelectorAll("figure.fig *")].filter(shown);
    const withText = all.filter((el) => [...el.childNodes].some((n) => n.nodeType === 3 && (n.textContent ?? "").trim() !== ""));
    return {
      doc: document.documentElement.scrollWidth,
      win: window.innerWidth,
      outside: all.filter((el) => { const r = el.getBoundingClientRect(); const f = el.closest("figure")!.getBoundingClientRect(); return r.right > f.right + 0.5 || r.left < f.left - 0.5; }).map((el) => el.className.toString()),
      small: withText.filter((el) => parseFloat(getComputedStyle(el).fontSize) < 13).map((el) => `${el.className.toString()}: ${getComputedStyle(el).fontSize}`),
    };
  });
  expect(m.doc).toBeLessThanOrEqual(m.win);
  expect(m.outside).toEqual([]);
  expect(m.small).toEqual([]);
  if (!javaScriptEnabled) return;
  const boxes = await page.locator(`${FIRST} .steps-ctl .fig-btn:visible`).evaluateAll((els) => els.map((e) => { const r = e.getBoundingClientRect(); return { top: Math.round(r.top), w: r.width, h: r.height }; }));
  expect(boxes.length).toBe(2); // Back and Next (reduced motion hides Play)
  expect(new Set(boxes.map((b) => b.top)).size).toBe(1);
  for (const b of boxes) { expect(b.h).toBeGreaterThanOrEqual(44); expect(b.w).toBeGreaterThanOrEqual(44); }
});

for (const scheme of ["dark", "light"] as const) {
  test(`a11y (axe), ${scheme}: at the first step and at the last`, async ({ page, javaScriptEnabled }) => {
    test.skip(!javaScriptEnabled, "axe needs page scripts");
    await page.emulateMedia({ colorScheme: scheme, reducedMotion: "reduce" });
    await page.addInitScript((t) => { try { window.localStorage.setItem("shrincs-theme", t); } catch { /* storage unavailable */ } }, scheme);
    await page.goto(ROUTE);
    const scan = async () => {
      const r = await new AxeBuilder({ page }).withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"]).analyze();
      return r.violations.filter((v) => v.impact === "serious" || v.impact === "critical").map((v) => `${v.id}: ${v.nodes.slice(0, 3).map((n) => n.target.join(" ")).join(", ")}`);
    };
    await expect(page.locator(FIRST)).toHaveAttribute("data-step", "1");
    expect(await scan()).toEqual([]);
    const next = page.locator(`${FIRST} [data-steps-next]`);
    for (let i = 1; i < COUNT; i++) await next.click();
    await expect(page.locator(FIRST)).toHaveAttribute("data-step", String(COUNT));
    expect(await scan()).toEqual([]);
  });
}
