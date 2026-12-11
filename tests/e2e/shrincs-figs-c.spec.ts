import AxeBuilder from "@axe-core/playwright";
import { expect, test, type Locator } from "@playwright/test";

// The set c figures of the wide "What is SHRINCS?" primer (FigAnatomy, FigEccVsHash, FigSeedDerive,
// FigSha256InBitcoin), checked on their demo page. Three are static; FigSeedDerive is stepped (the step kit). Every
// test runs in the no-JS project too, except the ones that drive the step controls and the axe scans.
const DEMO = "/shrincs/p2-a/";
const FIGS = ["fig-anatomy", "fig-ecc-vs-hash", "fig-seed-derive", "fig-sha256-in-bitcoin"];
// The words this site never writes, assembled so that this file does not contain them either.
const BANNED = new RegExp(`${["quan", "tum"].join("")}|\\b${["p", "qc"].join("")}\\b`, "i");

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
const widthsOf = (loc: Locator) => loc.evaluateAll((els) => els.map((e) => e.getBoundingClientRect().width));

test("demo page: noindex, one h1, four figures in the shared frame, captions end with a source link", async ({ page }) => {
  const res = await page.goto(DEMO);
  expect(res?.status()).toBe(200);
  await expect(page).toHaveTitle("Figures, set c · shrincs.review");
  await expect(page.locator("meta[name='robots']")).toHaveAttribute("content", "noindex, nofollow");
  await expect(page.locator("h1")).toHaveCount(1);
  const titles: Record<string, RegExp> = {
    "fig-anatomy": /^Fig\. 1 · What a signature scheme does$/i,
    "fig-ecc-vs-hash": /^Fig\. 2 · Elliptic curve signatures and SHRINCS, side by side$/i,
    "fig-seed-derive": /^Fig\. 7 · One seed, everything derived$/i,
    "fig-sha256-in-bitcoin": /^Fig\. 17 · One hash function, two jobs$/i,
  };
  for (const id of FIGS) {
    const fig = page.locator(`figure#${id}`);
    await expect(fig).toHaveClass(/\bfig\b/);
    await expect(fig).toHaveAttribute("aria-labelledby", `${id}-cap`);
    await expect(fig.locator(".fig-title")).toHaveText(titles[id]!);
    const cap = fig.locator(`figcaption#${id}-cap`);
    await expect(cap).toHaveCount(1);
    expect(await cap.evaluate((c) => c.lastElementChild?.tagName === "A" && (c.textContent ?? "").trim().endsWith(".")), id).toBe(true);
  }
  // Captions that cite a publication point at the page's own list.
  await expect(page.locator("#publications")).toHaveCount(1);
});

test("drawings have role=img with a text alternative; the comparison is real text", async ({ page }) => {
  await page.goto(DEMO);
  for (const id of ["fig-anatomy", "fig-seed-derive", "fig-sha256-in-bitcoin"]) {
    const drawings = page.locator(`#${id} .fig-body [role='img']`);
    expect(await drawings.count(), id).toBeGreaterThan(0);
    for (const label of await drawings.evaluateAll((els) => els.map((e) => e.getAttribute("aria-label") ?? ""))) {
      expect(label.length, label).toBeGreaterThan(80);
    }
    // No focusable element is hidden inside a drawing.
    await expect(page.locator(`#${id} [role='img'] :is(a, button, input, select, [tabindex])`)).toHaveCount(0);
  }
  await expect(page.locator("#fig-anatomy [role='img']")).toHaveAttribute("aria-label", /Generate a key pair.*Sign.*Verify.*valid/i);
  await expect(page.locator("#fig-seed-derive [role='img']")).toHaveAttribute("aria-label", /48 random bytes.*sk_seed.*sk_prf.*pk_seed.*sf_root.*sl_root.*state counter/);
  await expect(page.locator("#fig-sha256-in-bitcoin [role='img']")).toHaveAttribute("aria-label", /80-byte block header.*102 bytes.*first 16 are kept/);
  // The comparison: ten questions, each answered once per family, every answer under its family's name.
  const ecc = page.locator("#fig-ecc-vs-hash");
  await expect(ecc.locator("[role='img']")).toHaveCount(0);
  await expect(ecc.locator(".fev-row")).toHaveCount(10);
  await expect(ecc.locator(".fev-row > .fev-cell")).toHaveCount(20);
  expect(await ecc.locator(".fev-row > .fev-cell > .fev-who").allTextContents()).toEqual(Array.from({ length: 10 }, () => ["Elliptic curve signatures", "SHRINCS"]).flat());
  // Bars are decoration for assistive technology: the same numbers stand beside them as text.
  expect(await ecc.locator("svg").evaluateAll((svgs) => svgs.every((s) => s.getAttribute("aria-hidden") === "true"))).toBe(true);
});

