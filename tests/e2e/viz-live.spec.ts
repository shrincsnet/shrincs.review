// The live views against a stand-in API: each source is drawn when it arrives, a new event moves at once, pictures come from our
// own address, and a page works with an API that has neither the events nor the pictures yet.
import AxeBuilder from "@axe-core/playwright";
import { expect, type Page, test } from "@playwright/test";

test.skip(({ javaScriptEnabled }) => !javaScriptEnabled, "the views need scripts");

const SITE = "http://live.test";
const PNG = Buffer.from("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==", "base64");
const at = (ago = 0) => new Date(Date.now() - ago).toISOString();
const lease = (n: number, login = "ada") => ({ id: `LSE-${n}`, task: `TASK-${n}`, holder: login === "ada" ? 7 : 8, holder_login: login, kind: "lead-research", agent_declared: { tool: "pi", model: "m" }, issued_at: at(60_000), last_heartbeat_at: at(1000), state: "active", sublayer: "spec", notes: [] });
const window_ = { leases_claimed: 9, leases_fulfilled: 5, leases_released: 1, leases_expired: 0, prs_merged: 4, submissions: 5, points_awarded: 3, audit_events: 21 };
const status = (age = 0) => ({
  generated_at: at(age), recent_events: [{ seq: 5, at: at(), actor: "ada", op: "lease.note", object: "LSE-1" }], service: { components: [] }, stuck: {},
  queues: { tasks: { open_slots: 1234, active_leases: 2 }, prs: { open_total: 6, open_failing: 1 }, task_window: { on_offer: 55 } },
  throughput: { windows: { "5m": window_, "1h": window_, "24h": window_ }, buckets_5m: [{ merges: 1, submissions: 2 }] },
});
type Answer = object | number | null;

/** Serves the built site at a name that is not this machine's, as the public sees it. `api` answers by path; null never answers. */
async function open(page: Page, baseURL: string, path: string, api: (path: string, query: URLSearchParams) => Answer) {
  const asked: string[] = [], errors: string[] = [];
  page.on("pageerror", (e) => errors.push(e.message));
  await page.route("**/*", async (route) => {
    const url = new URL(route.request().url());
    asked.push(url.origin === SITE ? url.pathname + url.search : url.href);
    if (/^\/(api|data)\//.test(url.pathname)) {
      const a = api(url.pathname, url.searchParams);
      if (a === null) return;
      if (typeof a === "number") return route.fulfill({ status: a, json: { error: "x" } });
      if (a instanceof Buffer) return route.fulfill({ contentType: "image/png", body: a });
      return route.fulfill({ json: a, headers: { date: new Date().toUTCString() } });
    }
    return route.fulfill({ response: await route.fetch({ url: baseURL + url.pathname }) });
  });
  await page.goto(SITE + path);
  return { asked, errors };
}
const MAP = { areas: [{ title: "Specification", sublayers: [{ id: "spec", title: "Normative Spec", counts: { available: 9, leased: 2 } }] }] };
const events = (after: number, list: { seq: number }[]) => ({ schema: "shrincs-live-events/1", generated_at: at(), latest_seq: list.at(-1)?.seq ?? 0, complete: after > 0, events: list.filter((e) => e.seq > after) });

test("the swarm draws what it has while the status is still on its way, and shows a new lease from its event", async ({ page, baseURL }) => {
  const log = [{ seq: 5, at: at(), actor: "ada", op: "lease.note", object: "LSE-1", lease: lease(1) }];
  const { asked, errors } = await open(page, baseURL!, "/viz/swarm/live/", (p, q) => {
    if (p === "/api/v1/leases") return { leases: [lease(1), lease(2, "bob")] };
    if (p === "/api/v1/tasks/map") return MAP;
    if (p === "/api/v1/telemetry/events") return events(Number(q.get("after")), log);
    if (p.startsWith("/api/v1/avatars/")) return PNG;
    return p === "/api/v1/status/live" ? null : 404;
  });
  await expect(page.locator('[data-key="a:bob"]')).toBeVisible();
  await expect(page.locator('[data-key="k:spec"]')).toContainText("2 in hand");
  await expect(page.locator('[data-vz="queue"]')).toHaveText("--");
  await expect(page.locator('[data-key="a:ada"] img')).toHaveAttribute("src", "/api/v1/avatars/7");
  const title = { _untrusted: true, boundary: "0123abcd", content: "<<<UNTRUSTED_0123abcd>>>\nQuestion: <b>does it hold?</b>\n<<<END_UNTRUSTED_0123abcd>>>" };
  log.push({ seq: 6, at: at(), actor: "ada", op: "lease.issue", object: "LSE-3", lease: { ...lease(3), title } as never });
  await expect(page.locator('[data-key="l:LSE-3"] .vz-name')).toHaveText("<b>does it hold?</b>", { timeout: 4000 });
  await expect(page.locator('[data-key="a:ada"] .vz-sub')).toContainText("2 tasks");
  // The contrast of a card that is there, not of one that still fades in.
  await expect.poll(() => page.evaluate(() => document.getAnimations().filter((x) => x.playState === "running").length)).toBe(0);
  expect((await new AxeBuilder({ page }).include(".vz").analyze()).violations.map((v) => v.id)).toEqual([]);
  expect(asked.filter((a) => a.startsWith("http"))).toEqual([]);
  expect(errors).toEqual([]);
});

