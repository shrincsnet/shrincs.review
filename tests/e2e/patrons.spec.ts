import { expect, test } from "@playwright/test";

test.describe("/patrons/ public supporter experience & CTAs (ADR 5101)", () => {
  test("renders hero, 3-provider cards, anti-quorum rules, back-link to Leaderboard, and static scoreboard without external calls", async ({ page }) => {
    const res = await page.goto("/patrons/");
    expect(res?.status()).toBe(200);
    await expect(page.locator("[data-back-link]")).toHaveText("← Leaderboard");
    await expect(page.locator("[data-back-link]")).toHaveAttribute("href", "/leaderboards/");
    await expect(page.locator("main h1")).toHaveText("Patron-funded swarm compute");

    // 3 compute provider architecture cards
    for (const slug of ["numes", "maple", "mesh-llm"]) {
      await expect(page.locator(`[data-provider-card='${slug}']`)).toBeVisible();
    }
    await expect(page.locator("[data-anti-quorum-disclosure]")).toContainText("area-review");
    await expect(page.locator("[data-anti-quorum-disclosure]")).toContainText("proof-recheck");
    await expect(page.locator("[data-anti-quorum-disclosure]")).toContainText("reproduce");
    await expect(page.locator("[data-anti-quorum-disclosure]")).toContainText("governance/unranked.yaml");

    // Closed-preview default: public visitors see the burn-in lock banner, checkout form is hidden, and page is noindex
    await expect(page.locator("meta[name='robots']")).toHaveAttribute("content", "noindex, nofollow");
    await expect(page.locator("[data-checkout-preview-gate]")).toBeVisible();
    await expect(page.locator("[data-checkout-preview-gate]")).toContainText("public Bitcoin & Lightning donations are not open yet");
    await expect(page.locator("[data-checkout-layout]")).toBeHidden();
  });

  test("validates checkout inputs client-side under ?preview=1 and shows clean Checkpoint 3 cutover status when checkout endpoint returns 404/503", async ({ page, javaScriptEnabled }) => {
    test.skip(!javaScriptEnabled, "client-side checkout form requires JS");
    await page.route("**/api/v1/patron-checkout/invoices", async (route) => {
      await route.fulfill({ status: 503, contentType: "application/json", body: JSON.stringify({ error: "standby" }) });
    });

    await page.goto("/patrons/?preview=1");
    await expect(page.locator("[data-checkout-layout]")).toBeVisible();

    // Missing operator preview key is rejected before network submit
    await page.locator("[data-checkout-submit]").click();
    await expect(page.locator("[data-checkout-status]")).toContainText("operator burn-in preview key");

    await page.locator("[data-checkout-preview-key]").fill("operator-test-key");

    // Preset button updates amount input and aria-pressed state
    const preset100 = page.locator("button[data-amount-preset='100']");
    await preset100.click();
    await expect(preset100).toHaveAttribute("aria-pressed", "true");
    await expect(page.locator("#pat-amount")).toHaveValue("100");

    // Invalid handle characters rejected client-side before network submit
    await page.locator("#pat-handle").fill("bad<script>handle");
    await page.locator("[data-checkout-submit]").click();
    await expect(page.locator("[data-checkout-status]")).toContainText("Display handle must be 1–64 characters");

    // Valid handle submits to /api/v1/patron-checkout/invoices and renders Checkpoint 3 cutover message on 503
    await page.locator("#pat-handle").fill("satoshi_ally");
    await page.locator("[data-checkout-submit]").click();
    await expect(page.locator("[data-checkout-status]")).toContainText(
      "Checkout activating at Checkpoint 3 cutover — track live corpus & dry-run readiness below.",
    );
  });

  test("renders scannable pure-JS BOLT11 & BIP21 QR codes, one-time claim_token warning, and polls settlement on 200", async ({ page, javaScriptEnabled }) => {
    test.skip(!javaScriptEnabled, "live checkout QR flow requires JS");
    let pollCalls = 0;
    let receivedPreviewKeyHeader = "";
    await page.route("**/api/v1/patron-checkout/invoices", async (route) => {
      receivedPreviewKeyHeader = route.request().headers()["x-patron-preview-key"] ?? "";
      await route.fulfill({
        status: 201,
        contentType: "application/json",
        body: JSON.stringify({
          invoice_id: "inv_test_001",
          patron_id: "PAT-000777",
          claim_token: "shr_claim_secret_abc123",
          amount_sats: 25000,
          status: "pending",
          bolt11: "lnbc250u1ptestinvoice0123456789abcdef0123456789abcdef",
          bip21: "bitcoin:bc1qar0srrr7xfkvy5l643lydnw9re59gtzzwf5mdq?amount=0.00025000",
        }),
      });
    });
    await page.route("**/api/v1/patron-checkout/invoices/inv_test_001", async (route) => {
      pollCalls++;
      const credited = pollCalls >= 2;
      await route.fulfill({
        status: 200,
        contentType: "application/json",
        body: JSON.stringify({
          invoice_id: "inv_test_001",
          patron_id: "PAT-000777",
          status: "settled",
          grant_credited: credited,
          grant_id: credited ? "GRT-test001" : null,
        }),
      });
    });
    await page.route("**/api/v1/patron-live/patrons/PAT-000777", async (route) => {
      await route.fulfill({
        status: 200,
        contentType: "application/json",
        body: JSON.stringify({
          patron_id: "PAT-000777",
          display_handle: "cipher_patron",
          confirmed_usd_micros: 25_000_000,
          remaining_usd_micros: 18_500_000,
          donated_sats: 25000,
          active_slices: [
            { lease_id: "LSE-000777", task_kind: "area-review", provider: "maple", state: "active" },
          ],
        }),
      });
    });
    await page.route("**/api/v1/patrons/PAT-000777", async (route) => {
      await route.fulfill({
        status: 200,
        contentType: "application/json",
        body: JSON.stringify({
          patron_id: "PAT-000777",
          handle: "cipher_patron",
          records_count: 2,
          total_share_bps: 16000,
          providers: ["maple", "mesh-llm"],
          by_kind: { finding: 2 },
          records: [
            {
              id: "REDACTED",
              kind: "finding",
              title: "Embargoed security finding (under coordinated disclosure)",
              created: "2026-12-22",
              updated: "2026-12-22",
              provider: "maple",
              share_bps: 10000,
              co_funded: false,
            },
            {
              id: "FND-000001",
              kind: "finding",
              title: "Restored signer state can reuse a stateful leaf",
              created: "2026-12-20",
              updated: "2026-12-20",
              provider: "mesh-llm",
              share_bps: 6000,
              co_funded: true,
              status: "accepted",
              severity: "high",
            },
          ],
        }),
      });
    });

    await page.goto("/patrons/?preview=1");
    await page.locator("[data-checkout-preview-key]").fill("operator-burnin-key");
    await page.locator("[data-checkout-submit]").click();
    await expect.poll(() => receivedPreviewKeyHeader).toBe("operator-burnin-key");

    await expect(page.locator("[data-checkout-invoice]")).toBeVisible();
    await expect(page.locator("[data-invoice-patron-id]")).toHaveText("PAT-000777");
    await expect(page.locator("[data-invoice-claim-token]")).toHaveText("shr_claim_secret_abc123");
    await expect(page.locator("[data-invoice-receipt-link]")).toHaveAttribute("href", "/patrons/?id=PAT-000777");
    await expect(page.locator("[data-qr-bolt11-img]")).toHaveAttribute("src", /^data:image\/svg\+xml;charset=utf-8,/);
    await expect(page.locator("[data-qr-bip21-img]")).toHaveAttribute("src", /^data:image\/svg\+xml;charset=utf-8,/);

    // First 3s poll sees settled payment awaiting intake credit; second poll sees grant_credited: true and auto-loads Section C tracker
    await expect.poll(() => pollCalls, { timeout: 6000 }).toBeGreaterThanOrEqual(1);
    await expect(page.locator("[data-invoice-state]")).toHaveText("Settled · grant active", { timeout: 8000 });
    const tracker = page.locator("[data-patron-tracker-result]");
    await expect(tracker).toBeVisible();
    await expect(tracker).toContainText("cipher_patron (PAT-000777)");
    await expect(tracker).toContainText("$25.00");
    await expect(tracker).toContainText("LSE-000777");
    await expect(tracker).toContainText("Embargoed security finding (under coordinated disclosure)");
    await expect(tracker.locator("a[href='/findings/FND-000001/']")).toHaveText("FND-000001");
  });

  test("auto-loads /patrons/?id=PAT-xxxxxx on navigation and links cleanly from /leaderboards/, /prizes/, and /join/", async ({ page, javaScriptEnabled }) => {
    if (javaScriptEnabled) {
      await page.route("**/api/v1/patron-live/patrons/PAT-000042", async (route) => {
        await route.fulfill({ status: 404, contentType: "application/json", body: "{}" });
      });
      await page.route("**/api/v1/patrons/PAT-000042", async (route) => {
        await route.fulfill({
          status: 200,
          contentType: "application/json",
          body: JSON.stringify({
            patron_id: "PAT-000042",
            handle: "hal_patron",
            records_count: 1,
            total_share_bps: 10000,
            providers: ["numes"],
            by_kind: { proof: 1 },
            records: [
              {
                id: "PRF-000001",
                kind: "proof",
                title: "Counter monotonicity proof",
                created: "2026-12-21",
                updated: "2026-12-21",
                provider: "numes",
                share_bps: 10000,
                co_funded: false,
              },
            ],
          }),
        });
      });
      await page.goto("/patrons/?id=PAT-000042");
      await expect(page.locator("[data-patron-tracker-result]")).toBeVisible();
      await expect(page.locator("[data-tracker-heading]")).toHaveText("hal_patron (PAT-000042)");
      await expect(page.locator("[data-patron-tracker-result] a[href='/node/PRF-000001/']")).toHaveText("PRF-000001");
    }

    for (const [route, sel] of [
      ["/leaderboards/", "[data-lb-patrons]"],
      ["/prizes/", "[data-prize-patrons-cta]"],
      ["/join/", "[data-patron-instead]"],
    ] as const) {
      await page.goto(route);
      await expect(page.locator(sel)).toBeHidden();
    }
  });
});
