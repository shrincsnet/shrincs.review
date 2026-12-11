import AxeBuilder from "@axe-core/playwright";
import { expect, test, type Locator, type Page } from "@playwright/test";

// The two hash-chain figures of the primer (site/src/components/shrincs/FigChainSteps.astro and FigReuse.astro, drawn
// with ChainGrid.astro on the step kit), checked on their demo page (site/src/pages/shrincs/p2-b.astro), where each is
// placed three times: full width, eight columns wide, and in a narrow column. If the demo page is removed once the
// figures are on /shrincs/, point ROUTE at that page, keep CHAIN and REUSE, and drop the "demo page" test and the
// copies named in COPIES.
const ROUTE = "/shrincs/p2-b/";
const CHAIN = "#fig-chain-steps";
const REUSE = "#fig-reuse";
const COPIES = { chain: [CHAIN, "#fig-chain-steps-8", "#fig-chain-steps-narrow"], reuse: [REUSE, "#fig-reuse-8", "#fig-reuse-narrow"] };
const STEP_MS = 3200;
const CSP = "default-src 'self'; script-src 'self'; style-src 'self'; img-src 'self' data:; font-src 'self'";
const PINNED = /^https:\/\/github\.com\/[A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+\/blob\/[0-9a-f]{40}\/(SHRINCS\.md|docs\/state\.md)#[a-z0-9_-]+$/;
const CHAIN_TITLES = ["Four secret values", "Hash up to the tips", "Turn the message into digits", "Reveal one value per chain", "The verifier finishes the chains",
  "Compare with the public key", "The catch: digits can rise", "The fix: a fixed total"];
const REUSE_TITLES = ["One signature: nothing to forge", "A second message, same key", "Pool what both revealed", "Pick an unsigned message", "Hash up to its values", "It verifies: a forgery"];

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
/** Load the page with no autoplay (reduced motion), so a test moves the steps itself. */
async function still(page: Page) {
  await page.emulateMedia({ reducedMotion: "reduce" });
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto(ROUTE);
}
const goTo = async (fig: Locator, step: number) => {
  const now = Number(await fig.getAttribute("data-step"));
  for (let i = now; i < step; i++) await fig.locator("[data-steps-next]").click();
  await expect(fig).toHaveAttribute("data-step", String(step));
};
/** The sixteen squares of the chain grid are in reading order: row 3 first, chain 1 first. Index of (chain 1-4, row 0-3). */
const at = (chain: number, row: number) => (3 - row) * 4 + (chain - 1);
const shown = (l: Locator) => l.evaluateAll((els) => els.filter((e) => getComputedStyle(e).visibility === "visible").length);
const texts = (l: Locator) => l.evaluateAll((els) => els.map((e) => (e.textContent ?? "").trim()));

test("demo page: noindex, six stepped figures, sourced captions and panels, no inline styles, no banned word", async ({ page }) => {
  const res = await page.goto(ROUTE);
  expect(res?.status()).toBe(200);
  await expect(page.locator("h1")).toHaveText("Hash-chain figures");
  await expect(page.locator("meta[name='robots']")).toHaveAttribute("content", "noindex, nofollow");
  await expect(page.locator("figure[data-steps]")).toHaveCount(6);
  await expect(page.locator("script[src='/js/shrincs-steps.js']")).toHaveCount(1);
  for (const [ids, titles] of [[COPIES.chain, CHAIN_TITLES], [COPIES.reuse, REUSE_TITLES]] as const) {
    for (const id of ids) {
      const fig = page.locator(id);
      await expect(fig).toHaveAttribute("data-steps-count", String(titles.length));
      await expect(fig).toHaveAttribute("data-steps-interval", String(STEP_MS));
      await expect(fig).toHaveAttribute("aria-labelledby", `${id.slice(1)}-cap`);
      await expect(fig.locator(".steps-list > li .steps-title")).toHaveText([...titles]);
      // Each step: a title of three to six words and one sentence.
      for (const t of await texts(fig.locator(".steps-list > li .steps-title"))) expect(t.split(/\s+/).length, t).toBeLessThanOrEqual(6);
      for (const t of await texts(fig.locator(".steps-list > li .steps-text"))) expect(t.replace(/\.$/, ""), t).not.toMatch(/[.!?]\s/);
      // One drawing with a full text alternative; nothing focusable inside it.
      const img = fig.locator("[role='img']");
      await expect(img).toHaveCount(1);
      expect(((await img.getAttribute("aria-label")) ?? "").length).toBeGreaterThan(400);
      await expect(fig.locator("[role='img'] :is(a, button, input, select, textarea, summary, [tabindex])")).toHaveCount(0);
      // Every source link is a permalink into the pinned repository, and the caption ends with one.
      const hrefs = await fig.locator("figcaption a, .chp-src a").evaluateAll((as) => as.map((a) => a.getAttribute("href") ?? ""));
      expect(hrefs.length).toBeGreaterThanOrEqual(7);
      for (const href of hrefs) expect(PINNED.test(href) || href === "/baseline/", href).toBe(true);
      expect(await fig.locator("figcaption").evaluate((c) => { const last = c.lastElementChild; return last?.tagName === "A" && (c.textContent ?? "").trim().endsWith(`${(last.textContent ?? "").trim()}.`); })).toBe(true);
      // The toy is labelled as a toy, with the real parameters beside it.
      await expect(fig.locator(".chw-toy")).toContainText("Drawn small");
      await expect(fig.locator(".chp-h")).toContainText("In SHRINCS");
    }
  }
  // The script changes classes and attributes only: no style attribute anywhere (CSP: style-src 'self').
  await expect(page.locator("figure [style]")).toHaveCount(0);
  // The pattern is assembled from pieces so that this file does not itself contain the word.
  const banned = new RegExp(`${["quan", "tum"].join("")}|\\b${["p", "qc"].join("")}\\b`, "i");
  expect(await page.content()).not.toMatch(banned);
  // Wording the fact sheet rules out for reuse: the sources say forgery, not a revealed key.
  expect(await page.locator("main").innerText()).not.toMatch(/(reveals?|leaks?) the (secret|private) key|private key/i);
});

test("the chain figure draws the specification's example: digits 3 1 0 2, one revealed value per chain, 0 2 3 1 hashes", async ({ page }) => {
  await page.goto(ROUTE);
  const fig = page.locator(CHAIN);
  const squares = fig.locator(".chg-c");
  await expect(squares).toHaveCount(16);
  await expect(fig.locator(".chg-c .chg-sq--secret")).toHaveCount(4);
  // Revealed (accent) squares: chain 1 row 3, chain 2 row 1, chain 3 row 0, chain 4 row 2, each showing its digit.
  const revealed = await squares.evaluateAll((els) => els.map((e, i) => (e.querySelector(".fa-node--key") ? `${i}:${e.querySelector(".fa-node--key")!.textContent}` : "")).filter(Boolean));
  expect(revealed).toEqual([`${at(1, 3)}:3`, `${at(4, 2)}:2`, `${at(2, 1)}:1`, `${at(3, 0)}:0`]);
  // Computed by the verifier: every square above a revealed one, 0 + 2 + 3 + 1 of them; all four tips are compared.
  await expect(fig.locator(".chg-c .fa-node--path")).toHaveCount(6);
  await expect(fig.locator(".chg-c .fa-node--ok")).toHaveCount(4);
  await expect(fig.locator(".chg-a .chg-arrow--lit")).toHaveCount(6);
  expect(await texts(fig.locator(".chg-k"))).toEqual(["0", "2", "3", "1"]);
  expect(await texts(fig.locator(".chg-v--bits"))).toEqual(["11", "01", "00", "10"]);
  // Rows under the chains: digits, the signature's four values, the raised digits; totals 6 and 7.
  const values = await texts(fig.locator(".chg-v:not(.chg-v--bits):not(.chg-vt)"));
  expect(values).toEqual(["3", "1", "0", "2", "3", "1", "0", "2", "3", "2", "0", "2"]);
  expect(await texts(fig.locator(".chg-vt"))).toEqual(["6", "7"]);
  // The one raised digit is ringed, like the one square it needs (chain 2, row 2).
  await expect(fig.locator(".chg-d.is-ring")).toHaveText("2");
  expect(await squares.evaluateAll((els) => els.map((e, i) => (e.querySelector(".chg-ring") ? i : -1)).filter((i) => i >= 0))).toEqual([at(2, 2)]);
  await expect(fig.locator(".chg-a .chg-arrow--ink")).toHaveCount(1);
  await expect(fig.locator(".chg-rule")).toHaveText("Digits must add up to 6: 3 + 1 + 0 + 2 = 6, accepted. 3 + 2 + 0 + 2 = 7, rejected.");
  // The real parameters, beside the toy.
  const panel = fig.locator(".chp");
  for (const s of ["32 chains", "Digits 0 to 15, 4 bits each", "15 hashes from secret to tip (computed", "16 bytes", "Total 240", "514 bytes", "35 in all"]) await expect(panel).toContainText(s);
  await expect(panel.locator(".chp-row")).toHaveCount(9);
  await expect(fig.locator("figcaption")).toContainText("Redrawn from the specification's example");
});

test("the reuse figure: two signatures, the pooled squares, a third message with the same total, and the counts", async ({ page }) => {
  await page.goto(ROUTE);
  const fig = page.locator(REUSE);
  const squares = fig.locator(".chg-c");
  await expect(squares).toHaveCount(16);
  const marks = await squares.evaluateAll((els) => els.map((e) => [...e.querySelectorAll(".fa-node--key")].map((k) => k.textContent).join("+")));
  const want = Array.from({ length: 16 }, () => "");
  for (const [c, r] of [[1, 3], [2, 1], [3, 0], [4, 2]] as const) want[at(c, r)] = "1st";
  for (const [c, r] of [[1, 0], [2, 3], [3, 3], [4, 0]] as const) want[at(c, r)] = "2nd";
  expect(marks).toEqual(want);
  const idx = (sel: string) => squares.evaluateAll((els, s) => els.map((e, i) => (e.querySelector(s) ? i : -1)).filter((i) => i >= 0), sel);
  const sorted = (cells: (readonly [number, number])[]) => cells.map(([c, r]) => at(c, r)).sort((a, b) => a - b);
  expect(await idx(".fa-node--path")).toEqual(sorted([[1, 1], [1, 2], [2, 2], [3, 1], [3, 2], [4, 1], [4, 3]]));
  expect(await idx(".chg-ring")).toEqual(sorted([[1, 1], [2, 2], [3, 2], [4, 1]]));
  // The one secret value neither signature revealed is chain 2's.
  expect(await squares.evaluateAll((els) => els.map((e, i) => (e.querySelector(".chg-sq--secret") && !e.querySelector(".fa-node--key") ? i : -1)).filter((i) => i >= 0))).toEqual([at(2, 0)]);
  // Hashes: 1 + 1 + 2 + 1 by the observer, then 2 + 1 + 1 + 2 by the verifier; one arrow (below chain 2's first value) is never used.
  await expect(fig.locator(".chg-a .chg-arrow--ink")).toHaveCount(5);
  await expect(fig.locator(".chg-a .chg-arrow--lit")).toHaveCount(6);
  await expect(fig.locator(".chg-a svg")).toHaveCount(12);
  // The table: three messages with one total, the lowest rows, the hashes, and where each starting value came from.
  const sum = (xs: string[]) => xs.reduce((s, x) => s + Number(x), 0);
  const v = await texts(fig.locator(".chg-v:not(.chg-vt)"));
  const rows = [0, 1, 2, 3, 4, 5].map((i) => v.slice(4 * i, 4 * i + 4));
  expect(rows[0]).toEqual(["3", "1", "0", "2"]);
  expect([sum(rows[0]!), sum(rows[1]!), sum(rows[3]!)]).toEqual([6, 6, 6]);
  expect(rows[2]).toEqual(rows[0]!.map((a, c) => String(Math.min(Number(a), Number(rows[1]![c])))));
  expect(rows[4]).toEqual(rows[3]!.map((t, c) => String(Number(t) - Number(rows[2]![c]))));
  expect(rows[5]).toEqual(["2nd", "1st", "1st", "2nd"]);
  expect(await texts(fig.locator(".chg-vt"))).toEqual(["6", "6", "6"]);
  await expect(fig.locator(".chg-rule")).toContainText("44 sets of digits add up to 6");
  await expect(fig.locator(".chg-rule")).toContainText("32 of the other 42 can be forged; from one signature, none");
  await expect(fig.locator(".chg-rule")).toContainText("Counted for this drawing");
  await expect(fig.locator(".chp-row")).toHaveCount(5);
  // The forgery is not drawn as a passed check: no green anywhere in this figure.
  await expect(fig.locator(".fa-node--ok, .fig-sw--ok, .chg-eq")).toHaveCount(0);
});

test("no JavaScript: both figures show their final picture and list every step", async ({ page, javaScriptEnabled }) => {
  test.skip(javaScriptEnabled, "no-JS project only");
  await page.goto(ROUTE);
  for (const [id, count] of [[CHAIN, 8], [REUSE, 6]] as const) {
    const fig = page.locator(id);
    await expect(fig).not.toHaveAttribute("data-steps-ready", /.*/);
    await expect(fig).toHaveAttribute("data-step", String(count));
    const items = fig.locator(".steps-list > li");
    await expect(items).toHaveCount(count);
    for (let i = 0; i < count; i++) await expect(items.nth(i)).toBeVisible();
    await expect(fig.locator("[data-steps-controls]")).toBeHidden();
    await expect(fig.locator(".is-wait, .is-on, .is-past")).toHaveCount(0);
    const parts = await fig.locator("[data-on]").evaluateAll((els) => els.map((e) => { const s = getComputedStyle(e); return `${s.opacity} ${s.visibility}`; }));
    expect(parts.length).toBeGreaterThan(20);
    expect(new Set(parts)).toEqual(new Set(["1 visible"]));
  }
  // The last layer of a square is the one on top: the tips are green, the forged squares ringed, the fixed-total row lit.
  await expect(page.locator(`${CHAIN} .chg-eq`)).toBeVisible();
  await expect(page.locator(`${CHAIN} .chg-tag--no`)).toBeVisible();
  const accent = await page.locator(`${CHAIN} .fig-sw--key`).evaluate((e) => getComputedStyle(e).backgroundColor);
  await expect(page.locator(`${CHAIN} .chp-row.steps-box`)).toHaveCSS("border-top-color", accent);
  await expect(page.locator(`${REUSE} .chg-acc`)).toBeVisible();
  await expect(page.locator(`${REUSE} .chg-ring`).first()).toBeVisible();
});

test("chain figure, step by step: secrets, chains, digits, revealed, climb, match, the higher digits, the fixed total", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  const problems = await withCsp(page);
  await still(page);
  const fig = page.locator(CHAIN);
  const cells = fig.locator(".chg-c");
  await expect(fig).toHaveAttribute("data-steps-ready", "");
  await expect(fig).toHaveAttribute("data-step", "1");
  // 1: only the secret values are drawn in full. The chains wait, dimmed; nothing else is shown yet.
  await expect(fig.locator(".chg-sq--secret.is-on")).toHaveCount(4);
  await expect(cells.nth(at(1, 3)).locator(".chg-sq").first()).toHaveCSS("opacity", "0.3");
  expect(await shown(fig.locator(".chg-ov, .chg-ring, .chg-v, .chg-k, .chg-x [data-on], .chg-sub, .chg-rule, .chg-arrow--lit, .chg-arrow--ink"))).toBe(0);
  await expect(fig.locator(".steps-list > li.is-current .steps-title")).toHaveText(CHAIN_TITLES[0]!);
  // 2: the chains and the public-key label.
  await goTo(fig, 2);
  await expect(cells.nth(at(1, 3)).locator(".chg-sq").first()).toHaveCSS("opacity", "1");
  await expect(fig.locator(".chg-c .chg-sq:not(.chg-ov).is-wait")).toHaveCount(0);
  expect(await shown(fig.locator(".chg-ov, .chg-v"))).toBe(0);
  // 3: message bits and digits; no signature yet.
  await goTo(fig, 3);
  expect(await shown(fig.locator(".chg-v"))).toBe(8);
  expect(await shown(fig.locator(".chg-c .fa-node--key"))).toBe(0);
  // 4: one revealed value per chain, and the signature row.
  await goTo(fig, 4);
  expect(await shown(fig.locator(".chg-c .fa-node--key"))).toBe(4);
  expect(await shown(fig.locator(".chg-v--sq"))).toBe(4);
  expect(await shown(fig.locator(".chg-c .fa-node--path, .chg-arrow--lit, .chg-k"))).toBe(0);
  // 5: the verifier's hashes.
  await goTo(fig, 5);
  expect(await shown(fig.locator(".chg-c .fa-node--path"))).toBe(6);
  expect(await shown(fig.locator(".chg-arrow--lit"))).toBe(6);
  expect(await shown(fig.locator(".chg-k"))).toBe(4);
  expect(await shown(fig.locator(".chg-c .fa-node--ok, .chg-eq"))).toBe(0);
  // 6: the comparison.
  await goTo(fig, 6);
  expect(await shown(fig.locator(".chg-c .fa-node--ok"))).toBe(4);
  await expect(fig.locator(".chg-eq")).toHaveCSS("visibility", "visible");
  expect(await shown(fig.locator(".chg-ring, .chg-arrow--ink, .chg-sub"))).toBe(0);
  // 7: one more hash gives higher digits. The totals are not shown yet.
  await goTo(fig, 7);
  expect(await shown(fig.locator(".chg-ring, .chg-arrow--ink, .chg-sub"))).toBe(3);
  expect(await shown(fig.locator(".chg-v"))).toBe(16);
  expect(await shown(fig.locator(".chg-vt, .chg-tag, .chg-rule, .chg-ht"))).toBe(0);
  await expect(fig.locator(".chp-row.steps-box")).toHaveClass(/is-wait/);
  await expect(fig.locator(".chp-row.steps-box")).toHaveCSS("opacity", "1"); // data-on-keep: it only lights up
  // 8: totals, verdicts, the rule, and the matching row of the panel.
  await goTo(fig, 8);
  expect(await shown(fig.locator(".chg-vt, .chg-tag, .chg-rule, .chg-ht"))).toBe(6);
  await expect(fig.locator(".chp-row.steps-box")).toHaveClass(/is-on/);
  await expect(fig.locator(".is-wait")).toHaveCount(0);
  await expect(fig.locator("[data-steps-next]")).toHaveAttribute("aria-disabled", "true");
  // The other figures did not move.
  await expect(page.locator(REUSE)).toHaveAttribute("data-step", "1");
  expect(problems).toEqual([]);
});

