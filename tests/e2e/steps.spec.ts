import { expect, test, type Locator, type Page } from "@playwright/test";

// The step kit (site/src/components/shrincs/Stepper.astro, site/src/styles/steps.css, site/public/js/shrincs-steps.js)
// as it runs on the primer: where a figure rests, playback at each step's own reading time, the controls, the
// keyboard, the pinned step strip, reduced motion, and the site's content security policy. Checked on the Merkle
// figure (six steps, fits a 1440x900 window), with the chain figure as the one that must not move and the transaction
// figure as the one that is taller than the window. That every stepped figure of the page steps with its buttons, and
// what the page shows without JavaScript, is in shrincs.spec.ts.
const ROUTE = "/shrincs/";
const FIRST = "#fig-merkle-steps";
const OTHER = "#fig-chain-steps";
const TALL = "#fig-sign-tx-steps";
const COUNT = 6;
const STEPPED = 10;
// The policy the site is served with: infra/modules/web-host/main.tf, `site_csp`.
const CSP = "default-src 'none'; script-src 'self'; style-src 'self'; img-src 'self' data:; font-src 'self'; connect-src 'self'; frame-ancestors 'none'; base-uri 'self'; form-action 'self'";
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
/** How long each step of a figure is shown during playback, in milliseconds, step 1 first. */
const paceOf = (fig: Locator) => fig.locator("[data-steps-text]").evaluateAll((els) => els.map((el) => Number(el.getAttribute("data-steps-ms"))));
const sum = (ns: number[]) => ns.reduce((a, b) => a + b, 0);

test("First step, Next, Back, Last step and the arrow keys move the step, the counter, the text and the parts; another figure does not move", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  const problems = await withCsp(page);
  await page.emulateMedia({ reducedMotion: "reduce" }); // no playback: the controls alone move the step
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto(ROUTE);
  const fig = page.locator(FIRST), other = page.locator(OTHER);
  await fig.scrollIntoViewIfNeeded();
  const first = fig.locator("[data-steps-restart]"), prev = fig.locator("[data-steps-prev]"), next = fig.locator("[data-steps-next]"), last = fig.locator("[data-steps-last]");
  const counter = fig.locator("[data-steps-counter]"), live = fig.locator("[data-steps-live]");
  await expect(first).toHaveText(/^First/);
  await expect(last).toHaveText(/^Last/);
  await first.click();
  await expect(fig).toHaveAttribute("data-step", "1");
  await expect(counter).toHaveText(`1 / ${COUNT}`);
  await expect(prev).toHaveAttribute("aria-disabled", "true");
  await expect(first).toHaveAttribute("aria-disabled", "true");
  await expect(fig.locator(".steps-list > li.is-current .steps-title")).toHaveText(TITLES[0]!);
  // Before its step a part waits; nothing is on or past that belongs to a later step.
  expect(await fig.locator("[data-on].is-wait").count()).toBeGreaterThan(0);

  await next.click();
  await expect(fig).toHaveAttribute("data-step", "2");
  await expect(counter).toHaveText(`2 / ${COUNT}`);
  await expect(prev).not.toHaveAttribute("aria-disabled", "true");
  await expect(fig.locator(".steps-list > li.is-current .steps-title")).toHaveText(TITLES[1]!);
  await expect(live).toContainText(TITLES[1]!); // a manual step is announced
  // Every part has exactly one of the three state classes.
  const states = await fig.locator("[data-on]").evaluateAll((els) => els.map((el) => ["is-wait", "is-on", "is-past"].filter((c) => el.classList.contains(c)).length));
  expect(states.every((n) => n === 1)).toBe(true);
  // All step texts but the current one are hidden from assistive technology.
  expect(await fig.locator(".steps-list > li:not([aria-hidden='true'])").count()).toBe(1);

  // Arrow keys step while focus is inside the figure.
  await next.focus();
  await page.keyboard.press("ArrowRight");
  await expect(fig).toHaveAttribute("data-step", "3");
  await page.keyboard.press("ArrowLeft");
  await expect(fig).toHaveAttribute("data-step", "2");
  // One control jumps to the complete picture.
  await last.click();
  await expect(fig).toHaveAttribute("data-step", String(COUNT));
  await expect(next).toHaveAttribute("aria-disabled", "true");
  await expect(last).toHaveAttribute("aria-disabled", "true");
  await expect(fig.locator("[data-on].is-wait")).toHaveCount(0);
  await next.click({ force: true }); // nothing past the last step (the button reports itself as disabled)
  await expect(fig).toHaveAttribute("data-step", String(COUNT));
  await prev.click();
  await expect(fig).toHaveAttribute("data-step", String(COUNT - 1));
  // The other figure stayed where it rests under reduced motion: on its last step.
  await expect(other).toHaveAttribute("data-step", await other.getAttribute("data-steps-count") ?? "");
  expect(problems).toEqual([]);
});

