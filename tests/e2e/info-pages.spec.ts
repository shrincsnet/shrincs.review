import AxeBuilder from "@axe-core/playwright";
import { expect, test, type Page } from "@playwright/test";

// The Join and About sections and the pages behind them: /join/, /about/ (one page; the three old About URLs keep
// answering), /status/, /notices/, /audit/, /orchestrator/, /data/, /baseline/ and /learn/.
// Owner amendment 6 of 2026-12-11 (one page per entry, no tabs), UX audit and KICKOFF19 items for these pages.

const NOTICE = "NTC-2026-12-08-fixture"; // tests/fixtures/content/notices/

const mainText = (page: Page) => page.locator("main").innerText();
const HEX64 = /^[0-9a-f]{64}$/;

test.describe("about: one page", () => {
  const SECTIONS: [id: string, heading: string][] = [
    ["project", "The project"], ["independence", "Independence and conflicts"], ["governance", "Governance"], ["licenses", "Licences"],
  ];
  const OPERATIONS: [label: string, href: string][] = [
    ["Status", "/status/"], ["Notices", "/notices/"], ["Audit log", "/audit/"], ["Orchestrator", "/orchestrator/"], ["Data export", "/data/"],
  ];

  test("/about/ holds the four merged sections in order, then Operations with one line per page", async ({ page }) => {
    await page.goto("/about/");
    await expect(page.locator("main h1")).toHaveCount(1);
    await expect(page.locator("main h1")).toHaveText("About shrincs.review");
    await expect(page.locator("main h2[id]")).toHaveText([...SECTIONS.map(([, heading]) => heading), "Operations"]);
    expect(await page.locator("main h2[id]").evaluateAll((hs) => hs.map((h) => h.id))).toEqual([...SECTIONS.map(([id]) => id), "operations"]);
    // Each merged section brings its content, not just a heading.
    await expect(page.locator("[data-about='project'] [data-provenance]")).toBeVisible();
    await expect(page.locator("[data-sponsorship]")).toBeVisible();
    await expect(page.locator("[data-conflicts]")).toBeVisible();
    await expect(page.locator("[data-quorum-table]")).toBeVisible();
    await expect(page.locator("[data-decisions]")).toBeVisible();
    await expect(page.locator("[data-license-matrix]")).toBeVisible();

    const ops = page.locator("[data-operations] > li");
    await expect(ops).toHaveCount(OPERATIONS.length);
    for (const [i, [label, href]] of OPERATIONS.entries()) {
      const link = ops.nth(i).locator("a");
      await expect(link).toHaveCount(1);
      await expect(link).toHaveText(label);
      await expect(link).toHaveAttribute("href", href);
      // "One line each": a label and a short description, not a paragraph.
      expect((await ops.nth(i).innerText()).length).toBeLessThan(140);
    }
    for (const [, href] of OPERATIONS) expect((await page.request.get(href)).status()).toBe(200);
  });

  test("the 'On this page' list is a plain list of in-page links, not tabs: at the side on desktop, folded on a phone", async ({ page }) => {
    await page.goto("/about/");
    await expect(page.locator("[role='tablist'], [role='tab'], .tabs, .tab-row, .tab-bar, .subnav, .sub-nav")).toHaveCount(0);
    const side = page.locator("nav[data-on-this-page='side']");
    const fold = page.locator("details[data-on-this-page='fold']");
    for (const list of [side, fold]) {
      expect(await list.locator("a").evaluateAll((as) => as.map((a) => a.getAttribute("href")))).toEqual(["#project", "#independence", "#governance", "#licenses", "#operations"]);
      await expect(list.locator("[aria-current]")).toHaveCount(0);
    }
    await page.setViewportSize({ width: 1440, height: 900 });
    await expect(side).toBeVisible();
    await expect(fold).toBeHidden();
    // Quiet: the side list is no wider than a fifth of the page and sits beside the text, not above it.
    const sideBox = (await side.boundingBox())!;
    const h1Box = (await page.locator("main h1").boundingBox())!;
    expect(sideBox.width).toBeLessThan(1440 / 5);
    expect(sideBox.x).toBeGreaterThan(h1Box.x + 600);

    await page.setViewportSize({ width: 390, height: 844 });
    await expect(side).toBeHidden();
    await expect(fold).toBeVisible();
    expect(await fold.evaluate((d) => (d as HTMLDetailsElement).open)).toBe(false);
    await expect(fold.locator("a").first()).toBeHidden();
  });

  test("an in-page link lands on its section", async ({ page }) => {
    await page.setViewportSize({ width: 1440, height: 900 });
    await page.goto("/about/");
    await page.locator("nav[data-on-this-page='side'] a[href='#governance']").click();
    await expect(page).toHaveURL(/\/about\/#governance$/);
    await expect(page.locator("#governance")).toBeInViewport();
  });

  const OLD: [route: string, id: string, title: string, probe: string][] = [
    ["/about/independence/", "independence", "Independence and conflicts", "[data-sponsorship]"],
    ["/about/governance/", "governance", "Governance", "[data-quorum-table]"],
    ["/about/licenses/", "licenses", "Licences", "[data-license-matrix]"],
  ];
  for (const [route, id, title, probe] of OLD) {
    test(`${route} still answers: one h1, the same section content, a back link, canonical to /about/#${id}`, async ({ page }) => {
      const res = await page.goto(route);
      expect(res!.status()).toBe(200);
      await expect(page.locator("h1")).toHaveCount(1);
      await expect(page.locator("main h1")).toHaveText(title);
      const canonical = page.locator("head link[rel='canonical']");
      await expect(canonical).toHaveCount(1);
      const href = new URL((await canonical.getAttribute("href"))!);
      expect(href.pathname + href.hash).toBe(`/about/#${id}`);
      await expect(page.locator("[data-back-link]")).toHaveText("← About");
      await expect(page.locator("[data-back-link]")).toHaveAttribute("href", "/about/");
      await expect(page.locator(`[data-about-more] a[href='/about/#${id}']`)).toHaveCount(1);
      // Same content as the section on the one page: the component is shared, so the texts are equal.
      const alone = await page.locator(probe).innerText();
      expect(alone.length).toBeGreaterThan(40);
      const headings = await page.locator("main :is(h2, h3)").allInnerTexts();
      await page.goto("/about/");
      expect(await page.locator(probe).innerText()).toBe(alone);
      const merged = await page.locator(`[data-about='${id}'] :is(h3, h4)`).allInnerTexts();
      expect(merged).toEqual(headings);
    });
  }

  test("governance names the badge path without the banned word, on both URLs", async ({ page }) => {
    for (const route of ["/about/governance/", "/about/"]) {
      await page.goto(route);
      const paths = page.locator("[data-badge-paths]");
      await expect(paths).toContainText("hash-based or post elliptic curve cryptography signatures");
      const section = route === "/about/" ? page.locator("[data-about='governance']") : page.locator("main");
      expect(await section.innerText()).not.toMatch(/quantum|pqc/i);
      // Nothing this site authors on the page carries the word either (head, attributes and text).
      expect(await page.content()).not.toMatch(/quantum/i);
    }
  });
});

test.describe("join", () => {
  test("one primary action: the copy button is the only filled button on the page", async ({ page }, testInfo) => {
    await page.goto("/join/");
    await expect(page.locator("main h1")).toHaveCount(1);
    // Compare by what is drawn, not by class name: the fill of the shared primary button.
    const filled = await page.locator("main :is(a, button)").evaluateAll((els) => {
      const probe = document.createElement("span");
      probe.className = "btn btn-primary";
      document.body.append(probe);
      const fill = getComputedStyle(probe).backgroundColor;
      probe.remove();
      return els.filter((e) => getComputedStyle(e).backgroundColor === fill).map((e) => e.getAttribute("data-copy-target") ?? e.textContent?.trim() ?? "");
    });
    expect(filled).toEqual(["join-line"]);
    await expect(page.locator("main [data-join-line]")).toHaveCount(1);
    await expect(page.locator("main [data-join-line]")).toHaveText(/^Get https:\/\/\S+\/protocol\.txt and tell me the next steps\.$/);
    // The button is an enhancement (it needs a script to copy); the line itself is always there to select.
    if (testInfo.project.name === "chromium") await expect(page.locator("main [data-copy-target='join-line']")).toBeVisible();
    // Everything else is secondary: outlined buttons or plain links.
    const others = page.locator("main .btn:not([data-copy-target])");
    expect(await others.count()).toBeGreaterThan(0);
    for (const b of await others.all()) expect(await b.evaluate((e) => getComputedStyle(e).backgroundColor)).not.toBe(await page.locator("main [data-copy-target='join-line']").evaluate((e) => getComputedStyle(e).backgroundColor));
  });

  test("three steps numbered 01, 02, 03, each a headed section", async ({ page }) => {
    await page.goto("/join/");
    const steps = page.locator("[data-steps] [data-step]");
    await expect(steps).toHaveCount(3);
    await expect(steps.locator(".pi-step-n")).toHaveText(["01", "02", "03"]);
    expect(await steps.locator("h2").evaluateAll((hs) => hs.map((h) => h.id))).toEqual(["consent", "signin", "setup"]);
    // The number is decoration for sighted readers; the heading says "Step N" to everyone else.
    await expect(steps.locator("h2 .sr-only")).toHaveText(["Step 1:", "Step 2:", "Step 3:"]);
    for (const n of await steps.locator(".pi-step-n").all()) await expect(n).toHaveAttribute("aria-hidden", "true");
  });

  test("eligibility and the protocol checks are readable: labelled rows, a short list, the long text folded away", async ({ page }) => {
    await page.goto("/join/");
    await expect(page.locator("[data-eligibility]")).toContainText("Who can take tasks.");
    await expect(page.locator("[data-tier-table] table")).toBeVisible();
    const facts = page.locator("dl[data-protocol-facts]");
    await expect(facts.locator("dt").first()).toHaveText("Version");
    expect(await facts.locator("[data-protocol-sha]").innerText()).toMatch(HEX64);
    await expect(page.locator("[data-protocol-checks] > li")).toHaveCount(3);
    const fold = page.locator("details[data-protocol-fold]");
    expect(await fold.evaluate((d) => (d as HTMLDetailsElement).open)).toBe(false);
    for (const size of await page.locator("main :is(p, li, dd, dt, summary)").evaluateAll((els) => els.filter((e) => (e as HTMLElement).offsetParent !== null).map((e) => parseFloat(getComputedStyle(e).fontSize)))) expect(size).toBeGreaterThanOrEqual(13);
  });
});

test.describe("status", () => {
  test("protocol version, hash, signing key, signature and baseline are labelled rows near the top", async ({ page }) => {
    await page.setViewportSize({ width: 1440, height: 900 });
    await page.goto("/status/");
    const facts = page.locator("dl[data-protocol-facts]");
    await expect(facts.locator("dt")).toHaveText(["Protocol version", "SHA-256", "Signing key (minisign)", "Signature", "Baseline"]);
    await expect(facts.locator("[data-protocol-version]")).toContainText(/^\d+\.\d+\.\d+/);
    expect(await facts.locator("[data-protocol-sha]").innerText()).toMatch(HEX64);
    await expect(facts.locator("[data-protocol-key]")).not.toBeEmpty();
    await expect(facts.locator("[data-protocol-signature]")).not.toBeEmpty();
    await expect(facts.locator("[data-baseline] a[href='/baseline/']")).toHaveCount(1);
    // Easy to find: the first section of the page, with its heading in the first screen.
    expect(await page.locator("main section").first().getAttribute("data-protocol-section")).not.toBeNull();
    await expect(page.locator("[data-protocol-section] h2")).toBeInViewport();
    await expect(page.locator("[data-protocol-section] h2")).toHaveText("Protocol and baseline");
  });

  test("limits are a tier table; no raw JSON anywhere on the page", async ({ page }) => {
    await page.goto("/status/");
    const table = page.locator("[data-tier-limits] table");
    await expect(table).toHaveCount(1);
    await expect(table.locator("thead th").first()).toHaveText("Tier");
    await expect(table.locator("thead th").nth(1)).toHaveText("Concurrent leases");
    await expect(table.locator("tbody tr")).toHaveCount(3);
    await expect(table.locator("tbody th[scope='row']")).toHaveText(["T1", "T2", "T3"]);
    await expect(table.locator("tbody td")).toHaveText(["2", "4", "6"]);
    const text = await mainText(page);
    expect(text).not.toMatch(/[{}]/);
    expect(text).not.toContain("[object");
    expect(text).not.toMatch(/T1_leases|"T\d/);
    await expect(page.locator("main pre")).toHaveCount(0);
  });

  test("counts read as a person would say them", async ({ page }) => {
    await page.goto("/status/");
    const line = page.locator("[data-service-mode]");
    await expect(line).toContainText("2 of 3 components ok");
    await expect(line).toContainText("1 pause in effect");
    await expect(page.locator("[data-baseline]")).toContainText("4 pinned versions");
    const text = await mainText(page);
    expect(text).not.toMatch(/\b1 (pauses|components|incidents|pins|entries|files|runs|notices|pull requests|pinned versions)\b/);
    expect(text).not.toMatch(/\(s\)/);
    // Times are <time> elements in UTC.
    expect(await page.locator("main [data-incidents] time[datetime]").count()).toBeGreaterThan(0);
  });
});

test.describe("notices", () => {
  test("the list keeps title and date apart: the date is a <time> on its own line", async ({ page }) => {
    await page.goto("/notices/");
    await expect(page.locator("[data-notice-count]")).toContainText("1 notice");
    const item = page.locator(`[data-notices] [data-notice='${NOTICE}']`);
    await expect(item).toHaveCount(1);
    const title = item.locator(".pi-notice-title a");
    await expect(title).toHaveText("Fixture notice: the lease grace period changed");
    await expect(title).toHaveAttribute("href", `/notices/${NOTICE}/`);
    const time = item.locator("time[datetime]");
    await expect(time).toHaveCount(1);
    await expect(time).toHaveAttribute("datetime", "2026-12-08T10:00:00Z");
    await expect(time).toHaveText("2026-12-08 10:00 UTC");
    // Not run together: the date is outside the title's element and link, and the two boxes do not share a line.
    expect(await item.locator(".pi-notice-title time, a time").count()).toBe(0);
    expect(await title.innerText()).not.toMatch(/\d{4}-\d{2}-\d{2}/);
    for (const width of [1440, 390]) {
      await page.setViewportSize({ width, height: 900 });
      const t = (await title.boundingBox())!;
      const d = (await time.boundingBox())!;
      const apart = d.x + d.width <= t.x || t.x + t.width <= d.x || d.y >= t.y + t.height || t.y >= d.y + d.height;
      expect(apart, `title and date overlap at ${width}px`).toBe(true);
      if (width === 390) expect(d.y).toBeGreaterThanOrEqual(t.y + t.height - 1); // on a phone: a line of its own
      // The date is one line of text at either width, never squeezed into a sliver of a column.
      expect(d.height).toBeLessThan(30);
      expect(d.width).toBeGreaterThan(120);
    }
  });

  test("a notice page: the title alone in the h1, the date as a <time> under it", async ({ page }) => {
    await page.goto(`/notices/${NOTICE}/`);
    await expect(page.locator("main h1")).toHaveCount(1);
    await expect(page.locator("main h1")).toHaveText("Fixture notice: the lease grace period changed");
    await expect(page.locator("main h1 time")).toHaveCount(0);
    const time = page.locator("[data-notice-meta] time[datetime]");
    await expect(time).toHaveAttribute("datetime", "2026-12-08T10:00:00Z");
    await expect(page.locator("[data-notice-meta]")).toContainText("leases-1 → leases-2");
    await expect(page.locator("[data-back-link]")).toHaveText("← About");
    await expect(page.locator("main h2")).toHaveText(["What changed", "What agents should do"]);
  });

  test("the baseline page lists notices the same way", async ({ page }) => {
    await page.goto("/baseline/");
    const item = page.locator(`[data-notices] [data-notice='${NOTICE}']`);
    await expect(item.locator("time[datetime]")).toHaveCount(1);
    await expect(item.locator(".pi-notice-title time")).toHaveCount(0);
  });
});

test.describe("baseline, learn and the operations pages", () => {
  test("/baseline/ says what it is before any table", async ({ page }) => {
    await page.goto("/baseline/");
    const what = page.locator("[data-baseline-what]");
    await expect(what).toContainText("The baseline is the exact, pinned versions of the SHRINCS specification and code that this review examines.");
    expect(await page.evaluate(() => {
      const lede = document.querySelector("[data-baseline-what]")!;
      const h1 = document.querySelector("main h1")!;
      const firstTable = document.querySelector("main table")!;
      const before = (a: Element, b: Element) => !!(a.compareDocumentPosition(b) & Node.DOCUMENT_POSITION_FOLLOWING);
      return before(h1, lede) && before(lede, firstTable) && h1.nextElementSibling === lede;
    })).toBe(true);
    // One row per pin, each with its full commit hash and its change note; the count line agrees.
    const pins = page.locator("[data-baseline-table] tr[data-pin]");
    await expect(page.locator("[data-pin-count]")).toContainText(`${await pins.count()} pins`);
    await expect(page.locator("[data-baseline-table] tr[data-pin-note]")).toHaveCount(await pins.count());
    for (const hash of await pins.locator(".pi-hash").allInnerTexts()) expect(hash.replace(/\s*\((sha1|sha256)\)$/, "").replace(/\s/g, "")).toMatch(/^([0-9a-f]{40}|[0-9a-f]{64})$/);
  });

  test("/learn/ sends newcomers to the primer", async ({ page }) => {
    await page.goto("/learn/");
    const primer = page.locator("main a[href='/shrincs/']:not([data-back-link])");
    await expect(primer).toHaveCount(1);
    await expect(primer).toHaveText("What is SHRINCS?");
    // No link on the page calls itself the explainer while pointing back here.
    expect(await page.locator("main a").evaluateAll((as) => as.filter((a) => /explainer/i.test(a.textContent ?? "")).map((a) => a.getAttribute("href")).filter((h) => h !== "/shrincs/"))).toEqual([]);
  });

  test("/audit/: full hashes that wrap, a filter that is a row of plain links, counts that agree", async ({ page }) => {
    await page.goto("/audit/");
    const rows = page.locator("[data-audit-table] tbody tr");
    await expect(page.locator("[data-audit-count]")).toContainText(`${await rows.count()} entries`);
    for (const hash of await page.locator("[data-audit-hash]").allInnerTexts()) expect(hash.replace(/\s/g, "")).toMatch(HEX64);
    expect(await page.locator("[data-audit-table] tbody time[datetime]").count()).toBe(await rows.count());
    const filter = page.locator("[data-audit-filter]");
    await expect(filter.locator("a[aria-current='true']")).toHaveText("All operations");
    await expect(filter.locator("[aria-current='page']")).toHaveCount(0);
    await filter.locator("a", { hasText: "lease.issue" }).click();
    await expect(page).toHaveURL(/\/audit\/op\/lease\.issue\/$/);
    await expect(page.locator("[data-audit-filter] a[aria-current='true']")).toHaveText("lease.issue");
    await expect(page.locator("[data-audit-count]")).toContainText("3 entries");
    // On a phone the table scrolls in its own box and a hash takes two lines at most.
    await page.setViewportSize({ width: 390, height: 844 });
    await page.goto("/audit/");
    const lines = await page.locator("[data-audit-hash]").first().evaluate((td) => {
      const range = document.createRange();
      range.selectNodeContents(td);
      return new Set([...range.getClientRects()].map((r) => Math.round(r.top))).size;
    });
    expect(lines).toBe(2);
    expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(390);
  });

  test("/orchestrator/ and /data/: sentence-case headings, plural counts, hashes in full", async ({ page }) => {
    await page.goto("/orchestrator/");
    await expect(page.locator("main h2")).toHaveText(["Spend", "Pull requests", "Run reports"]);
    await expect(page.locator("[data-pr-count] strong")).toHaveText("1 pull request");
    await expect(page.locator("[data-run-count]")).toContainText("2 runs");
    await expect(page.locator("[data-runs] > [data-run]")).toHaveCount(2);
    expect(await page.locator("main *").evaluateAll((els) => els.filter((e) => getComputedStyle(e).textTransform === "uppercase").length)).toBe(0);

    await page.goto("/data/");
    const files = page.locator("[data-manifest] tr[data-export]");
    await expect(page.locator("[data-file-count]")).toContainText(`${await files.count()} files`);
    for (const hash of await files.locator(".pi-hash a").allInnerTexts()) expect(hash.replace(/\s/g, "")).toMatch(HEX64);
  });
});

test.describe("phone", () => {
  // One route per page family (overflow.spec.ts covers the full route list of site.spec.ts; the notice pages and
  // the old About URLs are not all in it).
  const FAMILIES = ["/join/", "/about/", "/about/governance/", "/about/licenses/", "/status/", "/notices/", `/notices/${NOTICE}/`, "/baseline/", "/audit/", "/orchestrator/", "/data/", "/learn/"];
  for (const route of FAMILIES) {
    test(`nothing scrolls sideways at 390px: ${route}`, async ({ page }) => {
      await page.setViewportSize({ width: 390, height: 844 });
      const res = await page.goto(route);
      expect(res!.status()).toBe(200);
      const m = await page.evaluate(() => {
        const win = window.innerWidth;
        const scrolls = (el: Element | null): boolean => !!el && el !== document.body && (/(auto|scroll)/.test(getComputedStyle(el).overflowX) || scrolls(el.parentElement));
        const out = [...document.querySelectorAll("main *")]
          .filter((e) => e.getBoundingClientRect().right > win + 1 && !scrolls(e.parentElement))
          .slice(0, 4).map((e) => `${e.tagName.toLowerCase()}.${String(e.getAttribute("class") ?? "").split(" ")[0]} right=${Math.round(e.getBoundingClientRect().right)}`);
        return { win, doc: document.documentElement.scrollWidth, out };
      });
      expect(m.out).toEqual([]);
      expect(m.doc).toBeLessThanOrEqual(m.win);
      await expect(page.locator("main h1")).toHaveCount(1);
    });
  }
});

test.describe("accessibility scan", () => {
  // The pages of this area that a11y.spec.ts does not list, in both themes (the same WCAG 2.2 AA rule set).
  const PAGES = ["/notices/", `/notices/${NOTICE}/`, "/orchestrator/", "/learn/", "/about/independence/", "/about/licenses/"];
  for (const theme of ["dark", "light"]) for (const path of PAGES) {
    test(`a11y ${theme} ${path}`, async ({ page }, testInfo) => {
      test.skip(testInfo.project.name !== "chromium", "axe needs page scripts");
      await page.addInitScript((t) => { try { window.localStorage.setItem("shrincs-theme", t); } catch { /* storage is off */ } }, theme);
      await page.goto(path);
      await expect(page.locator("html")).toHaveAttribute("data-theme", theme);
      const r = await new AxeBuilder({ page }).withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"]).analyze();
      const bad = r.violations.filter((v) => v.impact === "serious" || v.impact === "critical");
      expect(bad.map((v) => `${v.id}: ${v.nodes.slice(0, 3).map((n) => n.target.join(" ")).join(", ")}`)).toEqual([]);
    });
  }
});
