import AxeBuilder from "@axe-core/playwright";
import { expect, test, type Locator, type Page } from "@playwright/test";

// The stateless-path figures of the "What is SHRINCS?" primer (FigFors, FigHypertreeWalk, FigStatelessBytes,
// FigSignTxSteps), checked on their demo page. Three are stepped (the step kit, tests/e2e/steps.spec.ts) and one is
// static. If the demo page is removed, point DEMO at /shrincs/ and adjust the figure numbers.
const DEMO = "/shrincs/p2-d/";
const STEPPED: Record<string, string[]> = {
  "fig-fors": ["A forest of secret values", "All roots, one public key", "The digest picks the leaves", "Reveal one secret per tree",
    "The verifier rebuilds the key", "Why a few times only"],
  "fig-hypertree-walk": ["The digest picks a position", "A few-time key signs", "The bottom tree certifies it", "The layer above certifies that",
    "The top tree certifies last", "The top root is public", "Only this chain is built"],
  "fig-sign-tx-steps": ["Make the key", "Lock coins to the key", "Reduce the spend to 32 bytes", "Choose the signing path", "Store the next counter",
    "Sign the 32 bytes", "Put it in the witness", "Two checks, two trees", "The counter is spent"],
};
const STATIC = ["fig-stateless-bytes"];
const FIGS = [...Object.keys(STEPPED), ...STATIC];
const CSP = "default-src 'self'; script-src 'self'; style-src 'self'; img-src 'self' data:; font-src 'self'";

/** Rendered size of every visible text node in the figure. */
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
    out.push({ px: parseFloat(cs.fontSize), text: (node.textContent ?? "").trim().slice(0, 30) });
  }
  return out;
});

/** Step a stepped figure to step `k` with its own buttons. */
async function goTo(page: Page, id: string, k: number) {
  const fig = page.locator(`#${id}`);
  await expect(fig).toHaveAttribute("data-steps-ready", /.*/);
  for (let guard = 0; guard < 20; guard++) {
    const cur = Number(await fig.getAttribute("data-step"));
    if (cur === k) return;
    await fig.locator(cur < k ? "[data-steps-next]" : "[data-steps-prev]").click();
  }
  throw new Error(`could not reach step ${k} of ${id}`);
}

test("demo page: noindex, one h1, four figures in the shared frame, captions end with a source link", async ({ page }) => {
  const res = await page.goto(DEMO);
  expect(res?.status()).toBe(200);
  await expect(page.locator("meta[name='robots']")).toHaveAttribute("content", "noindex, nofollow");
  await expect(page.locator("h1")).toHaveCount(1);
  await expect(page.locator("script[src='/js/shrincs-steps.js']")).toHaveCount(1);
  await expect(page.locator("main#main figure.fig")).toHaveCount(FIGS.length);
  for (const id of FIGS) {
    const fig = page.locator(`figure#${id}`);
    await expect(fig).toHaveClass(/\bfig\b/);
    await expect(fig.locator(".fig-title")).toContainText(/^Fig\. 1[3-6] · /);
    const cap = fig.locator("figcaption");
    await expect(cap).toHaveCount(1);
    expect(await cap.evaluate((c) => c.lastElementChild?.tagName === "A" && (c.textContent ?? "").trim().endsWith("."))).toBe(true);
  }
  for (const [id, titles] of Object.entries(STEPPED)) {
    const fig = page.locator(`#${id}`);
    await expect(fig).toHaveAttribute("data-steps-count", String(titles.length));
    await expect(fig.locator(".steps-list > li .steps-title")).toHaveText(titles);
    // Every step has one sentence of explanation.
    for (const text of await fig.locator(".steps-list > li .steps-text").allTextContents()) {
      expect(text.trim().length, text).toBeGreaterThan(40);
      expect(text.trim().endsWith("."), text).toBe(true);
    }
  }
  for (const id of STATIC) await expect(page.locator(`#${id}`)).not.toHaveAttribute("data-steps", /.*/);
});