test("every step has its own reading time: longer sentences stay longer, between 5 and 12 seconds", async ({ page }) => {
  await page.goto(ROUTE);
  const figs = page.locator("figure[data-steps]");
  await expect(figs).toHaveCount(STEPPED);
  for (let i = 0; i < STEPPED; i++) {
    const fig = figs.nth(i);
    const id = await fig.getAttribute("id");
    const rows = await fig.locator("[data-steps-text]").evaluateAll((els) => els.map((el) => ({
      ms: Number(el.getAttribute("data-steps-ms")), words: (el.textContent ?? "").trim().split(/\s+/).length, sentence: (el.querySelector(".steps-text")?.textContent ?? "").trim().split(/\s+/).length })));
    expect(rows.length, id!).toBe(Number(await fig.getAttribute("data-steps-count")));
    for (const r of rows) {
      expect(r.ms, id!).toBeGreaterThanOrEqual(5000);
      expect(r.ms, id!).toBeLessThanOrEqual(12000);
      expect(r.sentence, `${id}: a step sentence is at most 24 words`).toBeLessThanOrEqual(24);
    }
    // Reading time never falls as the text grows.
    const byWords = [...rows].sort((a, b) => a.words - b.words);
    for (let k = 1; k < byWords.length; k++) expect(byWords[k]!.ms, id!).toBeGreaterThanOrEqual(byWords[k - 1]!.ms);
    // The old single pace is gone.
    await expect(fig).not.toHaveAttribute("data-steps-interval", /.*/);
  }
});

test("a figure that fits the window plays once when it is in full view, at each step's reading time, stops on the last step, and offers Pause and Replay", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  const problems = await withCsp(page);
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.clock.install();
  await page.goto(ROUTE);
  const fig = page.locator(FIRST);
  const play = fig.locator("[data-steps-play]");
  const ms = await paceOf(fig);
  expect(ms).toHaveLength(COUNT);
  // Below the fold it waits at the first step.
  await expect(fig).toHaveAttribute("data-steps-ready", "");
  await expect(fig).toHaveAttribute("data-step", "1");
  await expect(fig).toHaveAttribute("data-playing", "false");
  await expect(play).toHaveText("Play");
  // Half in view is not enough: nothing may light up where the reader cannot see it.
  await fig.evaluate((el) => window.scrollTo(0, el.getBoundingClientRect().top + window.scrollY - window.innerHeight + el.getBoundingClientRect().height * 0.6));
  await page.clock.runFor(500);
  await expect(fig).toHaveAttribute("data-playing", "false");
  await fig.evaluate((el) => el.scrollIntoView({ block: "center" }));
  await expect(fig).toHaveAttribute("data-playing", "true");
  // When playback starts, the whole figure is on screen: its controls and the part that is lit at step 1.
  await expect(fig.locator("[data-steps-next]")).toBeInViewport({ ratio: 1 });
  await expect(fig.locator("[data-on].is-on").first()).toBeInViewport({ ratio: 1 });
  await expect(play).toHaveText("Pause");
  await expect(play).toHaveAttribute("aria-label", "Pause the steps");
  await page.clock.runFor(ms[0]! - 200);
  await expect(fig).toHaveAttribute("data-step", "1"); // step 1 is held for its own time
  await page.clock.runFor(200);
  await expect(fig).toHaveAttribute("data-step", "2");
  await page.clock.runFor(sum(ms.slice(1, COUNT - 1)));
  await expect(fig).toHaveAttribute("data-step", String(COUNT));
  await expect(fig).toHaveAttribute("data-playing", "false");
  await expect(play).toHaveText("Replay");
  await page.clock.runFor(40_000); // it stops at the end: no loop
  await expect(fig).toHaveAttribute("data-step", String(COUNT));

  await play.click(); // Replay: back to the first step and on
  await expect(fig).toHaveAttribute("data-step", "1");
  await expect(fig).toHaveAttribute("data-playing", "true");
  await page.clock.runFor(ms[0]! + ms[1]!);
  await expect(fig).toHaveAttribute("data-step", "3");
  await play.click(); // Pause
  await expect(fig).toHaveAttribute("data-playing", "false");
  await expect(play).toHaveText("Play");
  await page.clock.runFor(40_000);
  await expect(fig).toHaveAttribute("data-step", "3");

  // Playing again, then scrolled away: it pauses, and goes on when it is back.
  await play.click();
  await expect(fig).toHaveAttribute("data-playing", "true");
  await page.evaluate(() => window.scrollTo(0, 0));
  await expect(fig).toHaveAttribute("data-playing", "false");
  await page.clock.runFor(40_000);
  await expect(fig).toHaveAttribute("data-step", "3");
  await fig.evaluate((el) => el.scrollIntoView({ block: "center" }));
  await expect(fig).toHaveAttribute("data-playing", "true");
  await page.clock.runFor(sum(ms.slice(2)));
  await expect(fig).toHaveAttribute("data-step", String(COUNT));
  expect(problems).toEqual([]);
});

