import { expect, test, type Page } from "@playwright/test";

// The step kit (site/src/components/shrincs/Stepper.astro, site/src/styles/steps.css, site/public/js/shrincs-steps.js)
// as it runs on the primer: playback, the controls, the keyboard, reduced motion, and the page's content security
// policy. Checked on Fig. 5 (six steps) with Fig. 3 as the figure that must not move. That every stepped figure of the
// page steps with its buttons, and what the page shows without JavaScript, is in shrincs.spec.ts.
const ROUTE = "/shrincs/";
const FIRST = "#fig-merkle-steps";
const OTHER = "#fig-chain-steps";
const COUNT = 6;
const STEP_MS = 3200;
const CSP = "default-src 'self'; script-src 'self'; style-src 'self'; img-src 'self' data:; font-src 'self'";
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

test("Next, Back and the arrow keys move the step, the counter, the text and the parts; another figure does not move", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  const problems = await withCsp(page);
  await page.emulateMedia({ reducedMotion: "reduce" });
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto(ROUTE);
  const fig = page.locator(FIRST), other = page.locator(OTHER);
  await fig.scrollIntoViewIfNeeded();
  const prev = fig.locator("[data-steps-prev]"), next = fig.locator("[data-steps-next]");
  const counter = fig.locator("[data-steps-counter]"), live = fig.locator("[data-steps-live]");
  await expect(fig).toHaveAttribute("data-step", "1");
  await expect(counter).toHaveText(`1 / ${COUNT}`);
  await expect(prev).toHaveAttribute("aria-disabled", "true");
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
  for (let k = 3; k <= COUNT; k++) await next.click();
  await expect(fig).toHaveAttribute("data-step", String(COUNT));
  await expect(next).toHaveAttribute("aria-disabled", "true");
  await expect(fig.locator("[data-on].is-wait")).toHaveCount(0);
  await next.click({ force: true }); // nothing past the last step (the button reports itself as disabled)
  await expect(fig).toHaveAttribute("data-step", String(COUNT));
  await prev.click();
  await expect(fig).toHaveAttribute("data-step", String(COUNT - 1));
  await expect(other).toHaveAttribute("data-step", "1");
  expect(problems).toEqual([]);
});

test("a figure plays once when it comes into view, stops on the last step, and offers Pause and Replay", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  const problems = await withCsp(page);
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.clock.install();
  await page.goto(ROUTE);
  const fig = page.locator(FIRST);
  const play = fig.locator("[data-steps-play]");
  // Below the fold it waits at the first step.
  await expect(fig).toHaveAttribute("data-steps-ready", "");
  await expect(fig).toHaveAttribute("data-step", "1");
  await expect(fig).toHaveAttribute("data-playing", "false");
  await fig.evaluate((el) => el.scrollIntoView({ block: "center" }));
  await expect(fig).toHaveAttribute("data-playing", "true");
  await expect(play).toHaveText("Pause");
  await expect(play).toHaveAttribute("aria-label", "Pause the steps");
  await page.clock.runFor(STEP_MS);
  await expect(fig).toHaveAttribute("data-step", "2");
  await page.clock.runFor(STEP_MS * (COUNT - 2));
  await expect(fig).toHaveAttribute("data-step", String(COUNT));
  await expect(fig).toHaveAttribute("data-playing", "false");
  await expect(play).toHaveText("Replay");
  await page.clock.runFor(STEP_MS * 4); // it stops at the end: no loop
  await expect(fig).toHaveAttribute("data-step", String(COUNT));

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

  // Playing again, then scrolled away: it pauses, and goes on when it is back.
  await play.click();
  await expect(fig).toHaveAttribute("data-playing", "true");
  await page.evaluate(() => window.scrollTo(0, 0));
  await expect(fig).toHaveAttribute("data-playing", "false");
  await page.clock.runFor(STEP_MS * 3);
  await expect(fig).toHaveAttribute("data-step", "3");
  await fig.evaluate((el) => el.scrollIntoView({ block: "center" }));
  await expect(fig).toHaveAttribute("data-playing", "true");
  await page.clock.runFor(STEP_MS * 3);
  await expect(fig).toHaveAttribute("data-step", String(COUNT));
  expect(problems).toEqual([]);
});

test("reduced motion: no autoplay, no Play button, manual stepping, no transitions", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  await page.emulateMedia({ reducedMotion: "reduce" });
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.clock.install();
  await page.goto(ROUTE);
  const fig = page.locator(FIRST);
  await fig.evaluate((el) => el.scrollIntoView({ block: "center" }));
  await expect(fig).toHaveAttribute("data-steps-ready", "");
  await page.clock.runFor(STEP_MS * 3);
  await expect(fig).toHaveAttribute("data-step", "1");
  await expect(fig.locator("[data-steps-play]")).toBeHidden();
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

test("phone, 390px: the controls of every stepped figure fit in its header, and the readout keeps one height", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  await page.emulateMedia({ reducedMotion: "reduce" });
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto(ROUTE);
  const figs = page.locator("figure[data-steps]");
  const n = await figs.count();
  expect(n).toBe(9);
  for (let i = 0; i < n; i++) {
    const fig = figs.nth(i);
    const id = await fig.getAttribute("id");
    const box = (await fig.boundingBox())!;
    const ctl = (await fig.locator("[data-steps-controls]").boundingBox())!;
    expect(ctl.x, id!).toBeGreaterThanOrEqual(box.x);
    expect(ctl.x + ctl.width, id!).toBeLessThanOrEqual(box.x + box.width + 0.5);
    for (const sel of ["[data-steps-prev]", "[data-steps-next]"]) expect((await fig.locator(sel).boundingBox())!.height, `${id} ${sel}`).toBeGreaterThanOrEqual(44);
    // The step text strip does not change height from one step to the next, so the drawing does not jump.
    const strip = fig.locator(".fig-readout");
    const before = (await strip.boundingBox())!.height;
    await fig.locator("[data-steps-next]").click();
    expect((await strip.boundingBox())!.height, id!).toBe(before);
  }
});
