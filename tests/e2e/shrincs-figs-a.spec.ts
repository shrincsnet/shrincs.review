import AxeBuilder from "@axe-core/playwright";
import { expect, test } from "@playwright/test";

// The three primer figures built by the figs-a agent (site/src/components/shrincs/Fig{OneTime,Merkle,Timeline}.astro),
// checked on their demo page (site/src/pages/shrincs/figs-a.astro). The figures are static, so every test here also
// runs in the no-JavaScript project. If the demo page is removed once the figures are on /shrincs/, point ROUTE at
// that page (and drop the "demo page" test) or delete this file together with it.
const ROUTE = "/shrincs/figs-a/";
const FIGS = ["fig-one-time", "fig-merkle", "fig-timeline"] as const;
const PINNED_SPEC = /^https:\/\/github\.com\/[A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+\/blob\/[0-9a-f]{40}\/SHRINCS\.md#[a-z0-9_-]+$/;

test("demo page: one h1, noindex, and the three figures numbered by the page", async ({ page }) => {
  const res = await page.goto(ROUTE);
  expect(res?.status()).toBe(200);
  await expect(page.locator("h1")).toHaveText("Figures");
  await expect(page).toHaveTitle(/^Figures/);
  await expect(page.locator("meta[name='robots']")).toHaveAttribute("content", "noindex, nofollow");
  for (const [i, id] of FIGS.entries()) await expect(page.locator(`figure#${id} .fig-title`)).toContainText(`Fig. ${i + 1} ·`);
});

test("each figure: drawings are images with a text alternative, the caption ends in a pinned source link", async ({ page }) => {
  await page.goto(ROUTE);
  for (const id of FIGS) {
    const fig = page.locator(`figure#${id}`);
    await expect(fig).toHaveAttribute("aria-labelledby", `${id}-cap`);
    const imgs = fig.locator("[role='img']");
    expect(await imgs.count(), id).toBeGreaterThan(0);
    for (const alt of await imgs.evaluateAll((els) => els.map((e) => e.getAttribute("aria-label") ?? ""))) expect(alt.length, `${id}: ${alt}`).toBeGreaterThan(60);
    // Children of role="img" are presentational: nothing focusable may sit inside one.
    await expect(fig.locator("[role='img'] :is(a, button, input, select, textarea, summary, [tabindex])")).toHaveCount(0);
    const hrefs = await fig.locator("figcaption a").evaluateAll((as) => as.map((a) => a.getAttribute("href") ?? ""));
    expect(hrefs.length, id).toBeGreaterThan(0);
    for (const href of hrefs) expect(PINNED_SPEC.test(href) || href === "/baseline/", `${id}: ${href}`).toBe(true);
    // No inline styles (CSP: style-src 'self').
    await expect(fig.locator("[style]")).toHaveCount(0);
  }
  await expect(page.locator("figure#fig-one-time figcaption")).toContainText("Redrawn from the specification");
  await expect(page.locator("figure#fig-merkle figcaption")).toContainText("Redrawn from the specification");
});

test("the banned word appears nowhere on the page", async ({ page }) => {
  await page.goto(ROUTE);
  // The pattern is assembled from pieces so that this file does not itself contain the word.
  const banned = new RegExp(`${["quan", "tum"].join("")}|\\b${["p", "qc"].join("")}\\b`, "i");
  expect(banned.test("Post-Quan" + "tum") && banned.test("a PQ" + "C leaf") && !banned.test("post elliptic curve cryptography")).toBe(true);
  expect(await page.content()).not.toMatch(banned);
});

test("one-time signature: four steps, the specification's digits, and a reuse example that obeys the digit rule", async ({ page }) => {
  await page.goto(ROUTE);
  const steps = page.locator("#fig-one-time .ots-step");
  await expect(steps).toHaveCount(4);
  const digits = (step: number) => steps.nth(step).locator(".ots-d").evaluateAll((els) => els.map((e) => Number(e.textContent)));
  expect(await digits(1)).toEqual([3, 1, 0, 2]); // the message in the specification's figure
  const rows = await digits(3);
  const [a, b, forged] = [rows.slice(0, 4), rows.slice(4, 8), rows.slice(8, 12)];
  const sum = (xs: number[]) => xs.reduce((s, x) => s + x, 0);
  expect(a).toEqual([3, 1, 0, 2]);
  expect([sum(b), sum(forged)]).toEqual([sum(a), sum(a)]);
  expect(forged).not.toEqual(a);
  expect(forged).not.toEqual(b);
  forged.forEach((f, c) => expect(f, `chain ${c}`).toBeGreaterThanOrEqual(Math.min(a[c]!, b[c]!)));
  // Sign: one revealed value per chain. Verify: all four chain ends match the public key. Reuse: four forged values.
  await expect(steps.nth(1).locator(".fa-node--key")).toHaveCount(4);
  await expect(steps.nth(2).locator(".fa-node--ok")).toHaveCount(4);
  await expect(steps.nth(3).locator(".fa-node.is-ring")).toHaveCount(4);
});

test("Merkle tree: eight leaves, one signing leaf, three numbered sibling hashes, a two-node path and a verified root", async ({ page }) => {
  await page.goto(ROUTE);
  const tree = page.locator("#fig-merkle .mkt-tree");
  await expect(tree.locator(".fa-node")).toHaveCount(15);
  await expect(page.locator("#fig-merkle .mkt-ll")).toHaveText(["#0", "#1", "#2", "#3", "#4", "#5", "#6", "#7"]);
  await expect(tree.locator(".fa-node--key")).toHaveCount(1);
  await expect(tree.locator(".fa-node--auth")).toHaveText(["3", "2", "1"]); // top-down in the markup; 1 is the leaf's own sibling
  await expect(tree.locator(".fa-node--path")).toHaveCount(2);
  await expect(tree.locator(".fa-node--ok")).toHaveCount(1);
  await expect(tree.locator(".fa-node--spent")).toHaveCount(2);
  await expect(page.locator("#fig-merkle .mkt-st")).toHaveText(["spent", "signs", "not used yet"]);
});

test("timeline: six dated points in order, wide layout across and narrow layout down", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto(ROUTE);
  const years = page.locator("#fig-timeline .tln-year");
  await expect(years).toHaveText(["1979", "1985", "2002", "2009", "2024", "2026"]);
  const boxes = async () => years.evaluateAll((els) => els.map((e) => { const r = e.getBoundingClientRect(); return { x: Math.round(r.left), y: Math.round(r.top) }; }));
  const wide = await boxes();
  expect(new Set(wide.map((b) => b.y)).size).toBe(1);
  expect(wide.map((b) => b.x)).toEqual(wide.map((b) => b.x).sort((p, q) => p - q));
  await page.setViewportSize({ width: 390, height: 844 });
  const narrow = await boxes();
  expect(new Set(narrow.map((b) => b.x)).size).toBe(1);
  expect(new Set(narrow.map((b) => b.y)).size).toBe(6);
});