test("a figure taller than the window rests on the complete picture and waits for Play; the strip with the controls stays pinned", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.clock.install();
  await page.goto(ROUTE);
  const fig = page.locator(TALL);
  const n = Number(await fig.getAttribute("data-steps-count"));
  expect((await fig.boundingBox())!.height).toBeGreaterThan(900);
  await expect(fig).toHaveAttribute("data-step", String(n));
  await expect(fig.locator("[data-on].is-wait")).toHaveCount(0);
  await fig.evaluate((el) => el.scrollIntoView({ block: "start" }));
  await page.clock.runFor(30_000);
  await expect(fig).toHaveAttribute("data-playing", "false");
  await expect(fig).toHaveAttribute("data-step", String(n));
  const play = fig.locator("[data-steps-play]");
  await expect(play).toBeVisible();
  await expect(play).toHaveText("Play");
  // Scrolled to the bottom of the figure, the strip is still on screen, under the site header.
  await fig.evaluate((el) => window.scrollTo(0, el.getBoundingClientRect().bottom + window.scrollY - window.innerHeight + 40));
  const strip = fig.locator(".fig-readout");
  await expect(strip).toBeInViewport({ ratio: 1 });
  await expect(fig.locator("[data-steps-next]")).toBeInViewport({ ratio: 1 });
  expect(await strip.evaluate((el) => getComputedStyle(el).position)).toBe("sticky");
  const header = (await page.locator(".site-header").boundingBox())!;
  expect((await strip.boundingBox())!.y).toBeGreaterThanOrEqual(header.y + header.height - 1);
  // Play, pressed by the reader, starts from the first step.
  await play.click();
  await expect(fig).toHaveAttribute("data-step", "1");
  await expect(fig).toHaveAttribute("data-playing", "true");
});

test("reduced motion: every figure starts on its last step, with no Play button, First step available, manual stepping and no transitions", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  await page.emulateMedia({ reducedMotion: "reduce" });
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.clock.install();
  await page.goto(ROUTE);
  const figs = page.locator("figure[data-steps]");
  await expect(figs).toHaveCount(STEPPED);
  for (let i = 0; i < STEPPED; i++) {
    const f = figs.nth(i);
    await expect(f).toHaveAttribute("data-steps-ready", "");
    // The complete picture, the same one a reader without JavaScript gets: nothing dimmed, nothing inert.
    await expect(f).toHaveAttribute("data-step", await f.getAttribute("data-steps-count") ?? "");
    await expect(f.locator("[data-on].is-wait, [inert]")).toHaveCount(0);
  }
  const fig = page.locator(FIRST);
  await fig.evaluate((el) => el.scrollIntoView({ block: "center" }));
  await page.clock.runFor(30_000);
  await expect(fig).toHaveAttribute("data-step", String(COUNT));
  await expect(fig).toHaveAttribute("data-playing", "false");
  await expect(fig.locator("[data-steps-play]")).toBeHidden();
  await expect(fig.locator("[data-steps-restart]")).toBeVisible();
  await expect(fig.locator("[data-steps-restart]")).toHaveAttribute("aria-disabled", "false");
  await fig.locator("[data-steps-restart]").click();
  await expect(fig).toHaveAttribute("data-step", "1");
  await fig.locator("[data-steps-next]").click();
  await expect(fig).toHaveAttribute("data-step", "2");
  const durations = await fig.locator("[data-on]").evaluateAll((els) => els.map((el) => getComputedStyle(el).transitionDuration));
  expect(durations.every((d) => d.split(",").every((x) => parseFloat(x) === 0))).toBe(true);
});