test("every drawing has role=img, a text alternative that says what it shows, and nothing focusable inside", async ({ page }) => {
  await page.goto(DEMO);
  for (const id of FIGS) {
    const drawings = page.locator(`#${id} .fig-body [role='img']`);
    expect(await drawings.count()).toBeGreaterThan(0);
    for (const label of await drawings.evaluateAll((els) => els.map((e) => e.getAttribute("aria-label") ?? ""))) {
      expect(label.length, label).toBeGreaterThan(80);
    }
    await expect(page.locator(`#${id} [role='img'] :is(a, button, input, select, textarea, summary, [tabindex])`)).toHaveCount(0);
  }
  await expect(page.locator("#fig-fors [role='img']")).toHaveAttribute("aria-label", /toy few-time key, drawn small: 3 hash trees.*4 leaves.*In SHRINCS the forest is 10 trees of 8,192 leaves/);
  await expect(page.locator("#fig-hypertree-walk [role='img']")).toHaveAttribute("aria-label", /toy hypertree.*bottom tree 6, leaf 3.*leaf 2 of middle tree 1.*leaf 1 of the top tree.*sl_root.*In SHRINCS the hypertree has 5 layers of 512-leaf trees/);
  await expect(page.locator("#fig-stateless-bytes [role='img']")).toHaveAttribute("aria-label", /to scale.*5,777 bytes.*always 255.*2,240 bytes.*3,520 bytes/);
  // The transaction walk is nine cards in three ordered lists, each card with its own drawing.
  await expect(page.locator("#fig-sign-tx-steps ol.fst-cards")).toHaveCount(3);
  await expect(page.locator("#fig-sign-tx-steps ol.fst-cards > li")).toHaveCount(9);
  await expect(page.locator("#fig-sign-tx-steps ol.fst-cards > li > [role='img']")).toHaveCount(9);
});

test("the toys say they are toys and give the real parameters beside them", async ({ page }) => {
  await page.goto(DEMO);
  const fors = page.locator("#fig-fors");
  await expect(fors.locator(".ff-toy")).toHaveText("Drawn small: 3 trees of 4 leaves. In SHRINCS: 10 trees of 8,192 leaves.");
  await expect(fors.locator(".ffo-tree")).toHaveCount(3);
  await expect(fors.locator(".ffo-num--pick")).toHaveText(["2", "0", "1"]);
  await expect(fors.locator(".ffo-strip").first().locator(".ffo-bits")).toHaveText(["10", "00", "01"]);
  await expect(fors.locator(".ffo-set")).toHaveText(["2 0 3", "1 0 1"]);
  await expect(fors.locator(".ff-real")).toContainText("10 secrets and 130 sibling hashes, 16 bytes each: 2,240 bytes");
  await expect(fors.locator(".ff-real")).toContainText("13 bits per tree, from a 17-byte digest");

  const walk = page.locator("#fig-hypertree-walk");
  await expect(walk.locator(".ff-toy")).toHaveText("Drawn small: 3 layers of 4-leaf trees. In SHRINCS: 5 layers of 512-leaf trees.");
  await expect(walk.locator(".fhw-tree")).toHaveCount(3);
  await expect(walk.locator(".fhw-ghost")).toHaveCount(18);
  await expect(walk.locator(".fhw-num--pick")).toHaveText(["1", "2", "3"]);
  await expect(walk.locator(".fhw-bit > b")).toHaveText(["0110", "11"]);
  await expect(walk.locator(".fhw-sc")).toHaveText(["randomizer", "few-time signature", "tree signature, bottom layer", "tree signature, middle layer", "tree signature, top layer"]);
  await expect(walk.locator(".ff-real")).toContainText("35 chain values and 9 sibling hashes: 704 bytes");
  await expect(walk.locator(".ff-real")).toContainText("5 tree signatures: 3,520 bytes");
  await expect(walk.locator(".ff-real")).toContainText("1,707,229 SHA-256 compressions");
});

