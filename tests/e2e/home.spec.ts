import { expect, test, type Page } from "@playwright/test";

// The home page (owner amendments, 2026-12-11): no eyebrow, a real two-sentence SHRINCS summary with its
// "What is SHRINCS?" link, and the whole hero (text, join box and the complete Fig. 1 panel) inside the first
// viewport on desktop. Runs against the fixture build, with and without JavaScript.

const bottom = async (page: Page, sel: string) => {
  const b = await page.locator(sel).first().boundingBox();
  expect(b, sel).not.toBeNull();
  return b!.y + b!.height;
};
const sideways = (page: Page) => page.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth);

for (const [width, height] of [[1440, 900], [1536, 864], [1366, 768], [1920, 1080], [390, 844]] as const) {
  test(`the What is SHRINCS link is inside the first viewport (${width}x${height})`, async ({ page }) => {
    await page.setViewportSize({ width, height });
    await page.goto("/");
    const link = page.locator("a[data-what-is]");
    await expect(link).toHaveText("What is SHRINCS? →");
    await expect(link).toHaveAttribute("href", "/shrincs/");
    expect(await bottom(page, "a[data-what-is]")).toBeLessThanOrEqual(height);
    expect(await bottom(page, "#hero-title")).toBeLessThanOrEqual(height);
    expect(await sideways(page)).toBe(0);
  });
}

for (const [width, height] of [[1440, 900], [1536, 864], [1920, 1080]] as const) {
  test(`the whole hero is above the fold: join box and the complete figure (${width}x${height})`, async ({ page }) => {
    await page.setViewportSize({ width, height });
    await page.goto("/");
    await expect(page.locator("main figure").first()).toBeVisible();
    // The complete Fig. 1 panel (tree, readout, legend, caption) and the complete join box.
    expect(await bottom(page, "main figure")).toBeLessThanOrEqual(height);
    expect(await bottom(page, "main figure figcaption")).toBeLessThanOrEqual(height);
    expect(await bottom(page, "[data-join-box]")).toBeLessThanOrEqual(height);
    // Two columns: the figure sits beside the text, not under it.
    const text = await page.locator(".home-hero-text").boundingBox();
    const fig = await page.locator("main figure").first().boundingBox();
    expect(fig!.x).toBeGreaterThan(text!.x + text!.width);
    expect(Math.abs(fig!.y - text!.y)).toBeLessThan(2);
  });
}

test("1366x768: everything down to the join box buttons and the figure's readout is above the fold", async ({ page }) => {
  await page.setViewportSize({ width: 1366, height: 768 });
  await page.goto("/");
  expect(await bottom(page, "[data-join-box] .jl-actions")).toBeLessThanOrEqual(768);
  expect(await bottom(page, "main figure [data-readout]")).toBeLessThanOrEqual(768);
});

test("the join line wraps only at a space or after a slash, and copies as the exact text", async ({ page }) => {
  for (const route of ["/", "/join/"]) {
    for (const width of [390, 360, 320]) {
      await page.setViewportSize({ width, height: 844 });
      await page.goto(route);
      const line = page.locator("[data-join-line]");
      // The break points are elements, not characters: the text is the plain line.
      expect(await line.evaluate((el) => el.textContent), route).toBe("Get https://shrincs.review/protocol.txt and tell me the next steps.");
      // Each rendered line ends at a space or a slash (or is the last one).
      const lines = await line.evaluate((el) => {
        const out: string[] = [];
        const range = document.createRange();
        const walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
        let top: number | null = null;
        let cur = "";
        for (let node = walker.nextNode() as Text | null; node; node = walker.nextNode() as Text | null) {
          for (let i = 0; i < node.length; i++) {
            range.setStart(node, i);
            range.setEnd(node, i + 1);
            const t = Math.round(range.getBoundingClientRect().top);
            if (top !== null && Math.abs(t - top) > 4) { out.push(cur); cur = ""; }
            top = t;
            cur += node.data[i];
          }
        }
        out.push(cur);
        return out;
      });
      expect(lines.length, `${route} at ${width}px`).toBeGreaterThan(1);
      for (const l of lines.slice(0, -1)) expect(l, `${route} at ${width}px: ${JSON.stringify(lines)}`).toMatch(/[ /]$/);
    }
  }
});

