import { expect, test, type Page } from "@playwright/test";

// The home Merkle hero (session 17): server-rendered SVG, external /js/merkle-hero.js, Pause/Play, reduced motion.
const CSP = "default-src 'self'; script-src 'self'; style-src 'self'; img-src 'self' data:; font-src 'self'";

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

test("the hero SVG renders as a complete static frame", async ({ page }) => {
  await page.emulateMedia({ reducedMotion: "reduce" });
  await page.goto("/");
  const fig = page.locator("[data-merkle-hero]");
  await expect(fig.locator("svg[role='img']")).toBeVisible();
  await expect(fig.locator("[data-node]")).toHaveCount(15);
  await expect(fig.locator("[data-node='s0']")).toHaveClass(/is-ok/);
  await expect(fig.locator("[data-node='l0']")).toHaveClass(/is-spent/);
  await expect(fig.locator("[data-readout-1]")).toHaveText("VERIFY · counter 2 · VALID");
  await expect(fig).toContainText("sf_root");
  await expect(fig.locator("figcaption")).toContainText("two signatures from one one-time key leak");
});

test("no JS: static frame and no pause button", async ({ page, javaScriptEnabled }) => {
  test.skip(javaScriptEnabled, "no-JS project only");
  await page.goto("/");
  await expect(page.locator("[data-merkle-hero] [data-node='s0']")).toHaveClass(/is-ok/);
  await expect(page.locator("[data-merkle-toggle]")).toBeHidden();
});

test("pause button toggles the animation, with no console errors under the CSP", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  const problems = await withCsp(page);
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await page.goto("/");
  const fig = page.locator("[data-merkle-hero]");
  const btn = fig.locator("[data-merkle-toggle]");
  await expect(btn).toBeVisible();
  await expect(fig).toHaveAttribute("data-playing", "true");
  await expect(fig.locator("[data-readout-1]")).toContainText("BUILD");
  await btn.click();
  await expect(fig).toHaveAttribute("data-playing", "false");
  await expect(btn).toHaveText("Play");
  await expect(btn).toHaveAttribute("aria-pressed", "true");
  const frozen = await fig.locator("[data-readout-1]").textContent();
  await page.waitForTimeout(1600);
  await expect(fig.locator("[data-readout-1]")).toHaveText(frozen ?? "");
  await btn.click();
  await expect(fig).toHaveAttribute("data-playing", "true");
  await expect(btn).toHaveText("Pause");
  expect(problems).toEqual([]);
});

test("reduced motion: no animation, only the static frame", async ({ page, javaScriptEnabled }) => {
  test.skip(!javaScriptEnabled, "needs JS");
  const problems = await withCsp(page);
  await page.emulateMedia({ reducedMotion: "reduce" });
  await page.goto("/");
  const fig = page.locator("[data-merkle-hero]");
  await expect(fig).toHaveAttribute("data-motion", "reduced");
  await expect(fig.locator("[data-merkle-toggle]")).toBeHidden();
  await page.waitForTimeout(1500);
  await expect(fig.locator("[data-readout-1]")).toHaveText("VERIFY · counter 2 · VALID");
  expect(problems).toEqual([]);
});