test("the stateless signature is drawn to scale", async ({ page }) => {
  await page.goto(DEMO);
  const fig = page.locator("#fig-stateless-bytes");
  await expect(fig.locator(".ff-toy")).toContainText("Drawn to scale");
  const bar = fig.locator("svg.fsl-bar");
  await expect(bar).toHaveAttribute("viewBox", "0 0 5777 10");
  await expect(bar).toHaveAttribute("preserveAspectRatio", "none");
  const rects = await bar.locator("rect").evaluateAll((rs) => rs.map((r) => ({ cls: r.getAttribute("class") ?? "", x: Number(r.getAttribute("x")), w: Number(r.getAttribute("width")) })));
  const of = (kind: string) => rects.filter((r) => r.cls.includes(`fsl-r--${kind}`));
  expect(of("ind")).toEqual([expect.objectContaining({ x: 0, w: 1 })]);
  expect(of("plain")).toEqual([expect.objectContaining({ x: 1, w: 16 })]);
  // Ten few-time blocks (16 + 208 bytes) from byte 17, then five tree signatures (560 + 144 bytes) from byte 2,257.
  expect(of("key").map((r) => r.x)).toEqual([17, 241, 465, 689, 913, 1137, 1361, 1585, 1809, 2033, 2257, 2961, 3665, 4369, 5073]);
  expect(of("key").map((r) => r.w)).toEqual([...Array(10).fill(16), ...Array(5).fill(560)]);
  expect(of("auth").map((r) => r.w)).toEqual([...Array(10).fill(208), ...Array(5).fill(144)]);
  const last = of("auth").at(-1)!;
  expect(last.x + last.w).toBe(5777);
  // The parts above the bar sit on the same scale as the bar itself.
  const box = (l: Locator) => l.evaluate((e) => { const r = e.getBoundingClientRect(); return { left: r.left, width: r.width }; });
  const whole = await box(bar);
  const ht = await box(fig.locator(".fsl-part--ht"));
  expect(ht.width / whole.width).toBeCloseTo(3520 / 5777, 2);
  expect((ht.left - whole.left) / whole.width).toBeCloseTo(2257 / 5777, 2);
  // The enlargements: 17 one-byte cells, 14 values, 44 values.
  await expect(fig.locator(".fsl-cells--17 > *")).toHaveCount(17);
  await expect(fig.locator(".fsl-cells--14 > .ff-node--key")).toHaveCount(1);
  await expect(fig.locator(".fsl-cells--14 > .ff-node--auth")).toHaveCount(13);
  await expect(fig.locator(".fsl-cells--44 > .ff-node--key")).toHaveCount(35);
  await expect(fig.locator(".fsl-cells--44 > .ff-node--auth")).toHaveCount(9);
  // Reference bars on one scale.
  const cmp = await fig.locator("svg.fsl-cbar rect").evaluateAll((rs) => rs.map((r) => r.getBoundingClientRect().width));
  expect(cmp).toHaveLength(3);
  expect(cmp[1]! / cmp[0]!).toBeCloseTo(4619 / 5777, 2);
  expect(cmp[2]! / cmp[0]!).toBeCloseTo(548 / 5777, 2);
  // The offsets, as a real table.
  await expect(fig.locator("table.fsl-table tbody tr > td:first-child")).toHaveText(["0", "1 to 16", "17 to 2,256", "2,257 to 5,776"]);
  await expect(fig.locator("table.fsl-table tbody tr > td:nth-child(2)")).toHaveText(["1", "16", "2,240", "3,520"]);
  await expect(fig.locator("table.fsl-table")).toContainText("starting at 2,257; 2,961; 3,665; 4,369; 5,073");
  await expect(fig.locator(".fsl-count")).toContainText("1 byte, then 361 values of 16 bytes: 1 + 140 + 220.");
  await expect(fig.locator(".fsl-facts")).toContainText("10.54 times");
  await expect(fig.locator(".fsl-facts")).toContainText("7,856 bytes");
  await expect(fig.locator(".fsl-facts")).toContainText("467 to 2,792");
  await expect(fig).not.toContainText(/not to scale/i);
});

