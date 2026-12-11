import AxeBuilder from "@axe-core/playwright";
import { expect, test, type Locator, type Page } from "@playwright/test";

// The four stateful-path figures of the "What is SHRINCS?" primer (FigStatefulWalk, FigShapes, FigGrowth,
// FigStateFlow), checked on their demo page. If the demo page is removed, point ROUTE at /shrincs/ and drop the two
// "-pair" figures and the test of the page itself. The step kit has its own spec (steps.spec.ts); what is checked here
// is what each step shows in these figures.
const ROUTE = "/shrincs/p2-c/";
const WALK = "#fig-stateful-walk";
const SHAPES = "#fig-shapes";
const GROWTH = "#fig-growth";
const FLOW = "#fig-state-flow";
const ALL = [WALK, SHAPES, GROWTH, "#fig-shapes-pair", "#fig-growth-pair", FLOW];
const CSP = "default-src 'self'; script-src 'self'; style-src 'self'; img-src 'self' data:; font-src 'self'";
const PINNED = /^https:\/\/github\.com\/[A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+\/blob\/[0-9a-f]{40}\/[^#]+#[a-z0-9_-]+$/;
const WALK_TITLES = ["The counter picks a leaf", "That leaf signs the message", "Add one sibling hash", "The verifier rebuilds the root",
  "Second signature: one level deeper", "Third signature: deeper again", "The last two leaves"];
const FLOW_TITLES = ["Read the stored counter", "Store the next value first", "Sign with the old value", "Release the signature",
  "A restored copy rewinds it", "Same leaf, a different message", "No trusted counter: sign statelessly", "At the last leaf"];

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

/** Open the page with motion reduced, so that no figure plays by itself and the test steps by hand. */
async function openStill(page: Page, width = 1440) {
  await page.emulateMedia({ reducedMotion: "reduce" });
  await page.setViewportSize({ width, height: 900 });
  await page.goto(ROUTE);
}

/** Press Next until the figure is at `step`. */
async function goTo(fig: Locator, step: number) {
  const next = fig.locator("[data-steps-next]");
  for (let at = Number(await fig.getAttribute("data-step")); at < step; at++) await next.click();
  await expect(fig).toHaveAttribute("data-step", String(step));
}

/** Rendered size of every visible text node in the figure. */
const textSizes = (fig: Locator) => fig.evaluate((el) => {
  const out: { px: number; text: string }[] = [];
  const walk = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
  while (walk.nextNode()) {
    const parent = walk.currentNode.parentElement;
    if (!parent || !(walk.currentNode.textContent ?? "").trim()) continue;
    const cs = getComputedStyle(parent);
    const box = parent.getBoundingClientRect();
    if (cs.display === "none" || cs.visibility === "hidden" || box.width <= 1 || box.height <= 1 || parent.closest("details:not([open]) > :not(summary)")) continue;
    out.push({ px: parseFloat(cs.fontSize), text: (walk.currentNode.textContent ?? "").trim().slice(0, 30) });
  }
  return out;
});

test("demo page: noindex, six figures in the shared frame, sourced captions, no inline styles, no banned word", async ({ page }) => {
  const res = await page.goto(ROUTE);
  expect(res?.status()).toBe(200);
  await expect(page.locator("h1")).toHaveText("Stateful path figures");
  await expect(page.locator("meta[name='robots']")).toHaveAttribute("content", "noindex, nofollow");
  await expect(page.locator("main figure.fig")).toHaveCount(ALL.length);
  await expect(page.locator("figure[data-steps]")).toHaveCount(2);
  await expect(page.locator("script[src='/js/shrincs-steps.js']")).toHaveCount(1);
  for (const id of ALL) {
    const fig = page.locator(id);
    await expect(fig.locator(".fig-title")).toContainText(/^Fig\. \d+ · /);
    // The caption ends with a source link and a full stop, and every link is a pinned permalink or an internal page.
    const cap = fig.locator("figcaption");
    await expect(cap).toHaveCount(1);
    expect(await cap.evaluate((c) => c.lastElementChild?.tagName === "A" && c.lastChild?.previousSibling === c.lastElementChild && (c.lastChild?.textContent ?? "").trim() === "."), id).toBe(true);
    const hrefs = await fig.locator("a").evaluateAll((as) => as.map((a) => a.getAttribute("href") ?? ""));
    expect(hrefs.length, id).toBeGreaterThanOrEqual(3);
    for (const href of hrefs) expect(PINNED.test(href) || href === "/baseline/", `${id} ${href}`).toBe(true);
    // Every drawing has a text alternative, and nothing focusable is hidden inside one.
    const labels = await fig.locator("[role='img']").evaluateAll((els) => els.map((e) => e.getAttribute("aria-label") ?? ""));
    expect(labels.length, id).toBeGreaterThan(0);
    for (const label of labels) expect(label.length, label).toBeGreaterThan(40);
    await expect(fig.locator("[role='img'] :is(a, button, input, select, textarea, summary, [tabindex])")).toHaveCount(0);
  }
  const html = await page.content();
  expect(html).not.toMatch(/\sstyle="/);
  expect(html).not.toMatch(/<style[\s>]/);
  expect(html).not.toMatch(/<script(?![^>]*\bsrc=)[^>]*>/);
  // Assembled from pieces so that this file does not itself contain the first word.
  const banned = new RegExp(`${["quan", "tum"].join("")}|\\b${["p", "qc"].join("")}\\b`, "i");
  expect(html).not.toMatch(banned);
  // Words this page does not use for the stateless path or for the keys.
  expect(await page.locator("main").innerText()).not.toMatch(/fallback|emergency|backup path|private key|unlimited|\bproven\b/i);
});

test("the stateful walk states the sizes, to scale, and adds up byte by byte", async ({ page }) => {
  await page.goto(ROUTE);
  const fig = page.locator(WALK);
  await expect(fig).toHaveAttribute("data-steps-count", "7");
  await expect(fig.locator(".steps-list > li .steps-title")).toHaveText(WALK_TITLES);
  await expect(fig.locator(".fsw-bar .fsw-bar-l")).toHaveText(["Counter 0", "Counter 1", "Counter 2", "Counter 254", "Counter 255"]);
  await expect(fig.locator(".fsw-bar .fsw-bar-v b")).toHaveText(["548", "564", "580", "4,619", "4,619"]);
  // Every bar is drawn in a box 4,619 units wide, its three parts at their byte counts, end to end.
  const bars = await fig.locator("svg.fsw-bar-g").evaluateAll((svgs) => svgs.map((s) => {
    const w = (c: string) => Number(s.querySelector(c)?.getAttribute("width"));
    const x = (c: string) => Number(s.querySelector(c)?.getAttribute("x"));
    return { box: s.getAttribute("viewBox"), stretch: s.getAttribute("preserveAspectRatio"), parts: [w(".fsw-seg--head"), w(".fsw-seg--ots"), w(".fsw-seg--sib")], starts: [x(".fsw-seg--head"), x(".fsw-seg--ots"), x(".fsw-seg--sib")] };
  }));
  expect(bars.map((b) => b.parts)).toEqual([[18, 514, 16], [18, 514, 32], [18, 514, 48], [25, 514, 4080], [25, 514, 4080]]);
  for (const b of bars) {
    expect(b).toMatchObject({ box: "0 0 4619 10", stretch: "none" });
    expect(b.starts).toEqual([0, b.parts[0]!, b.parts[0]! + b.parts[1]!]);
  }
  const drawn = await fig.locator("svg.fsw-bar-g").evaluateAll((svgs) => svgs.map((s) => {
    const w = (c: string) => s.querySelector(c)!.getBoundingClientRect().width;
    return (w(".fsw-seg--head") + w(".fsw-seg--ots") + w(".fsw-seg--sib")) / w(".fsw-track");
  }));
  expect(drawn[0]!).toBeCloseTo(548 / 4619, 2);
  expect(drawn[2]!).toBeCloseTo(580 / 4619, 2);
  expect(drawn[4]!).toBeCloseTo(1, 2);
  // The byte table of the first signature: six fields, 548 bytes, offsets that run on from each other.
  const rows = await fig.locator(".fsw-tbl tbody tr").evaluateAll((trs) => trs.map((tr) => [...tr.children].map((c) => (c.textContent ?? "").trim())));
  expect(rows.map((r) => r[0])).toEqual(["0", "1 to 16", "17", "18 to 19", "20 to 531", "532 to 547"]);
  expect(rows.map((r) => Number(r[1]))).toEqual([1, 16, 1, 2, 512, 16]);
  expect(rows.map((r) => Number(r[1])).reduce((a, b) => a + b, 0)).toBe(548);
  await expect(fig.locator(".fsw-tbl tfoot td").first()).toHaveText("548");
  await expect(fig.locator(".fsw-tbl tbody tr").first()).toContainText("Here 254");
  // The tree: five numbered leaves at the top, the last two at the bottom, and a text alternative that says so.
  await expect(fig.locator(".fsw-tree .fe-leaf")).toHaveText(["0", "1", "2", "3", "4", "255", "254"]);
  await expect(fig.locator(".fsw-draw[role='img']")).toHaveAttribute("aria-label", /unbalanced tree of depth 255.*the leaf at depth 1 is numbered 0.*255 on the left and 254 on the right/);
  await expect(fig.locator(".fsw-nums dt")).toHaveCount(6);
  await expect(fig.locator(".fsw-nums")).toContainText("133,326");
  await expect(fig.locator(".fsw-nums")).toContainText("255 to 509");
});

test("the two shapes: drawings, eight aligned rows of facts, one verifier", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto(ROUTE);
  const fig = page.locator(SHAPES);
  await expect(fig.locator(".fsh-name")).toHaveText(["Unbalanced", "Balanced"]);
  // Unbalanced at depth 5: six leaves, one per level and two at the bottom. Balanced at depth 3: eight, all in one row.
  const u = fig.locator(".fsh-tree--u"), b = fig.locator(".fsh-tree--b");
  expect((await u.locator(".fe-leaf").allInnerTexts()).map(Number).sort((x, y) => x - y)).toEqual([0, 1, 2, 3, 4, 5]);
  await expect(b.locator(".fe-leaf")).toHaveText(["0", "1", "2", "3", "4", "5", "6", "7"]);
  const uTops = await u.locator(".fe-leaf").evaluateAll((els) => els.map((e) => [Number(e.textContent), Math.round(e.getBoundingClientRect().top), Math.round(e.getBoundingClientRect().left)]));
  const top = Object.fromEntries(uTops.map(([c, t]) => [c, t])), left = Object.fromEntries(uTops.map(([c, , l]) => [c, l]));
  for (let c = 0; c < 4; c++) expect(top[c + 1]!, `leaf ${c + 1} is below leaf ${c}`).toBeGreaterThan(top[c]!);
  expect(top[5]).toBe(top[4]); // the last two share the deepest level
  expect(left[5]!).toBeLessThan(left[4]!); // and the last counter takes the left one
  expect(new Set(await b.locator(".fe-leaf").evaluateAll((els) => els.map((e) => Math.round(e.getBoundingClientRect().top)))).size).toBe(1);
  await expect(u).toHaveAttribute("aria-label", /unbalanced tree drawn at depth 5.*Leaf 5 is the left-hand leaf at depth 5/);
  await expect(b).toHaveAttribute("aria-label", /balanced tree drawn at depth 3.*8 leaves in one row/);
  // Eight facts a shape, the two columns row by row at the same height.
  const cols = fig.locator(".fsh-col");
  await expect(cols).toHaveCount(2);
  for (const i of [0, 1]) await expect(cols.nth(i).locator(".fsh-row")).toHaveCount(8);
  const rowTops = await cols.evaluateAll((cs) => cs.map((c) => [...c.querySelectorAll(".fsh-row")].map((r) => Math.round(r.getBoundingClientRect().top))));
  expect(rowTops[0]).toEqual(rowTops[1]);
  const heads = await fig.locator(".fsh-rh").evaluateAll((els) => els.map((e) => Math.round(e.getBoundingClientRect().top)));
  expect(heads).toEqual(rowTops[0]);
  // Each cell still names its row for assistive technology.
  expect(await cols.nth(1).locator(".fsh-row dt").allTextContents()).toEqual(await fig.locator(".fsh-rh").allTextContents());
  await expect(cols.nth(0)).toContainText("548 bytes first, then 16 or 17 more each time, up to 4,619");
  await expect(cols.nth(0)).toContainText("32 at depth 31, 256 at depth 255");
  await expect(cols.nth(0)).toContainText("309,054 at depth 31; 425,982 at depth 255");
  await expect(cols.nth(1)).toContainText("660 at depth 8, 854 at depth 20");
  await expect(cols.nth(1)).toContainText("425,982 at depth 8; 547,649,022 at depth 20");
  await expect(fig.locator(".fsh-strip")).toContainText("One verifier for both.");
});

test("the size chart: lines in data units, marks on the data, and a table of the same numbers", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto(ROUTE);
  const fig = page.locator(GROWTH);
  const plot = fig.locator(".fgr-plot");
  await expect(plot).toHaveAttribute("role", "img");
  await expect(plot).toHaveAttribute("aria-label", /from 548 bytes at counter 0.*to 4,619 at counters 254 and 255.*5,777 bytes, above every stateful size/);
  const svg = fig.locator("svg.fgr-svg");
  await expect(svg).toHaveAttribute("viewBox", "0 0 256 6000");
  await expect(svg).toHaveAttribute("preserveAspectRatio", "none");
  const d = (await svg.locator("path.fgr-line--u").getAttribute("d")) ?? "";
  expect(d.startsWith("M0 5452H1V5436H2V5420H3")).toBe(true); // 548, 564, 580: one tread a counter
  expect(d.endsWith("H255V1381H256")).toBe(true); // 4,619 for the last two counters
  expect(d.match(/H/g)).toHaveLength(256);
  const level = async (cls: string) => Number(await svg.locator(`line.${cls}`).getAttribute("y1"));
  expect([await level("fgr-line--sl"), await level("fgr-line--b20"), await level("fgr-line--b8")]).toEqual([6000 - 5777, 6000 - 854, 6000 - 660]);
  // The HTML marks sit on the line: the middle of each mark is at its counter and its size.
  const box = (await plot.boundingBox())!;
  const mid = async (sel: string) => { const m = (await fig.locator(sel).boundingBox())!; return { x: m.x + m.width / 2 - box.x, y: box.y + box.height - (m.y + m.height / 2) }; };
  for (const [sel, counter, bytes] of [[".fgr-mark.fgr-x--first", 0, 548], [".fgr-mark.fgr-x--cross", 7, 660], [".fgr-mark.fgr-x--cross20", 19, 854], [".fgr-mark.fgr-x--last", 255, 4619]] as const) {
    const m = await mid(sel);
    expect(Math.abs(m.x - ((counter + 0.5) / 256) * box.width), `${sel} x`).toBeLessThan(1);
    expect(Math.abs(m.y - (bytes / 6000) * box.height), `${sel} y`).toBeLessThan(1);
  }
  // No label covers another.
  const labels = await fig.locator(".fgr-l").evaluateAll((els) => els.filter((e) => getComputedStyle(e).display !== "none").map((e) => { const r = e.getBoundingClientRect(); return { t: (e.textContent ?? "").trim().slice(0, 24), l: r.left, r: r.right, top: r.top, b: r.bottom }; }));
  expect(labels.length).toBe(6);
  for (let i = 0; i < labels.length; i++) for (let j = i + 1; j < labels.length; j++) {
    const a = labels[i]!, c = labels[j]!;
    expect(a.r <= c.l || c.r <= a.l || a.b <= c.top || c.b <= a.top, `${a.t} / ${c.t}`).toBe(true);
  }
  // The table view: twelve counters, the same numbers.
  const rows = await fig.locator(".fgr-tbl tbody tr").evaluateAll((trs) => trs.map((tr) => [...tr.children].map((c) => (c.textContent ?? "").trim())));
  expect(rows.map((r) => r[0])).toEqual(["0", "1", "2", "3", "7", "8", "15", "31", "63", "127", "254", "255"]);
  expect(rows.map((r) => r[1])).toEqual(["1", "2", "3", "4", "8", "9", "16", "32", "64", "128", "255", "255"]);
  expect(rows.map((r) => r[2])).toEqual(["548", "564", "580", "596", "660", "677", "789", "1,047", "1,563", "2,587", "4,619", "4,619"]);
  await expect(fig.locator(".fgr-flat")).toHaveText(/660 bytes at each of its 256 counters.*854 bytes at every counter.*5,777 bytes every time/s);
  await expect(fig.locator(".fgr-note")).toContainText("Only 548, 4,619 and 5,777 are printed in the specification.");
  await expect(fig.locator(".fgr-read > li")).toHaveCount(3);
  await expect(fig.locator(".fgr-read")).toContainText("1,158 bytes smaller");
});

test("the size chart on a phone: short labels in the plot, every line named in the list under it", async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto(ROUTE);
  const fig = page.locator(GROWTH);
  await expect(fig.locator(".fgr-key > li")).toHaveCount(5);
  for (const name of ["Unbalanced, depth 255", "Balanced, depth 8", "Balanced, depth 20", "Stateless"]) await expect(fig.locator(".fgr-key")).toContainText(name);
  expect(await fig.locator(".fgr-l--umax").innerText()).toBe("4,619");
  expect(await fig.locator(".fgr-l--sl").innerText()).toBe("Stateless: 5,777");
  await expect(fig.locator(".fgr-l--b20")).toBeHidden();
  const plot = (await fig.locator(".fgr-plot").boundingBox())!;
  for (const l of await fig.locator(".fgr-l").evaluateAll((els) => els.filter((e) => getComputedStyle(e).display !== "none").map((e) => { const r = e.getBoundingClientRect(); return { l: r.left, r: r.right }; }))) {
    expect(l.l).toBeGreaterThanOrEqual(plot.x - 1);
    expect(l.r).toBeLessThanOrEqual(plot.x + plot.width + 13);
  }
});