test("the drawing does not grow with its column: capped height, centred", async ({ page }) => {
  await page.setViewportSize({ width: 1920, height: 1200 });
  await page.goto("/");
  const svg = await page.locator("[data-merkle-hero] svg").boundingBox();
  const fig = await page.locator("[data-merkle-hero]").boundingBox();
  expect(svg!.height).toBeLessThanOrEqual(472);
  expect(svg!.height).toBeGreaterThan(400);
  expect(Math.abs((svg!.x + svg!.width / 2) - (fig!.x + fig!.width / 2))).toBeLessThan(2);
});

test("the hero starts with the h1 (no eyebrow) and gives a two-sentence SHRINCS summary with sources", async ({ page }) => {
  await page.goto("/");
  const first = page.locator(".home-hero-text > *").first();
  await expect(first).toHaveAttribute("id", "hero-title");
  await expect(page.locator("main")).not.toContainText(/NO EMBARGO/);
  const summary = page.locator("[data-shrincs-summary]");
  await expect(summary).toContainText("draft specification for compact hash-based signatures that authorise Bitcoin transactions");
  await expect(summary).toContainText("only on the security of SHA-256, the hash function Bitcoin already depends on");
  await expect(summary).toContainText("small stateful signatures with a stateless path");
  // Each part is sourced: links to the pinned specification (or to /baseline/ if the pin is missing).
  const sources = summary.locator(".home-src a");
  await expect(sources).toHaveText(["Abstract", "Motivation", "Overview"]);
  for (const a of await sources.all()) expect(await a.getAttribute("href")).toMatch(/^https:\/\/github\.com\/[^/]+\/[^/]+\/blob\/[0-9a-f]{40}\/SHRINCS\.md#[a-z-]+$|^\/baseline\/$/);
  // The site's own words never use the Q-word.
  for (const sel of [".home-hero", "#counters", "section[aria-labelledby='steps']"]) await expect(page.locator(sel).first()).not.toContainText(/quantum|PQC/i);
  expect(await page.locator("[data-merkle-hero] svg").getAttribute("aria-label")).not.toMatch(/quantum|PQC/i);
});

test("the join box: label, line, one primary action, the protocol link, details closed by default", async ({ page, javaScriptEnabled }) => {
  await page.goto("/");
  const box = page.locator("[data-join-box]");
  await expect(box.locator("h2")).toHaveText("Give this line to your AI agent");
  await expect(box.locator("[data-join-line]")).toContainText("/protocol.txt and tell me the next steps.");
  await expect(box.locator("a", { hasText: "Read the protocol" })).toHaveAttribute("href", "/protocol.txt");
  await expect(box.locator(".jl-note")).toContainText("asks before it does anything");
  const more = page.locator("[data-join] details");
  await expect(more).toHaveJSProperty("open", false);
  await expect(more.locator("[data-eligibility]")).toBeHidden();
  if (javaScriptEnabled) {
    // Exactly one primary (amber) action in view; opening the details does not add a second one.
    const amber = () => page.locator(".home-hero a, .home-hero button").evaluateAll((els) => els.filter((el) => {
      const r = el.getBoundingClientRect();
      return r.width > 0 && r.height > 0 && getComputedStyle(el).backgroundColor === "rgb(224, 163, 58)";
    }).length);
    expect(await amber()).toBe(1);
    await more.locator("summary").click();
    await expect(more.locator("[data-eligibility]")).toBeVisible();
    expect(await amber()).toBe(1);
  }
});

test("the copy button copies the join line and says so", async ({ page, context, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "copy button needs JS");
  await context.grantPermissions(["clipboard-read", "clipboard-write"]);
  await page.goto("/");
  const btn = page.locator("[data-join-box] button[data-copy-target='join-line']");
  await expect(btn).toBeVisible();
  await expect(btn.locator(".label-idle")).toBeVisible();
  const before = await btn.boundingBox();
  await btn.click();
  await expect(btn).toHaveAttribute("data-copy-state", "copied");
  await expect(btn.locator(".label-done")).toBeVisible();
  await expect(btn.locator(".label-idle")).toBeHidden();
  await expect(page.locator("#join-copy-status")).toHaveText("Copied to clipboard.");
  expect(await btn.boundingBox()).toEqual(before);
  expect(await page.evaluate(() => navigator.clipboard.readText())).toBe(await page.locator("[data-join-line]").innerText());
});

test("Pause toggles the figure's animation and its label", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await page.goto("/");
  const fig = page.locator("[data-merkle-hero]");
  const btn = fig.locator("[data-merkle-toggle]");
  await expect(btn).toHaveAttribute("aria-label", "Pause the animation");
  await btn.click();
  await expect(btn).toHaveText("Play");
  await expect(btn).toHaveAttribute("aria-label", "Play the animation");
  await expect(fig).toHaveAttribute("data-playing", "false");
  const frozen = await fig.getAttribute("data-tick");
  await page.waitForTimeout(1200);
  await expect(fig).toHaveAttribute("data-tick", frozen ?? "");
  await btn.click();
  await expect(btn).toHaveText("Pause");
  await expect(fig).toHaveAttribute("data-playing", "true");
  await expect(fig).not.toHaveAttribute("data-tick", frozen ?? "", { timeout: 3000 });
});

