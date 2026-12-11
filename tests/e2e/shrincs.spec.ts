import AxeBuilder from "@axe-core/playwright";
import { expect, test, type Locator, type Page } from "@playwright/test";

// The "What is SHRINCS?" primer (site/src/pages/shrincs/index.astro) and its six figures
// (site/src/components/shrincs/). The page is static: every test here also runs in the no-JavaScript project, except
// the axe scans (axe needs page scripts). Layout assertions hold for any container from 1250px to 1360px of content.
const ROUTE = "/shrincs/";
const FIGS = ["fig-one-time", "fig-merkle", "fig-timeline", "fig-keys", "fig-two-paths", "fig-sign-tx"] as const;
const SECTIONS = ["signatures", "one-time", "merkle", "trust", "history", "shrincs", "transaction", "state", "status", "under-review", "sources"];

// A permalink into a repository at a full commit; a link to a section of AGENTS.md; the bug form.
const PINNED = /^https:\/\/github\.com\/[A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+\/blob\/([0-9a-f]{40})\/[^#?]+(#[a-z0-9_-]+)?$/;
const AGENTS = /^https:\/\/github\.com\/[^/]+\/[^/]+\/blob\/main\/AGENTS\.md#[a-z0-9-]+$/;
const BUG_FORM = /^https:\/\/github\.com\/[^/]+\/[^/]+\/issues\/new\?template=bug\.yml$/;
// Assembled from pieces so that this file does not contain the words it forbids.
const BANNED = new RegExp(`${["quan", "tum"].join("")}|${["p", "qc"].join("")}`, "i");

const hrefsOf = (loc: Locator) => loc.evaluateAll((as) => as.map((a) => a.getAttribute("href") ?? ""));
const overflowX = (page: Page) => page.evaluate(() => document.documentElement.scrollWidth - window.innerWidth);

/** Rendered size of every visible text node under an element, with SVG text scaled by its drawing's scale. */
const textSizes = (root: Locator) => root.evaluate((el) => {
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

// ---------------------------------------------------------------- the page

test("one h1, a three-sentence answer, one quiet status line, and the error route as the last line", async ({ page }) => {
  const res = await page.goto(ROUTE);
  expect(res?.status()).toBe(200);
  await expect(page).toHaveTitle(/^What is SHRINCS\?/);
  await expect(page.locator("h1")).toHaveCount(1);
  await expect(page.locator("h1")).toHaveText("What is SHRINCS?");
  const head = page.locator("main#main .primer-head");
  await expect(head.locator(".eyebrow")).toHaveText("Primer");
  // The answer: three sentences, each with its source.
  const lede = head.locator(".primer-lede");
  expect(await lede.evaluate((p) => (p.textContent ?? "").split(/\.\s+(?=[A-Z])/).length)).toBe(3);
  await expect(lede.locator("a")).toHaveCount(3);
  // The status is one line of text, not a box: no border around it and no panel background.
  const status = head.locator("[data-primer-status]");
  await expect(status).toHaveCount(1);
  await expect(status).toContainText("A draft proposal; its security proof is not finished");
  await expect(status.locator("a[href='/learn/']")).toHaveCount(1);
  expect(await status.evaluate((el) => { const s = getComputedStyle(el); return [s.borderLeftWidth, s.borderRightWidth, s.backgroundColor]; }))
    .toEqual(["0px", "0px", "rgba(0, 0, 0, 0)"]);
  await expect(page.locator(".orient-note")).toHaveCount(0);
  // "Found an error?" is the last thing in the article.
  const report = page.locator("main#main .primer-body > :last-child");
  await expect(report).toHaveAttribute("data-report-error", "");
  expect(BUG_FORM.test((await report.locator("a").first().getAttribute("href")) ?? "")).toBe(true);
  await expect(report).toContainText("report_bug");
  await expect(report.locator("a[href='/join/#bugs']")).toHaveCount(1);
});

test("the forbidden words appear nowhere in the built page", async ({ page }) => {
  expect(BANNED.test("Post-Quan" + "tum") && BANNED.test("a PQ" + "C leaf") && !BANNED.test("post elliptic curve cryptography")).toBe(true);
  await page.goto(ROUTE);
  // The whole document: text, attributes, link targets, comments, head.
  expect(await page.content()).not.toMatch(BANNED);
  await expect(page.locator("main#main")).toContainText("Post elliptic curve cryptography");
});

test("sections in teaching order, sentence-case headings, short paragraphs", async ({ page }) => {
  await page.goto(ROUTE);
  const h2 = page.locator("main#main .primer-body > section > h2");
  expect(await h2.evaluateAll((hs) => hs.map((h) => h.id))).toEqual(SECTIONS);
  for (const text of await page.locator("main#main :is(h2, h3)").allTextContents()) {
    // Sentence case: after the first word, a capital only starts a name or an abbreviation.
    const later = text.split(/\s+/).slice(1).filter((w) => /^[A-Z][a-z]/.test(w));
    expect(later.filter((w) => !["Bitcoin", "SHRINCS:", "Sources"].includes(w)), text).toEqual([]);
  }
  // At most five sentences in a paragraph of the article.
  const paragraphs = page.locator("main#main .primer-body .primer-col > p");
  expect(await paragraphs.count()).toBeGreaterThan(30);
  const long = await paragraphs.evaluateAll((ps) => ps
    .map((p) => ({ n: (p.textContent ?? "").split(/[.?]\)?\s+(?=[A-Z])/).length, text: (p.textContent ?? "").trim().slice(0, 50) }))
    .filter((p) => p.n > 5));
  expect(long).toEqual([]);
});

test("\"On this page\": both lists hold the same anchors, and every anchor is a section heading", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto(ROUTE);
  const side = page.locator("nav[data-toc='side']");
  const top = page.locator("details[data-toc='top']");
  const sideHrefs = await hrefsOf(side.locator("a"));
  expect(sideHrefs).toEqual(SECTIONS.map((id) => `#${id}`));
  expect(await hrefsOf(top.locator("a"))).toEqual(sideHrefs);
  for (const href of sideHrefs) await expect(page.locator(`main#main h2${href}`)).toHaveCount(1);
  // Desktop: the list sits beside the page head, in its side column; the collapsed copy is not rendered.
  await expect(side).toBeVisible();
  await expect(top).toBeHidden();
  await expect(page.locator(".primer-head nav[data-toc='side']")).toHaveCount(1);
  await expect(side).toHaveAttribute("aria-label", "On this page");
  const [listBox, ledeBox] = [await side.boundingBox(), await page.locator(".primer-lede").boundingBox()];
  expect(listBox!.x).toBeGreaterThan(ledeBox!.x + ledeBox!.width);
  expect(listBox!.y).toBeLessThan(ledeBox!.y + ledeBox!.height);
  // It is a plain list of links, not a row of tabs: no tab roles, and the links run down the list.
  await expect(page.locator("main#main [role='tablist'], main#main [role='tab']")).toHaveCount(0);
  const ys = await side.locator("a").evaluateAll((as) => as.map((a) => Math.round(a.getBoundingClientRect().top)));
  expect(new Set(ys).size).toBeGreaterThanOrEqual(5);
  // Phone: the list is a closed <details> under the page head; it opens without any script.
  await page.setViewportSize({ width: 390, height: 844 });
  await expect(side).toBeHidden();
  await expect(top).toBeVisible();
  expect(await top.evaluate((d) => (d as HTMLDetailsElement).open)).toBe(false);
  await top.locator("summary").click();
  await expect(top.locator("a").first()).toBeVisible();
  await top.locator("a[href='#state']").click();
  await expect(page).toHaveURL(/#state$/);
  await expect(page.locator("h2#state")).toBeInViewport();
});

test("six numbered figures, each with a caption, an accessible name, and a reference from the text", async ({ page }) => {
  await page.goto(ROUTE);
  const figures = page.locator("main#main figure.fig");
  await expect(figures).toHaveCount(6);
  expect(await figures.evaluateAll((fs) => fs.map((f) => f.id))).toEqual([...FIGS]);
  for (const [i, id] of FIGS.entries()) {
    const fig = page.locator(`figure#${id}`);
    await expect(fig.locator(".fig-title")).toContainText(`Fig. ${i + 1} · `);
    // The accessible name is the caption.
    const capId = await fig.getAttribute("aria-labelledby");
    expect(capId, id).toBeTruthy();
    const cap = fig.locator(`figcaption#${capId}`);
    await expect(cap).toHaveCount(1);
    expect(((await cap.textContent()) ?? "").trim().length, id).toBeGreaterThan(80);
    // One caption voice: what to take away, then "Source:" ending in a link and a full stop.
    expect(await cap.evaluate((c) => /\. Source: /.test((c.textContent ?? "").replace(/\s+/g, " ")) && c.lastElementChild?.tagName === "A" && (c.textContent ?? "").trim().endsWith(".")), id).toBe(true);
    // Every drawing is an image with a text alternative that says what it shows; nothing focusable hides inside.
    const drawings = fig.locator("[role='img']");
    expect(await drawings.count(), id).toBeGreaterThan(0);
    for (const alt of await drawings.evaluateAll((els) => els.map((e) => e.getAttribute("aria-label") ?? ""))) expect(alt.length, `${id}: ${alt}`).toBeGreaterThan(60);
    await expect(fig.locator("[role='img'] :is(a, button, input, select, textarea, summary, [tabindex])")).toHaveCount(0);
    // The text refers to the figure by number, from outside the figure.
    const refs = page.locator(`main#main .primer-body .primer-col > p a[href='#${id}']`);
    expect(await refs.count(), id).toBeGreaterThan(0);
    await expect(refs.first()).toHaveText(`Fig. ${i + 1}`);
  }
  await expect(page.locator("#fig-keys [role='img']")).toHaveAttribute("aria-label", /48-byte SHRINCS public key.*pk_seed.*sl_root.*sf_root/);
  await expect(page.locator("#fig-two-paths [role='img']")).toHaveAttribute("aria-label", /Stateful path.*Stateless path.*548 bytes.*5,777 bytes/);
});

test("every source link is the pinned specification, AGENTS.md or an internal page; nothing links elsewhere", async ({ page }) => {
  await page.goto(ROUTE);
  const main = page.locator("main#main");
  // The commit the page says it pins the specification at.
  const short = ((await main.locator("[data-pin-row='bip'] dd .mono").first().textContent()) ?? "").trim();
  expect(short).toMatch(/^[0-9a-f]{7}$/);
  const hrefs = await hrefsOf(main.locator("a"));
  const ids = new Set(await page.locator("[id]").evaluateAll((els) => els.map((e) => e.id)));
  const specLinks: string[] = [];
  for (const href of hrefs) {
    if (href.startsWith("#")) { expect(ids.has(href.slice(1)), href).toBe(true); continue; }
    if (href.startsWith("/") && !href.startsWith("//")) continue;
    expect(href).not.toContain("bitcoin/bips");
    const pinned = PINNED.exec(href);
    expect(!!pinned || AGENTS.test(href) || BUG_FORM.test(href), href).toBe(true);
    if (pinned && /\/SHRINCS\.md(#|$)/.test(href)) specLinks.push(href);
  }
  // Every link into the specification is a permalink at that one commit, and all but the file links name a heading.
  expect(specLinks.length).toBeGreaterThan(60);
  for (const href of specLinks) expect(PINNED.exec(href)![1]!.startsWith(short), href).toBe(true);
  expect(new Set(specLinks.map((h) => PINNED.exec(h)![1])).size).toBe(1);
  expect(specLinks.filter((h) => !h.includes("#")).length).toBeLessThanOrEqual(2);
  // In the article, a statement's source is a quiet link (.src); figure references and site links are ordinary links.
  expect(await main.locator(".primer-body .primer-col > :is(p, ul) a.src").count()).toBeGreaterThan(50);
  // The publications are cited by title and year: plain text, no links, no forbidden words.
  const pubs = main.locator("[data-publications] > li");
  expect(await pubs.count()).toBeGreaterThanOrEqual(10);
  await expect(main.locator("[data-publications] a")).toHaveCount(0);
  await expect(main.locator("[data-publications]")).toContainText("Constructing Digital Signatures from a One Way Function");
});

test("sizes and budgets: the specification's numbers, in the table and in the figures", async ({ page }) => {
  await page.goto(ROUTE);
  const rows = page.locator("table[data-sizes] tbody tr");
  await expect(rows).toHaveCount(3);
  await expect(rows.nth(0)).toContainText("548 bytes");
  await expect(rows.nth(0)).toContainText("At most 4,619");
  await expect(rows.nth(0)).toContainText("256 at the recommended depth of 255");
  await expect(rows.nth(1)).toContainText("256 at depth 8, about 1 million at depth 20");
  await expect(rows.nth(2)).toContainText("5,777 bytes");
  await expect(rows.nth(2)).toContainText("about 1.1 trillion");
  await expect(rows.locator("th[scope='row']")).toHaveText(["Stateful, unbalanced tree", "Stateful, balanced tree", "Stateless"]);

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
  await expect(tx.locator("ol.fbt-steps > li")).toHaveCount(6);
  await expect(tx.locator("ol.fbt-steps > li > [role='img']")).toHaveCount(6);
  await expect(tx.locator(".fbt-f--total .fbt-f-b")).toHaveText(["548 to 4,619", "5,777"]);
  await expect(tx.locator(".fbt-step").nth(2)).toContainText("before the signature is returned");
  await expect(tx.locator(".fbt-pk-hit")).toHaveText(["sf_root", "sl_root"]);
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
  // The two step-by-step figures number their steps the same way.
  await expect(page.locator("#fig-one-time .sfig-num")).toHaveText(["1", "2", "3", "4"]);
  await expect(page.locator("#fig-sign-tx .sfig-num")).toHaveText(["1", "2", "3", "4", "5", "6"]);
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

test("timeline: six dated points in order, across when the figure is wide and down on a phone", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto(ROUTE);
  const years = page.locator("#fig-timeline .tln-year");
  await expect(years).toHaveText(["1979", "1985", "2002", "2009", "2024", "2026"]);
  const boxes = async () => years.evaluateAll((els) => els.map((e) => { const r = e.getBoundingClientRect(); return { x: Math.round(r.left), y: Math.round(r.top) }; }));
  const wide = await boxes();
  // The figure lays itself out from its own width: across from 900px of drawing width.
  if (await page.locator("#fig-timeline .fa").evaluate((f) => f.clientWidth - 28 >= 900)) {
    expect(new Set(wide.map((b) => b.y)).size).toBe(1);
    expect(wide.map((b) => b.x)).toEqual(wide.map((b) => b.x).sort((p, q) => p - q));
  }
  await page.setViewportSize({ width: 390, height: 844 });
  const narrow = await boxes();
  expect(new Set(narrow.map((b) => b.x)).size).toBe(1);
  expect(new Set(narrow.map((b) => b.y)).size).toBe(6);
  // The dates are checked against the publications listed under "Sources", which the caption points to.
  await expect(page.locator("#fig-timeline figcaption a[href='#publications']")).toHaveCount(1);
  await expect(page.locator("h3#publications")).toHaveCount(1);
});

test("the two keys and the two paths sit side by side on a desktop and stack on a phone", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto(ROUTE);
  const tops = () => page.locator("#fig-keys .fbk-key").evaluateAll((els) => els.map((e) => Math.round(e.getBoundingClientRect().top)));
  const cols = () => page.locator("#fig-two-paths .fbp-col").evaluateAll((els) => els.map((e) => Math.round(e.getBoundingClientRect().left)));
  const wide = await tops();
  expect(wide).toHaveLength(2);
  expect(wide[0]).toBe(wide[1]); // public key and secret key in one row: the figure has the full width of the page
  const side = await cols();
  expect(side[1]!).toBeGreaterThan(side[0]!);
  await page.setViewportSize({ width: 390, height: 844 });
  const narrow = await tops();
  expect(narrow[1]!).toBeGreaterThan(narrow[0]!);
  const stacked = await cols();
  expect(stacked[0]).toBe(stacked[1]);
});

test("\"What is under review\" comes from the pins, links to every pinned version, and points to the governed explainer", async ({ page }) => {
  await page.goto(ROUTE);
  const sec = page.locator("main#main section[aria-labelledby='under-review']");
  const lead = sec.locator("[data-under-review]");
  const stated = Number(/(\d+) pinned revisions?/.exec((await lead.textContent()) ?? "")?.[1]);
  expect(stated).toBeGreaterThan(0);
  // The same number of pins as the baseline page lists.
  const rows = sec.locator("[data-pins] > div");
  expect(await rows.count()).toBeGreaterThanOrEqual(2);
  const spec = sec.locator("[data-pin-row='bip']");
  await expect(spec.locator("dt a")).toHaveText("SHRINCS.md");
  expect(PINNED.test((await spec.locator("dt a").getAttribute("href")) ?? "")).toBe(true);
  const node = spec.locator("dd a[href^='/node/PIN-']");
  await expect(node).toHaveCount(1);
  const all = sec.locator("a[href='/baseline/']");
  await expect(all).toHaveText("All pinned versions →");
  await expect(sec.locator("a[href='/learn/']")).toHaveCount(1);
  await expect(sec).toContainText("governed, section-by-section explainer will be published at");
  // The links resolve: the pin's own page, and the baseline page, which lists as many pins as this page states.
  expect((await page.request.get((await node.getAttribute("href"))!)).status()).toBe(200);
  await all.click();
  await expect(page).toHaveURL(/\/baseline\/$/);
  await expect(page.locator("h1")).toHaveCount(1);
  expect(await page.locator("main#main a[href^='/node/PIN-']").evaluateAll((as) => new Set(as.map((a) => a.getAttribute("href"))).size)).toBe(stated);
});

test("accuracy: the reuse rule, the growth rule, the standards and the baseline are stated as their sources state them", async ({ page }) => {
  await page.goto(ROUTE);
  const main = page.locator("main#main");
  const text = ((await main.textContent()) ?? "").replace(/\s+/g, " ");
  // A second signature lowers the revealed value on some chains, never on all of them (digit rule, WOTS+C).
  expect(text).toContain("reveals lower values on some of the chains");
  expect(text).not.toContain("more of every chain");
  // The unbalanced tree: 16 or 17 bytes per signature, except the last (FXMSS_SHAPE_UNBALANCED). Said the same way everywhere.
  const growth = text.match(/16 or 17 bytes [^.]*\./g) ?? [];
  expect(growth.length).toBeGreaterThanOrEqual(3);
  for (const sentence of growth) expect(sentence, sentence).toContain("except the last");
  await expect(page.locator("#fig-two-paths [role='img']")).toHaveAttribute("aria-label", /16 or 17 bytes more per signature in this shape, except the last/);
  // RFC 8391 is an informational RFC, and SHRINCS's own parameter set is not a standardised one.
  expect(text).not.toContain("The newer parts are standards");
  expect(text).toContain("a parameter set that is not one of the standardised ones");
  await expect(main.locator("[data-publications]")).toContainText("RFC 8391, “XMSS: eXtended Merkle Signature Scheme”, May 2018: an informational RFC");
  // SHRINCSNET is the integration under review, not "the one place"; earlier findings keep their baseline.
  expect(text).not.toContain("The one place a SHRINCS signature travels");
  expect(text).not.toContain("and no others");
  await expect(main.locator("[data-under-review] a.src")).toHaveAttribute("href", AGENTS);
  // Fig. 1 and Fig. 5 name the section each number comes from.
  const captionAnchors = (id: string) => page.locator(`#${id} figcaption a`).evaluateAll((as) => as.map((a) => (a.getAttribute("href") ?? "").split("#")[1] ?? ""));
  expect(await captionAnchors("fig-one-time")).toEqual(expect.arrayContaining(["stateful-parameters", "stateful-constants"]));
  expect(await captionAnchors("fig-two-paths")).toEqual(expect.arrayContaining([
    "overview", "stateless-parameters", "fxmss_shape_balanced", "why-combine-stateful-and-stateless-signatures",
    "why-not-use-a-standardized-slh-dsa-parameter-set", "on-managing-state",
  ]));
});

// ---------------------------------------------------------------- layout

// 390px is the phone width the page is designed for; the drawings keep their text at 11px or more down to 360px.
// At 320px nothing may overflow, but the tree drawings are allowed to shrink further.
for (const width of [1440, 1280, 1100, 1000, 820, 390, 360, 320]) {
  test(`at ${width}px: nothing scrolls sideways, nothing leaves its figure${width >= 360 ? ", text is at least 11px" : ""}`, async ({ page }) => {
    await page.setViewportSize({ width, height: 900 });
    await page.goto(ROUTE);
    expect(await overflowX(page)).toBeLessThanOrEqual(0);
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

test("the page uses the whole container: text in two columns or beside its figure, never one narrow column", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto(ROUTE);
  const m = await page.evaluate(() => {
    const box = (e: Element) => { const r = e.getBoundingClientRect(); return { l: Math.round(r.left), r: Math.round(r.right), t: Math.round(r.top), w: Math.round(r.width) }; };
    const all = (sel: string) => [...document.querySelectorAll(sel)];
    const p = document.querySelector(".primer-body .primer-col > p")!;
    return {
      body: box(document.querySelector(".primer-body")!),
      ch: Math.max(...all(".primer-body .primer-col > p").map((e) => box(e).w)) / (parseFloat(getComputedStyle(p).fontSize) * 0.6),
      cols: all(".primer-body .primer-cols").map((g) => [...g.children].map(box)),
      pairs: all(".primer-body .primer-pair").map((g) => ({ text: box(g.querySelector(":scope > .primer-col")!), fig: box(g.querySelector(":scope > figure")!) })),
      full: all(".primer-body > section > figure.fig").map((f) => ({ id: f.id, ...box(f) })),
    };
  });
  // No line of text is longer than about 72 characters of body text (a Plex Sans digit is 0.6em wide).
  expect(m.ch).toBeGreaterThan(40);
  expect(m.ch).toBeLessThan(76);
  // Two columns of text, side by side, from one edge of the container to the other.
  expect(m.cols.length).toBeGreaterThanOrEqual(8);
  for (const [a, b] of m.cols) {
    expect(a!.t).toBe(b!.t);
    expect(a!.l).toBe(m.body.l);
    expect(b!.l).toBeGreaterThanOrEqual(a!.r);
    expect(b!.r).toBe(m.body.r);
  }
  // Text beside its figure.
  expect(m.pairs).toHaveLength(2);
  for (const { text, fig } of m.pairs) {
    expect(text.t).toBe(fig.t);
    expect(text.l).toBe(m.body.l);
    expect(fig.l).toBeGreaterThan(text.r);
    expect(fig.r).toBe(m.body.r);
    expect(fig.w).toBeGreaterThan(text.w);
  }
  // The larger figures run the full width.
  expect(m.full.map((f) => f.id)).toEqual(["fig-timeline", "fig-keys", "fig-two-paths", "fig-sign-tx"]);
  for (const f of m.full) expect([f.l, f.r]).toEqual([m.body.l, m.body.r]);
  // On a phone everything is one column, in reading order.
  await page.setViewportSize({ width: 390, height: 844 });
  const lefts = await page.locator(".primer-body :is(.primer-col, figure.fig)").evaluateAll((els) => els.map((e) => Math.round(e.getBoundingClientRect().left)));
  expect(new Set(lefts).size).toBe(1);
});

test("phone: the tables become one block for each row, every value under the name of its column", async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto(ROUTE);
  for (const sel of ["table[data-pow-table]", "table[data-sizes]"]) {
    const table = page.locator(sel);
    // Still a table to assistive technology.
    await expect(table).toHaveAttribute("role", "table");
    await expect(table.locator("tbody tr").first()).toHaveAttribute("role", "row");
    const box = table.locator("xpath=..");
    expect(await box.evaluate((el) => el.scrollWidth - el.clientWidth)).toBeLessThanOrEqual(1);
    const labels = await table.locator("tbody td").evaluateAll((tds) => tds.map((td) => [td.getAttribute("data-th"), getComputedStyle(td, "::before").content]));
    expect(labels.length).toBeGreaterThan(5);
    for (const [name, shown] of labels) expect(shown).toBe(`"${name}"`);
  }
  // With room (more than 600px for the table's box) they are ordinary tables with a header row and no cell labels.
  await page.setViewportSize({ width: 1440, height: 900 });
  for (const sel of ["table[data-pow-table]", "table[data-sizes]"]) {
    const table = page.locator(sel);
    const roomy = await table.locator("xpath=..").evaluate((el) => el.clientWidth > 600);
    expect(await table.locator("tbody td").first().evaluate((td) => getComputedStyle(td, "::before").content)).toBe(roomy ? "none" : `"${await table.locator("tbody td").first().getAttribute("data-th")}"`);
    expect(await table.evaluate((t) => getComputedStyle(t).display)).toBe(roomy ? "table" : "block");
    expect(await table.locator("xpath=..").evaluate((el) => el.scrollWidth - el.clientWidth)).toBeLessThanOrEqual(1);
  }
});

// ---------------------------------------------------------------- no script, no inline code

test("the page needs no script: no inline styles or scripts, and nothing of its own to load", async ({ page }) => {
  await page.goto(ROUTE);
  const html = await page.content();
  expect(html).not.toMatch(/\sstyle="/);
  expect(html).not.toMatch(/<style[\s>]/);
  expect(html).not.toMatch(/<script(?![^>]*\bsrc=)[^>]*>/);
  await expect(page.locator("script[src*='shrincs']")).toHaveCount(0);
});

test("with JavaScript off: every section, figure and link is there, and the page list still works", async ({ browser }) => {
  const context = await browser.newContext({ javaScriptEnabled: false, viewport: { width: 390, height: 844 } });
  const page = await context.newPage();
  try {
    const res = await page.goto(ROUTE);
    expect(res?.status()).toBe(200);
    await expect(page.locator("h1")).toHaveText("What is SHRINCS?");
    for (const id of SECTIONS) await expect(page.locator(`h2#${id}`)).toBeVisible();
    for (const id of FIGS) {
      await expect(page.locator(`figure#${id}`)).toBeVisible();
      await expect(page.locator(`figure#${id} figcaption`)).toBeVisible();
    }
    await expect(page.locator("table[data-sizes]")).toBeVisible();
    await expect(page.locator("[data-pins]")).toBeVisible();
    // <details> is native: it opens and its links jump to their sections with no script.
    const top = page.locator("details[data-toc='top']");
    await top.locator("summary").click();
    await top.locator("a[href='#under-review']").click();
    await expect(page).toHaveURL(/#under-review$/);
    await expect(page.locator("h2#under-review")).toBeInViewport();
  } finally {
    await context.close();
  }
});

// ---------------------------------------------------------------- accessibility

for (const theme of ["dark", "light"] as const) {
  test(`a11y ${theme}: no serious axe violations`, async ({ page, javaScriptEnabled }) => {
    test.skip(!javaScriptEnabled, "axe needs page scripts");
    await page.emulateMedia({ colorScheme: theme });
    await page.addInitScript((t) => { try { window.localStorage.setItem("shrincs-theme", t); } catch { /* storage unavailable */ } }, theme);
    await page.goto(ROUTE);
    await expect(page.locator("html")).toHaveAttribute("data-theme", theme);
    const r = await new AxeBuilder({ page }).withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"]).analyze();
    const bad = r.violations.filter((v) => v.impact === "serious" || v.impact === "critical");
    expect(bad.map((v) => `${v.id}: ${v.nodes.slice(0, 3).map((n) => n.target.join(" ")).join(", ")}`)).toEqual([]);
  });
}

test("phone: every link in the text is a target of 24px or more", async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto(ROUTE);
  const small = await page.locator("main#main .primer a[href], main#main .primer summary").evaluateAll((els) => els
    .filter((el) => { const s = getComputedStyle(el); const r = el.getBoundingClientRect(); return s.display !== "none" && s.visibility !== "hidden" && r.width > 0 && r.height > 0; })
    .map((el) => ({ text: (el.textContent ?? "").trim().slice(0, 24), h: Math.round(el.getClientRects()[0]!.height * 10) / 10 }))
    .filter((t) => t.h < 24));
  expect(small).toEqual([]);
});