test("the transaction walk tells the specification from the prototype on every card", async ({ page }) => {
  await page.goto(DEMO);
  const fig = page.locator("#fig-sign-tx-steps");
  await expect(fig.locator(".fst-rh")).toHaveText(["Set up", "Sign", "Spend and verify"]);
  await expect(fig.locator(".fst-num")).toHaveText(["1", "2", "3", "4", "5", "6", "7", "8", "9"]);
  await expect(fig.locator(".fst-card .fst-title")).toHaveText(STEPPED["fig-sign-tx-steps"]!);
  // Cards 2, 3 and 7 are the prototype's alone: dashed border, and the tag that says so.
  const NET = "SHRINCSNET, one prototype: not normative";
  await expect(fig.locator(".fst-card--net .fst-num")).toHaveText(["2", "3", "7"]);
  for (const k of [2, 3, 7]) {
    const card = fig.locator(`.fst-card--${k}`);
    await expect(card.locator(".fst-head .fst-tag")).toHaveText([NET]);
    expect(await card.evaluate((c) => getComputedStyle(c).borderTopStyle)).toBe("dashed");
    await expect(card.locator(".fst-src a")).toHaveAttribute("href", /\/AGENTS\.md#21-/);
  }
  for (const k of [1, 4, 6]) await expect(fig.locator(`.fst-card--${k} .fst-head .fst-tag`)).toHaveText(["Specification"]);
  await expect(fig.locator(".fst-card--5 .fst-head .fst-tag")).toHaveText(["Specification", "State guide"]);
  await expect(fig.locator(".fst-card--8 .fst-head .fst-tag")).toHaveText([NET, "Specification"]);
  await expect(fig.locator(".fst-card--9 .fst-head .fst-tag")).toHaveText(["Specification", "State guide"]);
  // Every card links its source.
  for (let k = 1; k <= 9; k++) expect(await fig.locator(`.fst-card--${k} .fst-src a`).count(), `card ${k}`).toBeGreaterThan(0);
  // The numbers the cards print.
  await expect(fig.locator(".fst-body--1")).toContainText("82 bytes");
  await expect(fig.locator(".fst-body--2")).toContainText("1 type byte + 48-byte key = 49 bytes");
  await expect(fig.locator(".fst-body--2")).toContainText("OP_2 <32-byte root>");
  await expect(fig.locator(".fst-body--6")).toContainText("signature, 548 bytes");
  await expect(fig.locator(".fst-body--7")).toContainText("signature + 1 hash-type byte: 549 bytes");
  await expect(fig.locator(".fst-body--8")).toContainText("255 to 509 SHA-256 compressions");
  await expect(fig.locator(".fst-body--9")).toContainText("counter 0: spent");
  // The first stateful signature is a bar to scale: 18 + 514 + 16 = 548.
  const bar = fig.locator("svg.fst-sig-bar");
  await expect(bar).toHaveAttribute("viewBox", "0 0 548 10");
  expect(await bar.locator("rect").evaluateAll((rs) => rs.map((r) => Number(r.getAttribute("width"))).sort((a, b) => a - b))).toEqual([16, 18, 514]);
  // The two trees of the verification card are drawn differently: a large plain square and a small verified one.
  const sizes = await fig.locator(".fst-body--8 .fst-res > .ff-node").evaluateAll((ns) => ns.map((n) => Math.round(n.getBoundingClientRect().width)));
  expect(sizes).toEqual([30, 16]);
  await expect(fig.locator(".fst-body--8 .fst-check--net .ff-node--ok")).toHaveCount(0);
  await expect(fig.locator(".fst-body--8 .fst-check:not(.fst-check--net) .ff-node--ok")).toHaveCount(1);
  // Nothing of what the figure must not show.
  await expect(fig).not.toContainText(/P-521|Tripwire|hybrid|0xc2|discount|tb1z|bc1z/i);
});

test("no JavaScript: the final picture of every figure, every step text visible, no controls", async ({ page, javaScriptEnabled }) => {
  test.skip(javaScriptEnabled, "no-JS project only");
  await page.goto(DEMO);
  for (const [id, titles] of Object.entries(STEPPED)) {
    const fig = page.locator(`#${id}`);
    await expect(fig).not.toHaveAttribute("data-steps-ready", /.*/);
    await expect(fig.locator(".is-wait")).toHaveCount(0);
    await expect(fig.locator(".steps-list > li")).toHaveCount(titles.length);
    for (const li of await fig.locator(".steps-list > li").all()) await expect(li).toBeVisible();
    // Every part is drawn at full strength.
    const dim = await fig.locator("[data-on]").evaluateAll((els) => els.filter((e) => { const cs = getComputedStyle(e); return cs.visibility === "hidden" || Number(cs.opacity) < 1; }).length);
    expect(dim, id).toBe(0);
  }
  // The final pictures: both signatures and the covered picks; the green root; all nine cards.
  await expect(page.locator("#fig-fors .ffo-note")).toBeVisible();
  await expect(page.locator("#fig-hypertree-walk .fhw-ok")).toBeVisible();
  await expect(page.locator("#fig-hypertree-walk .fhw-built")).toBeVisible();
  for (const body of await page.locator("#fig-sign-tx-steps .fst-body").all()) await expect(body).toBeVisible();
});

test("stepping: parts wait for their step, the current step is marked, and the last step is the final picture", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs the step script");
  await page.emulateMedia({ reducedMotion: "reduce" });
  const problems: string[] = [];
  page.on("console", (m) => { if (m.type() === "error") problems.push(m.text()); });
  page.on("pageerror", (e) => problems.push(String(e)));
  await page.route("**/*", async (route) => {
    const res = await route.fetch();
    const headers = { ...res.headers() };
    if ((headers["content-type"] ?? "").includes("text/html")) headers["content-security-policy"] = CSP;
    await route.fulfill({ response: res, headers });
  });
  await page.goto(DEMO);

  // Few-time key: the second signature and the covered picks wait for step 6.
  await goTo(page, "fig-fors", 1);
  const fors = page.locator("#fig-fors");
  await expect(fors.locator(".ffo-note")).toHaveClass(/\bis-wait\b/);
  await expect(fors.locator(".ffo-band").first()).toBeHidden();
  await goTo(page, "fig-fors", 3);
  await expect(fors.locator(".ffo-band")).toHaveCount(3);
  for (const band of await fors.locator(".ffo-band").all()) await expect(band).toBeVisible();
  await expect(fors.locator(".ffo-note")).toHaveClass(/\bis-wait\b/);
  await goTo(page, "fig-fors", 6);
  await expect(fors.locator(".is-wait")).toHaveCount(0);

  // Hypertree: the root turns green at step 6 and not before; the signature strip follows the steps.
  const walk = page.locator("#fig-hypertree-walk");
  await goTo(page, "fig-hypertree-walk", 1);
  await expect(walk.locator(".fhw-ok")).toBeHidden();
  await expect(walk.locator(".fhw-sc--1")).not.toHaveClass(/\bis-wait\b/);
  await expect(walk.locator(".fhw-sc--2")).toHaveClass(/\bis-wait\b/);
  await goTo(page, "fig-hypertree-walk", 5);
  await expect(walk.locator(".fhw-ok")).toBeHidden();
  await expect(walk.locator(".fhw-sc.is-wait")).toHaveCount(0);
  await goTo(page, "fig-hypertree-walk", 6);
  await expect(walk.locator(".fhw-ok")).toBeVisible();
  await goTo(page, "fig-hypertree-walk", 7);
  await expect(walk.locator(".is-wait")).toHaveCount(0);

  // Transaction walk: one card per step; the frames, numbers and tags are always drawn.
  const tx = page.locator("#fig-sign-tx-steps");
  await goTo(page, "fig-sign-tx-steps", 4);
  await expect(tx.locator(".fst-body.is-wait")).toHaveCount(5);
  await expect(tx.locator(".fst-body--4")).not.toHaveClass(/\bis-wait\b/);
  expect(await tx.locator(".fst-card--9 .fst-title").evaluate((e) => Number(getComputedStyle(e).opacity))).toBe(1);
  const accent = await tx.locator(".fst-card--4").evaluate((c) => getComputedStyle(c).borderTopColor);
  expect(await tx.locator(".fst-card--5").evaluate((c) => getComputedStyle(c).borderTopColor)).not.toBe(accent);
  await goTo(page, "fig-sign-tx-steps", 9);
  await expect(tx.locator(".is-wait")).toHaveCount(0);

  // The script changes classes and attributes only (CSP: style-src 'self'), and nothing was refused or thrown.
  await expect(page.locator("figure [style]")).toHaveCount(0);
  expect(problems).toEqual([]);
});