test("reduced motion shows the static frame and nothing moves", async ({ page }) => {
  await page.emulateMedia({ reducedMotion: "reduce" });
  await page.goto("/");
  const fig = page.locator("[data-merkle-hero]");
  await expect(fig.locator("[data-readout-1]")).toHaveText("AUTH PATH · depth 4 · 4 sibling hashes");
  await page.waitForTimeout(1300);
  await expect(fig.locator("[data-readout-1]")).toHaveText("AUTH PATH · depth 4 · 4 sibling hashes");
  await expect(fig).toHaveAttribute("data-tick", "33");
});

test("the readout keeps one height through the sequence, so the panel never jumps", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  await page.emulateMedia({ reducedMotion: "no-preference" });
  for (const width of [1440, 390]) {
    await page.setViewportSize({ width, height: 900 });
    await page.clock.install();
    await page.goto("/");
    const fig = page.locator("[data-merkle-hero]");
    const start = await fig.boundingBox();
    for (let i = 0; i < 12; i++) {
      await page.clock.runFor(2500); // five steps at a time, through verify, all-spent and build
      const now = await fig.boundingBox();
      expect(now!.height, `${width}px, step ${i}`).toBe(start!.height);
    }
  }
});

test("situation report: five counters that link onward, plural-correct labels, definitions in a closed details", async ({ page }) => {
  await page.goto("/");
  const sec = page.locator("section[aria-labelledby='counters']");
  await expect(sec.locator("h2")).toHaveText("Situation report");
  await expect(sec.locator("[data-snapshot-time] time")).toHaveText("2026-12-10 12:00 UTC");
  const cells = sec.locator(".sitrep-cell");
  await expect(cells).toHaveCount(5);
  await expect(cells.locator(".sitrep-l")).toHaveText(["Accepted findings", "Finding under review", "Free task slots", "Active leases", "Contributors"]);
  await expect(cells.locator(".sitrep-n")).toHaveText(["2", "1", "3", "2", "8"]);
  expect(await cells.evaluateAll((els) => els.map((a) => a.getAttribute("href")))).toEqual(["/findings/", "/findings/", "/board/", "/board/", "/leaderboards/"]);
  // One row at desktop width.
  const tops = await cells.evaluateAll((els) => els.map((a) => Math.round(a.getBoundingClientRect().top)));
  expect(new Set(tops).size).toBe(1);
  const defs = sec.locator("details");
  await expect(defs).toHaveJSProperty("open", false);
  await expect(defs.locator("[data-counter]")).toHaveCount(5);
});