test("the state flow: eight cards in three groups, each with storage, signer and out", async ({ page }) => {
  await page.goto(ROUTE);
  const fig = page.locator(FLOW);
  await expect(fig).toHaveAttribute("data-steps-count", "8");
  await expect(fig.locator(".steps-list > li .steps-title")).toHaveText(FLOW_TITLES);
  await expect(fig.locator(".fsf-group > .fe-h")).toHaveText(["The order that keeps the rule", /^What the rule prevents\s*the rules forbid this$/, "When the signer signs statelessly instead"]);
  const cards = fig.locator(".fsf-card");
  await expect(cards).toHaveCount(8);
  await expect(cards.locator(".fsf-t")).toHaveText(FLOW_TITLES.map((t, i) => `${i + 1}${t}`));
  for (let i = 0; i < 8; i++) await expect(cards.nth(i).locator(".fsf-slot > .fe-label")).toHaveText(["Storage", "Signer", "Out"]);
  // Store, then sign: the stored value is already 4 in the card where leaf 3 signs.
  await expect(cards.locator(".fsf-store")).toHaveText(["counter: 3", "counter: 4", "counter: 4", "counter: 4", "counter: 3", "counter: 4", "counter: ?", "used up"]);
  await expect(cards.nth(2).locator(".fe-leaf--key")).toHaveText("3");
  await expect(cards.nth(2).locator(".fsf-none")).toHaveText("nothing yet");
  await expect(cards.nth(3).locator(".fsf-token")).toHaveText("signature: leaf 3, message A");
  // The reuse: leaf 3 is spent yet marked next, then signs again; the two signatures are ringed.
  await expect(cards.nth(4).locator(".fsf-lf", { has: page.locator(".fsf-next") }).locator(".fe-leaf")).toHaveText("3");
  await expect(cards.nth(4).locator(".fsf-lf", { has: page.locator(".fsf-next") }).locator(".fe-leaf")).not.toHaveClass(/fe-leaf--unused|fe-leaf--key/);
  await expect(cards.nth(5).locator(".fe-leaf--key")).toHaveText("3");
  await expect(cards.nth(5).locator(".fsf-tokens.is-ring .fsf-token")).toHaveText(["leaf 3, message A", "leaf 3, message B"]);
  await expect(fig.locator(".fsf-tokens.is-ring")).toHaveCount(1);
  expect(await cards.nth(5).locator(".fsf-tokens.is-ring").evaluate((e) => getComputedStyle(e).outlineStyle)).toBe("solid");
  // Stateless instead: the stateful path is refused, the stateless one signs, 5,777 bytes.
  await expect(cards.nth(6).locator(".fsf-path")).toHaveText([/^stateful path\s*refuse$/, /^stateless path\s*signs$/]);
  await expect(cards.nth(6).locator(".fsf-token")).toHaveText("stateless signature: 5,777 bytes, no counter");
  await expect(cards.nth(7).locator(".fsf-sub")).toHaveText("recorded before signing");
  for (const label of await fig.locator(".fsf-strip").evaluateAll((els) => els.map((e) => `${e.getAttribute("role")}: ${e.getAttribute("aria-label")}`))) expect(label).toMatch(/^img: .{30,}/);
  // No red: nothing in the figure is drawn in the site's alarm colour.
  const bad = await page.evaluate(() => getComputedStyle(document.documentElement).getPropertyValue("--color-bad").trim());
  if (bad) {
    const probe = await page.evaluate((v) => { const e = document.createElement("span"); e.className = "fe-probe"; document.body.append(e); e.style.color = v; const c = getComputedStyle(e).color; e.remove(); return c; }, bad);
    const used = await fig.evaluate((el, c) => [...el.querySelectorAll("*")].filter((e) => { const s = getComputedStyle(e); return s.color === c || s.backgroundColor === c || s.borderTopColor === c || s.outlineColor === c; }).length, probe);
    expect(used).toBe(0);
  }
});

