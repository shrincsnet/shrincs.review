import AxeBuilder from "@axe-core/playwright";
import { expect, test, type Locator } from "@playwright/test";

// The figs-b figures of the "What is SHRINCS?" primer (FigKeys, FigTwoPaths, FigSignTx), checked on their demo
// page. They are static: every test here also runs in the no-JS project, except the axe scans (axe needs scripts).
const DEMO = "/shrincs/figs-b/";
const FIGS = ["fig-keys", "fig-two-paths", "fig-sign-tx"];

/** Rendered size of every visible text node in the figure, with SVG text scaled by its drawing's scale. */
const textSizes = (fig: Locator) => fig.evaluate((el) => {
  const out: { px: number; text: string }[] = [];
  const walk = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
  while (walk.nextNode()) {
    const node = walk.currentNode;
    const parent = node.parentElement;
    if (!parent || !(node.textContent ?? "").trim()) continue;
    const cs = getComputedStyle(parent);
    const box = parent.getBoundingClientRect();
    if (cs.display === "none" || cs.visibility === "hidden" || box.width === 0 || box.width <= 1 && box.height <= 1) continue;
    let px = parseFloat(cs.fontSize);
    const svg = parent.closest("svg");
    if (svg && svg.viewBox.baseVal && svg.viewBox.baseVal.width) px *= svg.getBoundingClientRect().width / svg.viewBox.baseVal.width;
    out.push({ px, text: (node.textContent ?? "").trim().slice(0, 30) });
  }
  return out;
});

test("demo page: noindex, one h1, three figures in the shared frame", async ({ page }) => {
  const res = await page.goto(DEMO);
  expect(res?.status()).toBe(200);
  await expect(page).toHaveTitle("Figures · shrincs.review");
  await expect(page.locator("meta[name='robots']")).toHaveAttribute("content", "noindex, nofollow");
  await expect(page.locator("h1")).toHaveCount(1);
  for (const id of FIGS) {
    const fig = page.locator(`figure#${id}`);
    await expect(fig).toHaveClass(/\bfig\b/);
    await expect(fig).toHaveAttribute("aria-labelledby", `${id}-cap`);
    await expect(fig.locator(".fig-title")).toContainText(/^Fig\. B\d · /);
    // The caption ends with a source link.
    const cap = fig.locator(`figcaption#${id}-cap`);
    await expect(cap).toHaveCount(1);
    expect(await cap.evaluate((c) => c.lastElementChild?.tagName === "A" && (c.textContent ?? "").trim().endsWith("."))).toBe(true);
  }
});

test("every drawing has role=img and a text alternative that says what it shows", async ({ page }) => {
  await page.goto(DEMO);
  for (const id of FIGS) {
    const drawings = page.locator(`#${id} .fig-body [role='img']`);
    expect(await drawings.count()).toBeGreaterThan(0);
    for (const label of await drawings.evaluateAll((els) => els.map((e) => e.getAttribute("aria-label") ?? ""))) {
      expect(label.length, label).toBeGreaterThan(80);
    }
    // No focusable element is hidden inside a drawing.
    await expect(page.locator(`#${id} [role='img'] :is(a, button, input, select, [tabindex])`)).toHaveCount(0);
  }
  await expect(page.locator("#fig-keys [role='img']")).toHaveAttribute("aria-label", /48-byte SHRINCS public key.*pk_seed.*sl_root.*sf_root/);
  await expect(page.locator("#fig-two-paths [role='img']")).toHaveAttribute("aria-label", /Stateful path.*Stateless path.*548 bytes.*5,777 bytes/);
  // The signing sequence is a real ordered list of six steps, each with its own drawing.
  await expect(page.locator("#fig-sign-tx ol.fbt-steps > li")).toHaveCount(6);
  await expect(page.locator("#fig-sign-tx ol.fbt-steps > li > [role='img']")).toHaveCount(6);
});

test("the figures state the specification's numbers", async ({ page }) => {
  await page.goto(DEMO);
  const keys = page.locator("#fig-keys");
  await expect(keys.locator(".fbk-bar .fbk-off")).toHaveText(["0", "16", "32", "48"]);
  await expect(keys.locator(".fbk-bar .fb-name")).toHaveText(["pk_seed", "sl_root", "sf_root"]);
  await expect(keys.locator(".fbk-sbar .fbk-off")).toHaveText(["0", "16", "32", "48", "64", "66", "82"]);
  await expect(keys.locator(".fbk-sbar .fb-name")).toHaveText(["sk_seed", "sk_prf", "pk_seed", "sl_root", "sf_structure", "sf_root"]);

  const paths = page.locator("#fig-two-paths");
  await expect(paths.locator(".fbp-row-v")).toHaveText(["548", "about 1,563", "4,619", "5,777"]);
  // The bars are to scale: each is drawn in a 5,777-unit-wide box at its own byte count.
  const bars = await paths.locator("svg.fbp-bar").evaluateAll((svgs) => svgs.map((s) => ({
    box: s.getAttribute("viewBox"), stretch: s.getAttribute("preserveAspectRatio"), fill: s.querySelector(".fbp-bar-fill")?.getAttribute("width"),
  })));
  expect(bars.map((b) => b.fill)).toEqual(["548", "1563", "4619", "5777"]);
  for (const b of bars) expect(b).toMatchObject({ box: "0 0 5777 10", stretch: "none" });
  const widths = await paths.locator("svg.fbp-bar .fbp-bar-fill").evaluateAll((rects) => rects.map((r) => r.getBoundingClientRect().width));
  expect(widths[0]! / widths[3]!).toBeCloseTo(548 / 5777, 2);
  expect(widths[2]! / widths[3]!).toBeCloseTo(4619 / 5777, 2);
  await expect(paths.locator(".fig-readout")).toContainText("lost, uncertain or reset");

  const tx = page.locator("#fig-sign-tx");
  await expect(tx.locator(".fbt-f--total .fbt-f-b")).toHaveText(["548 to 4,619", "5,777"]);
  await expect(tx.locator(".fbt-step").nth(2)).toContainText("before the signature is returned");
  await expect(tx.locator(".fbt-pk-hit")).toHaveText(["sf_root", "sl_root"]);
});