test("the comparison states both families' sizes and draws them to scale", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto(DEMO);
  const ecc = page.locator("#fig-ecc-vs-hash");
  await expect(ecc.locator(".fev-k")).toHaveText(["Built from", "Secret key", "Public key", "Signature", "To verify", "Security rests on", "Must never repeat", "Signatures per key", "Security target", "In Bitcoin"]);
  await expect(ecc.locator(".fev-n")).toHaveText(["32 bytes", "82 bytes", "32 bytes", "48 bytes", "64 bytes", "548 to 5,777 bytes"]);
  await expect(ecc.locator(".fev-bar-v")).toHaveText(["32 bytes", "33 bytes", "48 bytes", "64 bytes", "72 bytes", "548 bytes", "4,619 bytes", "5,777 bytes"]);
  // Every bar's label names its family.
  for (const label of await ecc.locator(".fev-bar-l").allTextContents()) expect(label).toMatch(/^(Elliptic curve|SHRINCS)/);
  const bars = await ecc.locator("svg.fev-bar-g").evaluateAll((svgs) => svgs.map((s) => ({
    box: s.getAttribute("viewBox"), stretch: s.getAttribute("preserveAspectRatio"), fill: s.querySelector(".fev-bar-fill")?.getAttribute("width"),
  })));
  expect(bars.map((b) => b.fill)).toEqual(["32", "33", "48", "64", "72", "548", "4619", "5777"]);
  expect(bars.map((b) => b.box)).toEqual([...Array.from({ length: 3 }, () => "0 0 48 10"), ...Array.from({ length: 5 }, () => "0 0 5777 10")]);
  for (const b of bars) expect(b.stretch).toBe("none");
  const w = await widthsOf(ecc.locator("svg.fev-bar-g .fev-bar-fill"));
  expect(w[0]! / w[2]!).toBeCloseTo(32 / 48, 2);
  expect(w[3]! / w[7]!).toBeCloseTo(64 / 5777, 2);
  expect(w[5]! / w[7]!).toBeCloseTo(548 / 5777, 2);
  expect(w[6]! / w[7]!).toBeCloseTo(4619 / 5777, 2);
  // The smallest bar is still there to see.
  expect(w[3]!).toBeGreaterThan(2);
  // The two families get the same width, in every row.
  const cells = await widthsOf(ecc.locator(".fev-row > .fev-cell"));
  for (let i = 0; i < cells.length; i += 2) expect(Math.abs(cells[i]! - cells[i + 1]!)).toBeLessThanOrEqual(1);
  // It compares; it does not rank.
  expect(await ecc.innerText()).not.toMatch(/\b(better|worse|faster|slower|safer|stronger|weaker|broken|obsolete)\b/i);
  await expect(ecc).toContainText("One benchmark cited by the specification");
  await expect(ecc.locator(".fev-both")).toContainText("used together with BIP 340");
});