test("no JavaScript: both stepped figures show the final picture and every step as a numbered list", async ({ page, javaScriptEnabled }) => {
  test.skip(javaScriptEnabled, "no-JS project only");
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto(ROUTE);
  for (const [id, count] of [[WALK, 7], [FLOW, 8]] as const) {
    const fig = page.locator(id);
    await expect(fig).not.toHaveAttribute("data-steps-ready", /.*/);
    const items = fig.locator(".steps-list > li");
    await expect(items).toHaveCount(count);
    for (let i = 0; i < count; i++) await expect(items.nth(i)).toBeVisible();
    await expect(fig.locator("[data-steps-controls]")).toBeHidden();
    await expect(fig.locator(".is-wait, .is-on, .is-past")).toHaveCount(0);
    const parts = await fig.locator("[data-on]:not(.fsw-auth)").evaluateAll((els) => els.map((e) => { const s = getComputedStyle(e); return `${s.opacity} ${s.visibility}`; }));
    expect(parts.length).toBeGreaterThan(7);
    expect(new Set(parts)).toEqual(new Set(["1 visible"]));
  }
  // The walk's final picture: counters 0 to 2 spent, 3 and 4 unused, no sibling marks, a plain root, the last two leaves marked.
  const walk = page.locator(WALK);
  const leaves = await walk.locator(".fsw-tree .fe-leaf").evaluateAll((els) => els.map((e) => `${e.textContent}:${getComputedStyle(e).textDecorationLine}`));
  expect(leaves).toEqual(["0:line-through", "1:line-through", "2:line-through", "3:none", "4:none", "255:none", "254:none"]);
  for (const v of await walk.locator(".fsw-auth").evaluateAll((els) => els.map((e) => getComputedStyle(e).visibility))) expect(v).toBe("hidden");
  const colours = await walk.evaluate((el) => {
    const c = (sel: string, prop: "backgroundColor" | "borderBottomColor" | "color") => getComputedStyle(el.querySelector(sel)!)[prop];
    return { root: c(".fsw-root", "backgroundColor"), unused: c(".fsw-tree .fe-leaf--unused", "backgroundColor"), brace: c(".fsw-brace", "borderBottomColor"), lastHead: c(".fsw-lastl-h", "color"), seg: getComputedStyle(el.querySelector(".fsw-seg--ots")!).fill };
  });
  expect(colours.root).toBe(colours.unused); // not green: nothing is being verified in the final picture
  expect(colours.brace).toBe(colours.seg); // the accent
  // The flow's final picture: every card readable, none marked as the current one.
  const flow = page.locator(FLOW);
  await expect(flow.locator(".fsf-card")).toHaveCount(8);
  const borders = await flow.locator(".fsf-card").evaluateAll((els) => els.map((e) => getComputedStyle(e).borderTopColor));
  expect(new Set(borders).size).toBe(1);
});