test("no forbidden word, and every source link is a pinned permalink, AGENTS.md or an internal page", async ({ page }) => {
  await page.goto(DEMO);
  const main = page.locator("main#main");
  // Nowhere in the HTML: not in text, attributes, link targets or comments.
  expect(await page.content()).not.toMatch(/quantum|pqc/i);
  expect(await main.innerText()).not.toMatch(/quantum|\bPQC\b/i);
  for (const label of await main.locator("[aria-label]").evaluateAll((els) => els.map((e) => e.getAttribute("aria-label") ?? ""))) {
    expect(label).not.toMatch(/quantum|\bPQC\b/i);
  }
  const hrefs = await main.locator("figure a").evaluateAll((as) => as.map((a) => a.getAttribute("href") ?? ""));
  expect(hrefs.length).toBeGreaterThan(10);
  for (const href of hrefs) {
    const pinned = /^https:\/\/github\.com\/[^/]+\/[^/]+\/blob\/[0-9a-f]{40}\/[^#]+(#[a-z0-9_-]+)?$/.test(href);
    const agents = /^https:\/\/github\.com\/[^/]+\/[^/]+\/blob\/main\/AGENTS\.md#[a-z0-9-]+$/.test(href);
    const internal = href.startsWith("/") && !href.startsWith("//");
    expect(pinned || agents || internal, href).toBe(true);
    expect(href).not.toContain("bitcoin/bips");
  }
});

test("no inline styles or scripts, and no script at all is needed", async ({ page }) => {
  await page.goto(DEMO);
  const html = await page.content();
  expect(html).not.toMatch(/\sstyle="/);
  expect(html).not.toMatch(/<style[\s>]/);
  expect(html).not.toMatch(/<script(?![^>]*\bsrc=)[^>]*>/);
  await expect(page.locator("script[src*='shrincs-']")).toHaveCount(0);
});

// 390px is the phone width the figures are designed for; the drawings keep their text at 11px or more down to 360px.
// At 320px nothing may overflow, but the two tree drawings are allowed to shrink further.
for (const width of [1440, 820, 390, 360, 320]) {
  test(`at ${width}px: nothing scrolls sideways${width >= 360 ? ", text is at least 11px" : ""}`, async ({ page }) => {
    await page.setViewportSize({ width, height: 900 });
    await page.goto(DEMO);
    expect(await page.evaluate(() => document.documentElement.scrollWidth - window.innerWidth)).toBeLessThanOrEqual(0);
    for (const id of FIGS) {
      const fig = page.locator(`#${id}`);
      // Nothing inside the figure sticks out of it, and nothing scrolls inside it either.
      const outside = await fig.evaluate((el) => {
        const frame = el.getBoundingClientRect();
        return [...el.querySelectorAll("*")].filter((c) => {
          const r = c.getBoundingClientRect();
          return r.width > 0 && (r.right > frame.right + 0.5 || r.left < frame.left - 0.5 || c.scrollWidth > c.clientWidth + 1 && getComputedStyle(c).overflowX !== "visible");
        }).map((c) => `${c.tagName.toLowerCase()}.${c.getAttribute("class") ?? ""}`).slice(0, 5);
      });
      expect(outside, `${id} at ${width}px`).toEqual([]);
      if (width >= 360) expect((await textSizes(fig)).filter((t) => t.px < 11), `${id} at ${width}px`).toEqual([]);
    }
  });
}

test("the two keys sit side by side in a wide figure and stack in a narrow one", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto(DEMO);
  const tops = () => page.locator("#fig-keys .fbk-key").evaluateAll((els) => els.map((e) => Math.round(e.getBoundingClientRect().top)));
  const wide = await tops();
  expect(wide).toHaveLength(2);
  if (await page.locator("#fig-keys").evaluate((f) => f.getBoundingClientRect().width >= 1120)) expect(wide[0]).toBe(wide[1]);
  await page.setViewportSize({ width: 390, height: 844 });
  const narrow = await tops();
  expect(narrow[1]!).toBeGreaterThan(narrow[0]!);
  // Two paths: side by side when wide, stacked on a phone.
  const cols = () => page.locator("#fig-two-paths .fbp-col").evaluateAll((els) => els.map((e) => Math.round(e.getBoundingClientRect().left)));
  const stacked = await cols();
  expect(stacked[0]).toBe(stacked[1]);
  await page.setViewportSize({ width: 1440, height: 900 });
  const side = await cols();
  expect(side[1]!).toBeGreaterThan(side[0]!);
});

for (const theme of ["dark", "light"]) {
  test(`a11y ${theme}: no serious axe violations on the figures`, async ({ page, javaScriptEnabled }) => {
    test.skip(!javaScriptEnabled, "axe needs page scripts");
    await page.addInitScript((t) => { try { window.localStorage.setItem("shrincs-theme", t); } catch { /* storage unavailable */ } }, theme);
    await page.goto(DEMO);
    await expect(page.locator("html")).toHaveAttribute("data-theme", theme);
    const r = await new AxeBuilder({ page }).include("main#main").withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"]).analyze();
    const bad = r.violations.filter((v) => v.impact === "serious" || v.impact === "critical");
    expect(bad.map((v) => `${v.id}: ${v.nodes.slice(0, 3).map((n) => n.target.join(" ")).join(", ")}`)).toEqual([]);
  });
}