test("the other figures state the specification's numbers", async ({ page }) => {
  await page.goto(DEMO);
  const an = page.locator("#fig-anatomy");
  await expect(an.locator("table.fan-table tbody tr")).toHaveCount(4);
  await expect(an.locator("table.fan-table")).toContainText("82 bytes");
  await expect(an.locator("table.fan-table")).toContainText("48 bytes");
  await expect(an.locator("table.fan-table")).toContainText("548 to 4,619 bytes");
  await expect(an.locator("table.fan-table")).toContainText("5,777");
  await expect(an.locator(".fig-readout")).toContainText("Forgery");

  const seed = page.locator("#fig-seed-derive");
  await expect(seed).toHaveAttribute("data-steps-count", "7");
  await expect(seed).toHaveAttribute("data-steps-interval", "3200");
  await expect(seed.locator(".steps-list > li")).toHaveCount(7);
  // Six of the 32 chains are drawn, each with one tick per hash: 15.
  await expect(seed.locator("svg.fsd-chain")).toHaveCount(6);
  expect(await seed.locator("svg.fsd-chain").evaluateAll((svgs) => svgs.map((s) => s.querySelectorAll(".fsd-chain-t").length))).toEqual([15, 15, 15, 15, 15, 15]);
  await expect(seed.locator(".fsd-cut code")).toHaveText(["sk_seed", "sk_prf", "pk_seed"]);
  const keys = seed.locator(".fsd-key");
  await expect(keys.nth(0).locator(".fsd-off")).toHaveText(["0", "16", "32", "48"]);
  await expect(keys.nth(0).locator("code")).toHaveText(["pk_seed", "sl_root", "sf_root"]);
  await expect(keys.nth(1).locator(".fsd-off")).toHaveText(["0", "16", "32", "48", "64", "66", "82"]);
  await expect(keys.nth(1).locator("code")).toHaveText(["sk_seed", "sk_prf", "pk_seed", "sl_root", "structure", "sf_root"]);
  // Only the two seeds that are secret carry the secret mark in the secret key.
  expect(await keys.nth(1).locator(".fsd-cell > .fc-sq").evaluateAll((els) => els.map((e) => e.classList.contains("fc-sq--secret")))).toEqual([true, true, false, false, false, false]);
  // The counter is in the lane, not in either key.
  await expect(seed.locator(".fsd-lane")).toContainText("State counter");
  await expect(seed.locator(".fsd-keys")).not.toContainText(/counter/i);
  for (const n of ["425,982", "133,631", "547,649,022", "256", "512"]) await expect(seed.locator(".fsd-costs")).toContainText(n);

  const sha = page.locator("#fig-sha256-in-bitcoin");
  await expect(sha.locator(".fsb-list--btc li")).toHaveCount(6);
  await expect(sha.locator(".fsb-list--sh li")).toHaveCount(6);
  await expect(sha.locator(".fsb-call")).toHaveCount(2);
  await expect(sha.locator(".fsb-in .fsb-b")).toHaveText(["80", "16", "48", "22", "16"]);
  await expect(sha.locator(".fsb-out-bar .fsb-b")).toHaveText(["32", "16", "16"]);
  await expect(sha.locator(".fsb-call").nth(0).locator(".fsb-hash")).toHaveCount(2);
  await expect(sha.locator(".fsb-call").nth(1).locator(".fsb-hash")).toHaveCount(1);
  await expect(sha.locator(".fsb-v .fsb-tag")).toHaveText(["Same", "Same", "Same", "Not the same", "Not the same", "Not the same", "Not the same", "No link"]);
});

for (const width of [1440, 820, 390]) {
  test(`at ${width}px the two SHA-256 calls share one byte scale`, async ({ page }) => {
    await page.setViewportSize({ width, height: 900 });
    await page.goto(DEMO);
    const sha = page.locator("#fig-sha256-in-bitcoin");
    const [header, seedB, pad, adrs, value] = await widthsOf(sha.locator(".fsb-in .fsb-seg"));
    const [out32, kept, dropped] = await widthsOf(sha.locator(".fsb-out-bar .fsb-seg"));
    const perByte = header! / 80;
    for (const [w, bytes] of [[seedB, 16], [pad, 48], [adrs, 22], [value, 16], [out32, 32], [kept, 16], [dropped, 16]] as const) {
      expect(Math.abs(w! / bytes - perByte), `${bytes} bytes at ${width}px`).toBeLessThan(perByte * 0.03);
    }
  });
}