test("stepping the walk: leaf, signature, sibling hash, verified root, then deeper leaves and the last two", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  const problems = await withCsp(page);
  await openStill(page);
  const fig = page.locator(WALK);
  await expect(fig).toHaveAttribute("data-steps-ready", "");
  await expect(fig).toHaveAttribute("data-step", "1");
  const leaf = (c: number) => fig.locator(".fsw-tree .fe-leaf").nth(c);
  const colour = (l: Locator, prop: string) => l.evaluate((e, p) => getComputedStyle(e).getPropertyValue(p), prop);
  const accent = await colour(fig.locator(".fsw-sw--ots"), "background-color");
  const plain = await colour(fig.locator(".fsw-tree .fe-leaf--unused").first(), "background-color");

  // 1: counter 0 selects the leaf at depth 1. Nothing is spent, nothing is signed, the byte table waits.
  await expect(leaf(0)).toHaveClass(/is-on/);
  expect(await colour(leaf(0), "background-color")).toBe(accent);
  for (const c of [1, 2]) { await expect(leaf(c)).toHaveClass(/is-wait/); expect(await colour(leaf(c), "background-color")).toBe(plain); expect(await colour(leaf(c), "opacity")).toBe("1"); }
  await expect(fig.locator(".fsw-chip").first()).toHaveClass(/is-on/);
  await expect(fig.locator(".fsw-panel--bytes")).toHaveClass(/is-wait/);
  await expect(fig.locator(".fsw-bar-l").first()).toHaveClass(/is-wait/);
  await expect(fig.locator(".fsw-auth.is-on, .fsw-inner.is-on")).toHaveCount(0);

  // 2: the one-time signature, 514 bytes, with its header: the fixed parts of the first bar light up.
  await goTo(fig, 2);
  const first = fig.locator(".fsw-bar").first();
  await expect(first.locator(".fsw-seg--ots")).toHaveClass(/is-on/);
  await expect(first.locator(".fsw-seg--head")).toHaveClass(/is-on/);
  await expect(first.locator(".fsw-seg--sib")).toHaveClass(/is-wait/);
  await expect(fig.locator(".fsw-bar").nth(1).locator(".fsw-seg--ots")).toHaveClass(/is-wait/);

  // 3: one sibling hash, the inner node at depth 1; the total and the byte table appear.
  await goTo(fig, 3);
  await expect(fig.locator(".fsw-inner.is-on")).toHaveCount(1);
  expect(await colour(fig.locator(".fsw-inner.is-on"), "border-top-style")).toBe("dashed");
  await expect(first.locator(".fsw-seg--sib")).toHaveClass(/is-on/);
  await expect(first.locator(".fsw-bar-v")).toHaveClass(/is-on/);
  await expect(fig.locator(".fsw-panel--bytes")).toHaveClass(/is-on/);

  // 4: the verifier's root is green and marked as equal to sf_root; the two edges into it are lit.
  await goTo(fig, 4);
  await expect(fig.locator(".fsw-root")).toHaveClass(/is-on/);
  const good = await colour(fig.locator(".fig-sw--ok"), "background-color");
  expect(await colour(fig.locator(".fsw-root"), "background-color")).toBe(good);
  expect(await colour(fig.locator(".fsw-eq"), "color")).toBe(good);
  await expect(fig.locator(".fsw-edges line.is-on")).toHaveCount(2);

  // 5: leaf 0 is spent and is now a sibling hash; leaf 1 signs; the root is plain again.
  await goTo(fig, 5);
  await expect(leaf(0)).toHaveClass(/is-past/);
  expect(await colour(leaf(0), "text-decoration-line")).toBe("line-through");
  await expect(leaf(1)).toHaveClass(/is-on/);
  await expect(fig.locator(".fsw-auth.is-on")).toHaveCount(1);
  await expect(fig.locator(".fsw-auth.is-on")).toBeVisible();
  await expect(fig.locator(".fsw-inner.is-on")).toHaveCount(1);
  await expect(fig.locator(".fsw-root")).not.toHaveClass(/is-on/);
  expect(await colour(fig.locator(".fsw-root"), "background-color")).toBe(plain);
  await expect(fig.locator(".fsw-bar").nth(1).locator(".fsw-bar-v")).toHaveClass(/is-on/);

  // 6: leaves 0 and 1 are siblings, with one inner node: three hashes, as the bar says.
  await goTo(fig, 6);
  await expect(leaf(2)).toHaveClass(/is-on/);
  await expect(fig.locator(".fsw-auth.is-on")).toHaveCount(2);
  await expect(fig.locator(".fsw-inner.is-on")).toHaveCount(1);
  await expect(fig.locator(".fsw-bar").nth(2)).toContainText("3 sibling hashes");

  // 7: the last two leaves; nothing waits, no sibling marks remain, both long bars are lit.
  await goTo(fig, 7);
  await expect(fig.locator(".is-wait")).toHaveCount(0);
  await expect(fig.locator(".fsw-auth.is-on, .fsw-inner.is-on")).toHaveCount(0);
  await expect(fig.locator(".fsw-brace")).toHaveClass(/is-on/);
  expect(await colour(fig.locator(".fsw-brace"), "border-bottom-color")).toBe(accent);
  await expect(fig.locator(".fsw-after")).toHaveClass(/is-on/);
  await expect(fig.locator("[data-steps-next]")).toHaveAttribute("aria-disabled", "true");
  // Nothing moved between the first step and the last.
  const place = () => fig.locator(".fsw-tree .fe-leaf, .fsw-bar-g, .fsw-tbl").evaluateAll((els) => els.map((e) => { const r = e.getBoundingClientRect(); return `${Math.round(r.left)},${Math.round(r.top + window.scrollY)},${Math.round(r.width)}`; }));
  const atEnd = await place();
  for (let i = 0; i < 6; i++) await fig.locator("[data-steps-prev]").click();
  await expect(fig).toHaveAttribute("data-step", "1");
  expect(await place()).toEqual(atEnd);
  await expect(page.locator("figure [style]")).toHaveCount(0);
  expect(problems).toEqual([]);
});