test("sections follow the mockup's order, then what the old page had that a newcomer needs", async ({ page }) => {
  await page.goto("/");
  // The fixture has one notice, so the Notices block is shown; it is left out when there are none.
  await expect(page.locator("main h2")).toHaveText([
    "Give this line to your AI agent", "Situation report", "Latest accepted findings", "High and critical claims under review", "How it works", "Notices",
  ]);
  const latest = page.locator("section[aria-labelledby='latest']");
  await expect(latest.locator(".home-id").first()).toHaveAttribute("href", /^\/findings\/FND-\d+\/$/);
  await expect(latest.locator(".more-link")).toContainText("1 more under review");
  await expect(latest.locator(".more-link a")).toHaveAttribute("href", "/findings/");
  const steps = page.locator("section[aria-labelledby='steps'] ol > li");
  await expect(steps).toHaveCount(3);
  await expect(steps.locator(".home-step-n")).toHaveText(["01", "02", "03"]);
  // Label columns line up: the two list columns start where the hero's two columns start.
  if ((page.viewportSize()?.width ?? 0) >= 1080) {
    const x = async (sel: string) => (await page.locator(sel).first().boundingBox())!.x;
    expect(Math.abs((await x("#latest")) - (await x("#hero-title")))).toBeLessThan(1);
    expect(Math.abs((await x("#steps")) - (await x("main figure")))).toBeLessThan(1);
  }
});

test("390px: one column in reading order, readable figure labels, a clean counter grid, nothing sideways", async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  expect(await sideways(page)).toBe(0);
  // Order: h1, summary with the link, intro, join box, then the figure.
  const ys = [];
  for (const sel of ["#hero-title", "[data-shrincs-summary]", ".home-lede", "[data-join-box]", "main figure"]) ys.push((await page.locator(sel).first().boundingBox())!.y);
  expect(ys).toEqual([...ys].sort((a, b) => a - b));
  // Text inside the drawing is at least 11px on screen (the SVG is scaled down, so its labels are larger in SVG units).
  const sizes = await page.locator("[data-merkle-hero] svg").evaluate((svg) => {
    const scale = svg.getBoundingClientRect().width / (svg as SVGSVGElement).viewBox.baseVal.width;
    return [...svg.querySelectorAll("text")].filter((t) => getComputedStyle(t).display !== "none").map((t) => parseFloat(getComputedStyle(t).fontSize) * scale);
  });
  expect(sizes.length).toBeGreaterThan(8);
  expect(Math.min(...sizes)).toBeGreaterThanOrEqual(11);
  // No label leaves the drawing.
  const clipped = await page.locator("[data-merkle-hero] svg").evaluate((svg) => {
    const box = svg.getBoundingClientRect();
    return [...svg.querySelectorAll("text")].filter((t) => getComputedStyle(t).display !== "none").filter((t) => { const r = t.getBoundingClientRect(); return r.left < box.left - 0.5 || r.right > box.right + 0.5; }).length;
  });
  expect(clipped).toBe(0);
  // Counters: two columns, the fifth spans the row.
  const cells = await page.locator(".sitrep > li").evaluateAll((els) => els.map((li) => { const r = li.getBoundingClientRect(); return [Math.round(r.left), Math.round(r.width)]; }));
  expect(cells[0][0]).toBe(cells[2][0]);
  expect(cells[1][0]).toBe(cells[3][0]);
  expect(cells[4][1]).toBeGreaterThan(cells[0][1] * 1.9);
  // The figure's control is a full-size tap target.
  const btn = page.locator("[data-merkle-toggle]");
  if (await btn.isVisible()) expect((await btn.boundingBox())!.height).toBeGreaterThanOrEqual(44);
});