test("with an API from before the events route the status brings the events, and no picture is asked for", async ({ page, baseURL }) => {
  const { asked, errors } = await open(page, baseURL!, "/viz/swarm/live/", (p) => p === "/api/v1/status/live" ? status() : p === "/api/v1/leases" ? { leases: [lease(1)] } : p === "/api/v1/tasks/map" ? MAP : 404);
  await expect(page.locator('[data-vz="queue"]')).toHaveText("1,234");
  await expect(page.locator('[data-vz="conn"]')).toHaveText("Live · 21 events in 5 minutes");
  await expect(page.locator('[data-key="l:LSE-1"] .vz-sub')).toContainText("Progress note");
  await page.waitForTimeout(5000);
  expect(asked.filter((a) => a.startsWith("/api/v1/telemetry/events"))).toHaveLength(1);
  expect(asked.filter((a) => a.includes("avatar"))).toEqual([]);
  expect(errors).toEqual([]);
});

test("old numbers are not shown as live ones, and a limit is waited out", async ({ page, baseURL }) => {
  const { asked } = await open(page, baseURL!, "/viz/swarm/live/", (p) => p === "/api/v1/status/live" ? status(130_000) : p === "/api/v1/leases" ? { leases: [lease(1)] } : p === "/api/v1/telemetry/events" ? 429 : 404);
  await expect(page.locator('[data-vz="conn"]')).toContainText(/No answer, trying again\. Numbers are 2m old/);
  await expect(page.locator('[data-vz="dot"]')).toHaveClass(/is-bad/);
  await page.waitForTimeout(6000);
  expect(asked.filter((a) => a.startsWith("/api/v1/telemetry/events")).length).toBeLessThanOrEqual(3);
});

/** Counts the list items of the swarm that are put in and taken out from now on. */
const watchCards = (page: Page) => page.evaluate(() => {
  const w = window as unknown as { cards: { added: string[]; removed: string[] } };
  w.cards = { added: [], removed: [] };
  const keys = (list: NodeList) => [...list].filter((n): n is HTMLElement => n instanceof HTMLLIElement).map((n) => n.dataset.key ?? "");
  new MutationObserver((all) => { for (const m of all) { w.cards.added.push(...keys(m.addedNodes)); w.cards.removed.push(...keys(m.removedNodes)); } })
    .observe(document.querySelector("[data-vz-flow]")!, { childList: true, subtree: true });
});
const cards = (page: Page) => page.evaluate(() => (window as unknown as { cards: { added: string[]; removed: string[] } }).cards);

for (const motion of ["no-preference", "reduce"] as const) {
  test(`a new task moves the other cards and builds none of them again (motion: ${motion})`, async ({ page, baseURL }) => {
    await page.emulateMedia({ reducedMotion: motion });
    const log = [{ seq: 5, at: at(), actor: "ada", op: "lease.note", object: "LSE-1", lease: lease(1) }];
    const { errors } = await open(page, baseURL!, "/viz/swarm/live/", (p, q) =>
      p === "/api/v1/leases" ? { leases: [1, 2, 3, 4].map((n) => lease(n)) } : p === "/api/v1/tasks/map" ? MAP : p === "/api/v1/telemetry/events" ? events(Number(q.get("after")), log) : p === "/api/v1/status/live" ? status() : 404);
    const old = page.locator('[data-vz-col="hand"] li[data-key="l:LSE-2"]');
    await expect(old).toBeVisible();
    await expect(page.locator('[data-vz="queue"]')).toHaveText("1,234");
    await page.waitForTimeout(700);
    await watchCards(page);
    await old.evaluate((n) => { (n as HTMLElement & { mine?: boolean }).mine = true; });
    log.push({ seq: 6, at: at(), actor: "ada", op: "lease.issue", object: "LSE-9", lease: lease(9) });
    await expect(page.locator('[data-vz-col="hand"] li').first()).toHaveAttribute("data-key", "l:LSE-9", { timeout: 6000 });
    const slides = await old.evaluate((n) => n.getAnimations().length);
    expect(slides).toBe(motion === "reduce" ? 0 : 1);
    // A later event of a card that is there changes it in its place.
    log.push({ seq: 7, at: at(), actor: "ada", op: "lease.fulfill", object: "LSE-2", lease: lease(2) });
    await expect(old.locator(".vz-sub")).toContainText("Sent in", { timeout: 6000 });
    expect(await old.evaluate((n) => (n as HTMLElement & { mine?: boolean }).mine)).toBe(true);
    expect(await cards(page)).toEqual({ added: ["l:LSE-9"], removed: [] });
    await expect(page.locator('[data-vz-col="hand"] li').first()).toHaveAttribute("data-key", "l:LSE-9");
    await expect(page.locator(".vz-ghost")).toHaveCount(0);
    expect(errors).toEqual([]);
  });
}