test("stepping the state flow: one card at a time, later cards wait", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  const problems = await withCsp(page);
  await openStill(page);
  const fig = page.locator(FLOW);
  await expect(fig).toHaveAttribute("data-steps-ready", "");
  const cards = fig.locator(".fsf-card");
  const accent = await fig.locator(".fig-sw--key").evaluate((e) => getComputedStyle(e).backgroundColor);
  for (let step = 1; step <= 8; step++) {
    await goTo(fig, step);
    const state = await cards.evaluateAll((els) => els.map((e) => {
      const inner = e.querySelector(".fsf-in")!;
      return { border: getComputedStyle(e).borderTopColor, cls: ["is-wait", "is-on", "is-past"].find((c) => inner.classList.contains(c)), opacity: getComputedStyle(inner).opacity, inert: inner.hasAttribute("inert") };
    }));
    for (let i = 0; i < 8; i++) {
      const s = state[i]!, where = `step ${step}, card ${i + 1}`;
      expect(s.border === accent, where).toBe(i + 1 === step);
      expect(s.cls, where).toBe(i + 1 > step ? "is-wait" : "is-on");
      expect(s.opacity, where).toBe(i + 1 > step ? "0.3" : "1");
      expect(s.inert, where).toBe(i + 1 > step);
    }
    await expect(fig.locator(".steps-list > li.is-current .steps-title")).toHaveText(FLOW_TITLES[step - 1]!);
  }
  await expect(fig.locator("[data-steps-live]")).toContainText("Step 8 of 8. At the last leaf");
  await expect(page.locator("figure [style]")).toHaveCount(0);
  expect(problems).toEqual([]);
});