test("reuse figure, step by step: one signature, a second, the pool, the target, the observer's hashes, accepted", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  const problems = await withCsp(page);
  await still(page);
  const fig = page.locator(REUSE);
  const key = fig.locator(".chg-c .fa-node--key");
  await expect(fig).toHaveAttribute("data-step", "1");
  // 1: the whole key is drawn; the first signature's four squares and its row of digits are there from the start.
  await expect(fig.locator(".chg-c .chg-sq:not(.chg-ov)[data-on]")).toHaveCount(0);
  expect(await shown(key)).toBe(4);
  expect(await shown(fig.locator(".chg-v:not(.chg-vt)"))).toBe(4);
  expect(await shown(fig.locator(".chg-c .fa-node--path, .chg-ring, .chg-a .chg-arrow--ink, .chg-a .chg-arrow--lit, .chg-acc, .chg-rule"))).toBe(0);
  await goTo(fig, 2);
  expect(await shown(key)).toBe(8);
  expect(await shown(fig.locator(".chg-v:not(.chg-vt)"))).toBe(8);
  await goTo(fig, 3);
  expect(await shown(fig.locator(".chg-c .fa-node--path"))).toBe(7);
  expect(await shown(fig.locator(".chg-ring"))).toBe(0);
  await goTo(fig, 4);
  expect(await shown(fig.locator(".chg-ring"))).toBe(4);
  expect(await shown(fig.locator(".chg-a .chg-arrow--ink"))).toBe(0);
  await goTo(fig, 5);
  expect(await shown(fig.locator(".chg-a .chg-arrow--ink"))).toBe(5);
  expect(await shown(fig.locator(".chg-a .chg-arrow--lit, .chg-acc, .chg-rule"))).toBe(0);
  expect(await shown(fig.locator(".chg-v:not(.chg-vt)"))).toBe(24);
  await goTo(fig, 6);
  expect(await shown(fig.locator(".chg-a .chg-arrow--lit"))).toBe(6);
  await expect(fig.locator(".chg-acc")).toHaveCSS("visibility", "visible");
  await expect(fig.locator(".chg-acc")).toHaveText("equals the public key: accepted");
  await expect(fig.locator(".chg-rule")).toHaveCSS("visibility", "visible");
  await expect(fig.locator(".is-wait")).toHaveCount(0);
  // Back works too, and the arrow keys.
  await fig.locator("[data-steps-prev]").click();
  await expect(fig).toHaveAttribute("data-step", "5");
  await expect(fig.locator(".chg-acc")).toHaveCSS("visibility", "hidden");
  await fig.locator("[data-steps-prev]").focus();
  await page.keyboard.press("ArrowRight");
  await expect(fig).toHaveAttribute("data-step", "6");
  expect(problems).toEqual([]);
});