test("phone, 390px: no sideways scrolling, nothing leaves its figure, and no text under 11px", async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto(ROUTE);
  const m = await page.evaluate(() => {
    const shown = (el: Element) => { const s = getComputedStyle(el); const r = el.getBoundingClientRect(); return s.display !== "none" && s.visibility !== "hidden" && r.width > 0 && r.height > 0; };
    const all = [...document.querySelectorAll("figure.fig *")].filter(shown);
    const withText = all.filter((el) => [...el.childNodes].some((n) => n.nodeType === 3 && (n.textContent ?? "").trim() !== ""));
    return {
      doc: document.documentElement.scrollWidth,
      win: window.innerWidth,
      outside: all.filter((el) => { const r = el.getBoundingClientRect(); const f = el.closest("figure")!.getBoundingClientRect(); return r.right > f.right + 0.5 || r.left < f.left - 0.5; }).map((el) => el.className.toString()),
      small: withText.filter((el) => parseFloat(getComputedStyle(el).fontSize) < 11).map((el) => `${el.className.toString()}: ${getComputedStyle(el).fontSize}`),
      texts: withText.length,
    };
  });
  expect(m.doc).toBeLessThanOrEqual(m.win);
  expect(m.outside).toEqual([]);
  expect(m.small).toEqual([]);
  expect(m.texts).toBeGreaterThan(100);
});

for (const scheme of ["dark", "light"] as const) {
  test(`a11y (axe), ${scheme}`, async ({ page, javaScriptEnabled }) => {
    test.skip(!javaScriptEnabled, "axe needs page scripts");
    await page.emulateMedia({ colorScheme: scheme });
    await page.addInitScript((t) => { try { window.localStorage.setItem("shrincs-theme", t); } catch { /* storage unavailable */ } }, scheme);
    await page.goto(ROUTE);
    const r = await new AxeBuilder({ page }).withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"]).analyze();
    const bad = r.violations.filter((v) => v.impact === "serious" || v.impact === "critical");
    expect(bad.map((v) => `${v.id}: ${v.nodes.slice(0, 3).map((n) => n.target.join(" ")).join(", ")}`)).toEqual([]);
  });
}