test("no forbidden word, every source link is a pinned permalink, AGENTS.md or an internal page, no inline styles", async ({ page }) => {
  await page.goto(DEMO);
  const main = page.locator("main#main");
  // The pattern is assembled from pieces so that this file does not itself contain the word.
  const banned = new RegExp(`${["quan", "tum"].join("")}|${["p", "qc"].join("")}`, "i");
  expect(await page.content()).not.toMatch(banned);
  expect(await main.innerText()).not.toMatch(banned);
  for (const label of await main.locator("[aria-label]").evaluateAll((els) => els.map((e) => e.getAttribute("aria-label") ?? ""))) {
    expect(label).not.toMatch(banned);
  }
  const hrefs = await main.locator("figure a").evaluateAll((as) => as.map((a) => a.getAttribute("href") ?? ""));
  expect(hrefs.length).toBeGreaterThan(40);
  for (const href of hrefs) {
    const pinned = /^https:\/\/github\.com\/[^/]+\/[^/]+\/blob\/[0-9a-f]{40}\/[^#]+(#[a-z0-9_-]+)?$/.test(href);
    const agents = /^https:\/\/github\.com\/[^/]+\/[^/]+\/blob\/main\/AGENTS\.md#[a-z0-9-]+$/.test(href);
    const internal = href.startsWith("/") && !href.startsWith("//");
    expect(pinned || agents || internal, href).toBe(true);
    expect(href).not.toContain("bitcoin/bips");
  }
  const html = await page.content();
  expect(html).not.toMatch(/\sstyle="/);
  expect(html).not.toMatch(/<style[\s>]/);
  expect(html).not.toMatch(/<script(?![^>]*\bsrc=)[^>]*>/);
});

// 390px is the phone width the figures are designed for; text stays at 12px or more down to 320px. At 320px the
// step kit's own row of buttons (Back, Play, Next, counter: steps.css, not these figures) is wider than the frame,
// so that row is left out of the check at that one width; the page still does not scroll sideways.
for (const width of [1920, 1440, 1024, 820, 390, 360, 320]) {
  test(`at ${width}px: nothing scrolls sideways, nothing sticks out of a figure, text is at least 12px`, async ({ page }) => {
    await page.setViewportSize({ width, height: 900 });
    await page.goto(DEMO);
    expect(await page.evaluate(() => document.documentElement.scrollWidth - window.innerWidth)).toBeLessThanOrEqual(0);
    for (const id of FIGS) {
      const fig = page.locator(`#${id}`);
      const outside = await fig.evaluate((el, skipKitRow) => {
        const frame = el.getBoundingClientRect();
        return [...el.querySelectorAll("*")].filter((c) => {
          if (skipKitRow && c.closest(".steps-ctl")) return false;
          const r = c.getBoundingClientRect();
          return r.width > 0 && (r.right > frame.right + 0.5 || r.left < frame.left - 0.5 || c.scrollWidth > c.clientWidth + 1 && getComputedStyle(c).overflowX !== "visible");
        }).map((c) => `${c.tagName.toLowerCase()}.${c.getAttribute("class") ?? ""}`).slice(0, 5);
      }, width < 360);
      expect(outside, `${id} at ${width}px`).toEqual([]);
      expect((await textSizes(fig)).filter((t) => t.px < 12), `${id} at ${width}px`).toEqual([]);
    }
  });
}

test("layouts follow the figure's width: side by side when wide, stacked on a phone", async ({ page, javaScriptEnabled }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto(DEMO);
  const lefts = (sel: string) => page.locator(sel).evaluateAll((els) => els.map((e) => Math.round(e.getBoundingClientRect().left)));
  const tops = (sel: string) => page.locator(sel).evaluateAll((els) => els.map((e) => Math.round(e.getBoundingClientRect().top)));
  // Wide: three cards to a row, three zoom boxes in a row, the whole hypertree with its 18 unbuilt slots in place.
  const cardTops = await tops("#fig-sign-tx-steps .fst-card");
  expect(new Set(cardTops).size).toBe(3);
  expect(new Set(await tops("#fig-stateless-bytes .fsl-zoom")).size).toBe(1);
  const ghostTops = await tops("#fig-hypertree-walk .fhw-layer--0 .fhw-ghost > .ff-node");
  expect(ghostTops).toHaveLength(15);
  expect(new Set(ghostTops).size).toBe(1);
  // The leaf that signs sits exactly over the root it signs (the drawing's whole point).
  const centre = (sel: string) => page.locator(sel).evaluate((e) => { const r = e.getBoundingClientRect(); return r.left + r.width / 2; });
  const leaf2 = await centre("#fig-hypertree-walk .fhw-layer--1 .fhw-tree > .fhw-c:not(.fhw-c--root):not(.fhw-c--inner) >> nth=2");
  const root6 = await centre("#fig-hypertree-walk .fhw-layer--0 .fhw-root");
  expect(Math.abs(leaf2 - root6)).toBeLessThan(1.5);
  // Phone: one column each.
  await page.setViewportSize({ width: 390, height: 844 });
  expect(new Set(await lefts("#fig-sign-tx-steps .fst-card")).size).toBe(1);
  expect(new Set(await lefts("#fig-stateless-bytes .fsl-zoom")).size).toBe(1);
  expect(new Set(await tops("#fig-stateless-bytes .fsl-zoom")).size).toBe(3);
  // The step buttons are large enough to tap (they exist only with the script).
  if (!javaScriptEnabled) return;
  for (const btn of await page.locator("#fig-fors :is([data-steps-prev], [data-steps-next])").all()) {
    const box = await btn.boundingBox();
    expect(box && box.height >= 44 && box.width >= 44, JSON.stringify(box)).toBe(true);
  }
});

for (const theme of ["dark", "light"]) {
  test(`a11y ${theme}: no serious axe violations on the figures`, async ({ page, javaScriptEnabled }) => {
    test.skip(!javaScriptEnabled, "axe needs page scripts");
    await page.emulateMedia({ reducedMotion: "reduce" });
    await page.addInitScript((t) => { try { window.localStorage.setItem("shrincs-theme", t); } catch { /* storage unavailable */ } }, theme);
    await page.goto(DEMO);
    await expect(page.locator("html")).toHaveAttribute("data-theme", theme);
    // Scan the final pictures: every part drawn at full strength.
    for (const [id, titles] of Object.entries(STEPPED)) await goTo(page, id, titles.length);
    const r = await new AxeBuilder({ page }).include("main#main").withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"]).analyze();
    const bad = r.violations.filter((v) => v.impact === "serious" || v.impact === "critical");
    expect(bad.map((v) => `${v.id}: ${v.nodes.slice(0, 3).map((n) => n.target.join(" ")).join(", ")}`)).toEqual([]);
  });
}