test("playback: the first figure starts by itself, takes 3.2 seconds a step and stops at the last; hashing climbs a chain", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.clock.install();
  await page.goto(ROUTE);
  const fig = page.locator(CHAIN);
  await expect(fig).toHaveAttribute("data-playing", "true");
  await expect(fig).toHaveAttribute("data-step", "1");
  await page.clock.runFor(STEP_MS - 200);
  await expect(fig).toHaveAttribute("data-step", "1");
  await page.clock.runFor(200);
  await expect(fig).toHaveAttribute("data-step", "2");
  await page.clock.runFor(STEP_MS * 6);
  await expect(fig).toHaveAttribute("data-step", "8");
  await expect(fig).toHaveAttribute("data-playing", "false");
  await page.clock.runFor(STEP_MS * 3); // no loop
  await expect(fig).toHaveAttribute("data-step", "8");
  await expect(page.locator(REUSE)).toHaveAttribute("data-step", "1"); // below the fold: it waits
  // Within one step, parts higher up a chain arrive later: chain 3 climbs three rows.
  const delays = await fig.locator(".chg-c").nth(at(3, 3)).locator(".fa-node--path").evaluate((e) => getComputedStyle(e).transitionDelay.split(",")[0]!.trim());
  const first = await fig.locator(".chg-c").nth(at(3, 1)).locator(".fa-node--path").evaluate((e) => getComputedStyle(e).transitionDelay.split(",")[0]!.trim());
  expect(parseFloat(delays)).toBeGreaterThan(parseFloat(first));
  expect(parseFloat(delays)).toBeLessThanOrEqual(0.35);
});