test("no forbidden word, and every source link is a pinned permalink, AGENTS.md, an internal page or the publications list", async ({ page }) => {
  await page.goto(DEMO);
  const main = page.locator("main#main");
  // Nowhere in the HTML: not in text, attributes, class names, link targets or comments.
  expect(await page.content()).not.toMatch(BANNED);
  expect(await main.innerText()).not.toMatch(BANNED);
  for (const label of await main.locator("[aria-label]").evaluateAll((els) => els.map((e) => e.getAttribute("aria-label") ?? ""))) {
    expect(label).not.toMatch(BANNED);
  }
  const hrefs = await main.locator("figure a").evaluateAll((as) => as.map((a) => a.getAttribute("href") ?? ""));
  expect(hrefs.length).toBeGreaterThan(40);
  for (const href of hrefs) {
    const pinned = /^https:\/\/github\.com\/[^/]+\/[^/]+\/blob\/[0-9a-f]{40}\/[^#]+(#[a-z0-9_-]+)?$/.test(href);
    const agents = /^https:\/\/github\.com\/[^/]+\/[^/]+\/blob\/main\/AGENTS\.md#[a-z0-9-]+$/.test(href);
    const internal = href === "#publications" || href.startsWith("/") && !href.startsWith("//");
    expect(pinned || agents || internal, href).toBe(true);
    expect(href).not.toContain("bitcoin/bips");
  }
});

test("no inline styles or scripts; the only script is the step kit's file", async ({ page }) => {
  await page.goto(DEMO);
  const html = await page.content();
  expect(html).not.toMatch(/\sstyle="/);
  expect(html).not.toMatch(/<style[\s>]/);
  expect(html).not.toMatch(/<script(?![^>]*\bsrc=)[^>]*>/);
  await expect(page.locator("script[src*='shrincs-steps']")).toHaveCount(1);
});

// 390px is the phone width the figures are designed for; text stays at 11px or more down to 320px.
for (const width of [1440, 1100, 820, 390, 360, 320]) {
  test(`at ${width}px: nothing scrolls sideways, text is at least 11px`, async ({ page }) => {
    await page.setViewportSize({ width, height: 900 });
    await page.goto(DEMO);
    expect(await page.evaluate(() => document.documentElement.scrollWidth - window.innerWidth)).toBeLessThanOrEqual(0);
    for (const id of FIGS) {
      const fig = page.locator(`#${id}`);
      // Nothing in the figure's body sticks out of the figure, and nothing scrolls inside it either. (The header's
      // step controls belong to the step kit and are checked by its own spec.)
      const outside = await fig.evaluate((el) => {
        const frame = el.getBoundingClientRect();
        return [...el.querySelectorAll(".fig-body *, .fig-readout *, .fig-legend *, .fig-cap *")].filter((c) => {
          const r = c.getBoundingClientRect();
          return r.width > 1 && (r.right > frame.right + 0.5 || r.left < frame.left - 0.5 || c.scrollWidth > c.clientWidth + 1 && getComputedStyle(c).overflowX !== "visible");
        }).map((c) => `${c.tagName.toLowerCase()}.${c.getAttribute("class") ?? ""}`).slice(0, 5);
      });
      expect(outside, `${id} at ${width}px`).toEqual([]);
      expect((await textSizes(fig)).filter((t) => t.px < 11), `${id} at ${width}px`).toEqual([]);
    }
  });
}

test("layouts follow the figure's width: side by side when wide, stacked on a phone", async ({ page }) => {
  const lefts = (sel: string) => page.locator(sel).evaluateAll((els) => els.map((e) => Math.round(e.getBoundingClientRect().left)));
  const tops = (sel: string) => page.locator(sel).evaluateAll((els) => els.map((e) => Math.round(e.getBoundingClientRect().top)));
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto(DEMO);
  // Anatomy: the flow drawing at full width, the cards in a narrow figure.
  await expect(page.locator("#fig-anatomy .fan-wide")).toBeVisible();
  await expect(page.locator("#fig-anatomy .fan-cards")).toBeHidden();
  // Comparison: the two answers of a row sit side by side.
  const row = await tops("#fig-ecc-vs-hash .fev-row:first-child > .fev-cell");
  expect(row[0]).toBe(row[1]);
  // Seed: five parts in one row, left to right.
  const cols = await lefts("#fig-seed-derive .fsd-col");
  expect(cols).toHaveLength(5);
  expect([...cols].sort((a, b) => a - b)).toEqual(cols);
  expect(new Set(cols).size).toBe(5);
  expect(new Set(await tops("#fig-seed-derive .fsd-col")).size).toBe(1);
  // SHA-256: the function sits between the two lists.
  const [btc, core, sh] = await Promise.all([".fsb-list--btc", ".fsb-core", ".fsb-list--sh"].map((s) => lefts(`#fig-sha256-in-bitcoin ${s}`)));
  expect(btc![0]!).toBeLessThan(core![0]!);
  expect(core![0]!).toBeLessThan(sh![0]!);

  await page.setViewportSize({ width: 390, height: 844 });
  await expect(page.locator("#fig-anatomy .fan-wide")).toBeHidden();
  await expect(page.locator("#fig-anatomy .fan-cards")).toBeVisible();
  const stacked = await lefts("#fig-ecc-vs-hash .fev-row:first-child > .fev-cell");
  expect(stacked[0]).toBe(stacked[1]);
  // On a phone every answer shows its family's name, since the column heads are far away.
  await expect(page.locator("#fig-ecc-vs-hash .fev-row:first-child .fev-who").first()).toBeVisible();
  expect(new Set(await lefts("#fig-seed-derive .fsd-col")).size).toBe(1);
  const colTops = await tops("#fig-seed-derive .fsd-col");
  expect([...colTops].sort((a, b) => a - b)).toEqual(colTops);
});

test("no JavaScript: the seed figure is the final picture with all seven steps as a list", async ({ page, javaScriptEnabled }) => {
  test.skip(javaScriptEnabled, "no-JS project only");
  await page.goto(DEMO);
  const seed = page.locator("#fig-seed-derive");
  await expect(seed).toHaveAttribute("data-step", "7");
  await expect(seed.locator("[data-steps-controls]")).toBeHidden();
  await expect(seed.locator(".is-wait, .is-on, .is-past")).toHaveCount(0);
  for (const li of await seed.locator(".steps-list > li").all()) await expect(li).toBeVisible();
  for (const part of await seed.locator("[data-on]").all()) {
    await expect(part).toBeVisible();
    expect(await part.evaluate((e) => getComputedStyle(e).opacity)).toBe("1");
  }
});

test("the seed figure steps: one part lights up at a time, earlier parts stay drawn, later ones wait", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  // Reduced motion: the kit does not autoplay, so the figure starts on step 1 and only moves when asked.
  await page.emulateMedia({ reducedMotion: "reduce" });
  await page.goto(DEMO);
  const seed = page.locator("#fig-seed-derive");
  await expect(seed).toHaveAttribute("data-steps-ready", /.*/);
  await expect(seed).toHaveAttribute("data-step", "1");
  const next = seed.locator("[data-steps-next]");
  const state = (sel: string) => seed.locator(sel).evaluate((e) => ["is-wait", "is-on", "is-past"].filter((c) => e.classList.contains(c)).join(" "));
  const parts = [".fsd-seed", ".fsd-cut", ".fsd-b", ".fsd-c", ".fsd-d", ".fsd-e", ".fsd-lane"];
  for (let step = 1; step <= 7; step++) {
    await expect(seed).toHaveAttribute("data-step", String(step));
    await expect(seed.locator(".steps-list > li.is-current .steps-title")).toHaveCount(1);
    for (const [i, sel] of parts.entries()) {
      const want = i + 1 < step ? "is-past" : i + 1 === step ? "is-on" : "is-wait";
      expect(await state(sel), `${sel} at step ${step}`).toBe(want);
    }
    // The bracket and the lane come last; the cuts are hidden, not dimmed, until step 2.
    expect(await state(".fsd-recomp")).toBe(step === 7 ? "is-on" : "is-wait");
    if (step === 1) await expect(seed.locator(".fsd-cut")).toBeHidden();
    else await expect(seed.locator(".fsd-cut")).toBeVisible();
    if (step < 7) await next.click();
  }
  // Positions never change between steps: the drawing is as tall on the last step as on the first.
  const tall = await seed.locator(".fsd-flow").evaluate((e) => e.getBoundingClientRect().height);
  for (let i = 0; i < 6; i++) await seed.locator("[data-steps-prev]").click();
  await expect(seed).toHaveAttribute("data-step", "1");
  expect(await seed.locator(".fsd-flow").evaluate((e) => e.getBoundingClientRect().height)).toBe(tall);
});

for (const theme of ["dark", "light"]) {
  test(`a11y ${theme}: no serious axe violations on the figures, on the first and the last step`, async ({ page, javaScriptEnabled }) => {
    test.skip(!javaScriptEnabled, "axe needs page scripts");
    await page.addInitScript((t) => { try { window.localStorage.setItem("shrincs-theme", t); } catch { /* storage unavailable */ } }, theme);
    await page.emulateMedia({ reducedMotion: "reduce" });
    await page.goto(DEMO);
    await expect(page.locator("html")).toHaveAttribute("data-theme", theme);
    const scan = async () => {
      const r = await new AxeBuilder({ page }).include("main#main").withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"]).analyze();
      return r.violations.filter((v) => v.impact === "serious" || v.impact === "critical").map((v) => `${v.id}: ${v.nodes.slice(0, 3).map((n) => n.target.join(" ")).join(", ")}`);
    };
    const seed = page.locator("#fig-seed-derive");
    await expect(seed).toHaveAttribute("data-step", "1");
    expect(await scan()).toEqual([]);
    for (let i = 0; i < 6; i++) await seed.locator("[data-steps-next]").click();
    await expect(seed).toHaveAttribute("data-step", "7");
    expect(await scan()).toEqual([]);
  });
}