test("both stepped figures play once at 3.2 seconds a step and stop on the last step", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.clock.install();
  await page.goto(ROUTE);
  const walk = page.locator(WALK), flow = page.locator(FLOW);
  await expect(walk).toHaveAttribute("data-playing", "true");
  await expect(flow).toHaveAttribute("data-playing", "false"); // below the fold: it waits
  await page.clock.runFor(3100);
  await expect(walk).toHaveAttribute("data-step", "1");
  await page.clock.runFor(200);
  await expect(walk).toHaveAttribute("data-step", "2");
  await page.clock.runFor(3200 * 5);
  await expect(walk).toHaveAttribute("data-step", "7");
  await expect(walk).toHaveAttribute("data-playing", "false");
  await page.clock.runFor(3200 * 3);
  await expect(walk).toHaveAttribute("data-step", "7"); // no loop
  await expect(flow).toHaveAttribute("data-step", "1");
  await flow.scrollIntoViewIfNeeded();
  await expect(flow).toHaveAttribute("data-playing", "true");
  await page.clock.runFor(3200 * 7);
  await expect(flow).toHaveAttribute("data-step", "8");
  await expect(flow).toHaveAttribute("data-playing", "false");
});

for (const width of [1920, 1440, 1100, 820, 390, 360, 320]) {
  test(`at ${width}px: nothing scrolls sideways or sticks out${width >= 360 ? ", text is at least 13px" : ""}`, async ({ page }) => {
    await page.emulateMedia({ reducedMotion: "reduce" });
    await page.setViewportSize({ width, height: 900 });
    await page.goto(ROUTE);
    expect(await page.evaluate(() => document.documentElement.scrollWidth - window.innerWidth)).toBeLessThanOrEqual(0);
    for (const id of ALL) {
      const fig = page.locator(id);
      if (id === GROWTH || id === "#fig-growth-pair") await fig.locator("details.fgr-data").evaluate((d) => d.setAttribute("open", ""));
      const outside = await fig.evaluate((el) => {
        const frame = el.getBoundingClientRect();
        return [...el.querySelectorAll("*")].filter((c) => {
          const r = c.getBoundingClientRect();
          const cs = getComputedStyle(c);
          if (r.width === 0 || cs.display === "none" || cs.visibility === "hidden" && !c.classList.contains("fsw-auth") || r.width <= 1 && r.height <= 1) return false;
          return r.right > frame.right + 0.5 || r.left < frame.left - 0.5 || c.scrollWidth > c.clientWidth + 1 && cs.overflowX !== "visible" && !(c instanceof SVGElement);
        }).map((c) => `${c.tagName.toLowerCase()}.${c.getAttribute("class") ?? ""}`).slice(0, 5);
      });
      expect(outside, `${id} at ${width}px`).toEqual([]);
      if (width >= 360) expect((await textSizes(fig)).filter((t) => t.px < 13), `${id} at ${width}px`).toEqual([]);
    }
  });
}