for (const width of [390, 320] as const) {
  test(`phone, ${width}px: nothing scrolls sideways or leaves its figure, text is 13px or more, chains keep their columns`, async ({ page, javaScriptEnabled }) => {
    await page.emulateMedia({ reducedMotion: "reduce" });
    await page.setViewportSize({ width, height: 844 });
    await page.goto(ROUTE);
    const m = await page.evaluate(() => {
      const drawn = (el: Element) => { const s = getComputedStyle(el); const r = el.getBoundingClientRect(); return s.display !== "none" && r.width > 1 && r.height > 1; };
      const all = [...document.querySelectorAll("figure.fig *")].filter(drawn);
      const withText = all.filter((el) => [...el.childNodes].some((n) => n.nodeType === 3 && (n.textContent ?? "").trim() !== ""));
      return {
        doc: document.documentElement.scrollWidth,
        win: window.innerWidth,
        outside: all.filter((el) => { const r = el.getBoundingClientRect(); const f = el.closest("figure")!.getBoundingClientRect(); return r.right > f.right + 0.5 || r.left < f.left - 0.5; }).map((el) => el.className.toString()),
        small: withText.filter((el) => parseFloat(getComputedStyle(el).fontSize) < 13).map((el) => `${el.className.toString()}: ${getComputedStyle(el).fontSize}`),
        columns: [...document.querySelectorAll("#fig-chain-steps .chg-c, #fig-reuse .chg-c")].map((el) => Math.round(el.getBoundingClientRect().width)),
        // Chain labels must not run into each other.
        heads: [...document.querySelectorAll("#fig-chain-steps .chg-h")].filter(drawn).map((el) => { const r = el.getBoundingClientRect(); return el.scrollWidth <= Math.ceil(r.width) + 1; }),
      };
    });
    expect(m.doc).toBeLessThanOrEqual(m.win);
    expect(m.outside).toEqual([]);
    expect(m.small).toEqual([]);
    expect(Math.min(...m.columns)).toBeGreaterThanOrEqual(width >= 390 ? 44 : 36);
    expect(m.heads.every(Boolean)).toBe(true);
    if (!javaScriptEnabled) return;
    const boxes = await page.locator(`${CHAIN} .steps-ctl .fig-btn:visible`).evaluateAll((els) => els.map((e) => { const r = e.getBoundingClientRect(); return { w: r.width, h: r.height }; }));
    expect(boxes.length).toBe(2); // Back and Next (reduced motion hides Play)
    for (const b of boxes) { expect(b.h).toBeGreaterThanOrEqual(44); expect(b.w).toBeGreaterThanOrEqual(44); }
  });
}

for (const scheme of ["dark", "light"] as const) {
  test(`a11y (axe), ${scheme}: both figures at the first step and at the last`, async ({ page, javaScriptEnabled }) => {
    test.skip(!javaScriptEnabled, "axe needs page scripts");
    await page.emulateMedia({ colorScheme: scheme, reducedMotion: "reduce" });
    await page.addInitScript((t) => { try { window.localStorage.setItem("shrincs-theme", t); } catch { /* storage unavailable */ } }, scheme);
    await page.goto(ROUTE);
    const scan = async () => {
      const r = await new AxeBuilder({ page }).withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"]).analyze();
      return r.violations.filter((v) => v.impact === "serious" || v.impact === "critical").map((v) => `${v.id}: ${v.nodes.slice(0, 3).map((n) => n.target.join(" ")).join(", ")}`);
    };
    await expect(page.locator(CHAIN)).toHaveAttribute("data-step", "1");
    expect(await scan()).toEqual([]);
    await goTo(page.locator(CHAIN), 8);
    await goTo(page.locator(REUSE), 6);
    expect(await scan()).toEqual([]);
  });
}