test("with motion allowed, parts change over a quarter of a second", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await page.goto(ROUTE);
  const fig = page.locator(FIRST);
  await expect(fig).toHaveAttribute("data-steps-anim", "");
  const d = await fig.locator("[data-on]").first().evaluate((el) => getComputedStyle(el).transitionDuration);
  expect(d.split(",").map((x) => parseFloat(x))).toContain(0.25);
});

test("a waiting part is dimmed, not erased: 0.45 opacity", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  await page.emulateMedia({ reducedMotion: "reduce" });
  await page.goto(ROUTE);
  const fig = page.locator(FIRST);
  await fig.locator("[data-steps-restart]").click();
  const opacities = await fig.locator("[data-on].is-wait:not([data-on-hide]):not([data-on-keep])").evaluateAll((els) => els.map((el) => getComputedStyle(el).opacity));
  expect(opacities.length).toBeGreaterThan(0);
  for (const o of opacities) expect(Number(o)).toBeCloseTo(0.45, 2);
});

test("phone, 390x844: five 44px controls in a strip that stays on screen; after every Next the part that lights up and the Next button are both in view", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  test.setTimeout(120_000);
  await page.emulateMedia({ reducedMotion: "reduce" }); // scrolling is instant, so each check reads a settled page
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto(ROUTE);
  const figs = page.locator("figure[data-steps]");
  const n = await figs.count();
  expect(n).toBe(STEPPED);
  for (let i = 0; i < n; i++) {
    const fig = figs.nth(i);
    const id = await fig.getAttribute("id");
    const count = Number(await fig.getAttribute("data-steps-count"));
    // A phone never shows a whole figure, so it rests on the complete picture.
    await expect(fig, id!).toHaveAttribute("data-step", String(count));
    await fig.evaluate((el) => el.scrollIntoView({ block: "start" }));
    const box = (await fig.boundingBox())!;
    const ctl = (await fig.locator("[data-steps-controls]").boundingBox())!;
    expect(ctl.x, id!).toBeGreaterThanOrEqual(box.x);
    expect(ctl.x + ctl.width, id!).toBeLessThanOrEqual(box.x + box.width + 0.5);
    for (const sel of ["[data-steps-restart]", "[data-steps-prev]", "[data-steps-next]", "[data-steps-last]"]) {
      const b = (await fig.locator(sel).boundingBox())!;
      expect(b.height, `${id} ${sel}`).toBeGreaterThanOrEqual(44);
      expect(b.width, `${id} ${sel}`).toBeGreaterThanOrEqual(44);
    }
    await fig.locator("[data-steps-restart]").click();
    await expect(fig, id!).toHaveAttribute("data-step", "1");
    // The step strip does not change height from one step to the next, so the drawing does not jump.
    const strip = fig.locator(".fig-readout");
    const height = (await strip.boundingBox())!.height;
    for (let k = 2; k <= count; k++) {
      await fig.locator("[data-steps-next]").click();
      await expect(fig, `${id} step ${k}`).toHaveAttribute("data-step", String(k));
      expect((await strip.boundingBox())!.height, `${id} step ${k}: strip height`).toBe(height);
      const seen = await fig.evaluate((el, step) => {
        const strip = el.querySelector(".fig-readout")!.getBoundingClientRect();
        const next = el.querySelector("[data-steps-next]")!.getBoundingClientRect();
        const parse = (window as unknown as { ShrincsSteps: { parse: (s: string | null) => number[][] } }).ShrincsSteps.parse;
        const part = [...el.querySelectorAll<HTMLElement>("[data-on]")].find((p) => parse(p.getAttribute("data-on")).some((r) => r[0] === step) && p.getBoundingClientRect().height > 0);
        const r = part?.getBoundingClientRect();
        return {
          next: next.top >= 0 && next.bottom <= window.innerHeight,
          // Some of the part shows between the bottom of the strip and the bottom of the window.
          part: r ? Math.min(r.bottom, window.innerHeight) - Math.max(r.top, strip.bottom) : -1,
        };
      }, k);
      expect(seen.next, `${id} step ${k}: Next on screen`).toBe(true);
      expect(seen.part, `${id} step ${k}: the lit part on screen`).toBeGreaterThan(8);
    }
  }
});