test("on a phone: the controls and the table's summary are at least 44px tall", async ({ page, javaScriptEnabled }) => {
  await page.emulateMedia({ reducedMotion: "reduce" });
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto(ROUTE);
  expect((await page.locator(`${GROWTH} details.fgr-data > summary`).boundingBox())!.height).toBeGreaterThanOrEqual(44);
  if (!javaScriptEnabled) return;
  for (const id of [WALK, FLOW]) {
    // Motion is reduced here, so the kit shows Back and Next only.
    const buttons = page.locator(`${id} [data-steps-controls] button:visible`);
    expect(await buttons.count()).toBeGreaterThanOrEqual(2);
    for (const b of await buttons.all()) {
      const box = (await b.boundingBox())!;
      expect(box.height, `${id} ${await b.innerText()}`).toBeGreaterThanOrEqual(44);
      expect(box.width, `${id} ${await b.innerText()}`).toBeGreaterThanOrEqual(44);
    }
  }
});

for (const scheme of ["dark", "light"] as const) {
  test(`a11y (axe), ${scheme}: first step, a middle step and the last, desktop and phone`, async ({ page, javaScriptEnabled }) => {
    test.skip(!javaScriptEnabled, "axe needs page scripts");
    test.setTimeout(90000);
    await page.emulateMedia({ colorScheme: scheme, reducedMotion: "reduce" });
    await page.addInitScript((t) => { try { window.localStorage.setItem("shrincs-theme", t); } catch { /* storage unavailable */ } }, scheme);
    for (const width of [1440, 390]) {
      await page.setViewportSize({ width, height: 900 });
      await page.goto(ROUTE);
      await page.locator(`${GROWTH} details.fgr-data`).evaluate((d) => d.setAttribute("open", ""));
      const scan = async (what: string) => {
        const results = await new AxeBuilder({ page }).include("main").analyze();
        expect(results.violations.map((v) => `${what}: ${v.id}: ${v.nodes.map((n) => n.target.join(" ")).slice(0, 3).join(" | ")}`)).toEqual([]);
      };
      await scan(`${width} first step`);
      await goTo(page.locator(WALK), 5);
      await goTo(page.locator(FLOW), 6);
      await scan(`${width} middle`);
      await goTo(page.locator(WALK), 7);
      await goTo(page.locator(FLOW), 8);
      await scan(`${width} last step`);
    }
  });
}
