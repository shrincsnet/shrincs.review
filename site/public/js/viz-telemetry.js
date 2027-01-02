// /viz/api/live/ and /viz/mcp/live/: each dot is one call from the API's own list of recent calls (/api/v1/telemetry/live).
(() => {
  const V = window.shrincsViz;
  if (!V || !["api", "mcp"].includes(V.root.dataset.viz)) return;
  const { $, el, set, fill, tag, num, time, chart, bars, gauge, colour } = V;
  const view = V.root.dataset.viz;
  const POLL_MS = 2000;
  const LANES = view === "api" ? 16 : 14;
  const body = $('[data-vz-body="lanes"]');
  const lanes = new Map();
  let sorted = -Infinity, began = 0, dots = [], lastAt = 0, live = null, ops = null, known = false;
  const key = (c) => `${c.method} ${c.name}`;
  const label = (c) => (c.name === "internal" ? "operators and own services" : c.name === "no-route" ? "address that does not exist" : view === "api" ? `${c.method} ${c.name.replace("/api/v1/", "")}` : c.name);

  function takeLanes(rows) {
    const want = rows.slice(0, LANES);
    const keys = new Set(want.map(key));
    for (const k of lanes.keys()) if (!keys.has(k)) lanes.delete(k);
    for (const r of want) {
      let l = lanes.get(key(r));
      if (!l) {
        const row = el("tr"), th = el("th", "", label(r)), track = el("td", "vz-track");
        th.scope = "row";
        const cells = [el("td", "num"), el("td", "num"), el("td", "num vz-opt"), el("td", "num vz-opt")];
        row.append(th, track, ...cells);
        lanes.set(key(r), (l = { row, track, cells }));
      }
      [num(r.count), time(r.avg_ms), time(r.p95_ms), num(r.errors)].forEach((t, i) => { if (l.cells[i].textContent !== t) { l.cells[i].textContent = t; stage.dirty(); } });
      l.cells[3].classList.toggle("is-bad", r.errors > 0);
    }
    // The busiest first, but made again only every 10 seconds, so that two routes of the same size do not change places all the time.
    const now = performance.now(), place = new Map([...body.children].map((row, i) => [row, i])), again = now - sorted > 10_000;
    if (again) sorted = now;
    const order = want.map((r) => lanes.get(key(r)).row);
    if (!again) order.sort((a, b) => (place.get(a) ?? 1e3) - (place.get(b) ?? 1e3));
    if (V.arrange(body, order)) stage.dirty();
  }

  function takeCalls(recent) {
    const fresh = recent.map((c) => ({ ...c, t: Date.parse(c.at) })).filter((c) => c.t > lastAt).sort((a, b) => a.t - b.t);
    if (!fresh.length) return;
    const first = fresh[0].t;
    for (const c of fresh) {
      // A 1 ms call crosses in 0.7 s, a 10 s call in about 6 s.
      dots.push({ key: key(c), ok: c.ok, ms: c.ms, wait: Math.min(POLL_MS / 1000, (c.t - first) / 1000), x: 0, d: 0.7 + Math.log10(1 + c.ms) * 1.35, y: Math.random() * 10 - 5 });
    }
    lastAt = fresh[fresh.length - 1].t;
    dots = V.reduced.matches ? [] : dots.slice(-400);
    stage.wake();
  }

  /** lane -> where its track is, measured after a change of the page and not for each frame */
  const at = new Map();
  let tracks = new Path2D(), slid = false;
  function layout() {
    const box = $("[data-vz-lanes]"), base = box.getBoundingClientRect();
    // A row's offset is against the table and does not change while the row slides or comes in.
    const top = body.parentElement.getBoundingClientRect().top - base.top;
    at.clear();
    for (const [k, l] of lanes) {
      const b = l.track.getBoundingClientRect(), p = { x: b.left - base.left + box.scrollLeft + 14, w: b.width - 28, y: top + l.row.offsetTop + l.row.offsetHeight / 2 };
      at.set(k, { ...p, y0: p.y, row: l.row });
    }
    trace();
  }
  /** The tracks, with the slide that each row is in. */
  function trace() {
    tracks = new Path2D();
    for (const p of at.values()) { p.y = p.y0 + V.shift(p.row).y; tracks.moveTo(p.x, p.y); tracks.lineTo(p.x + p.w, p.y); }
  }
  /** The fading tail of a dot, drawn once for each colour. */
  const TAIL = 46, tails = new Map();
  function tail(c) {
    let t = tails.get(c);
    if (!t) {
      t = Object.assign(document.createElement("canvas"), { width: TAIL * 2, height: 5 });
      const x = t.getContext("2d"), g = x.createLinearGradient(0, 0, TAIL * 2, 0);
      g.addColorStop(0, "transparent"); g.addColorStop(1, c);
      x.fillStyle = g; x.fillRect(0, 0, TAIL * 2, 5);
      tails.set(c, t);
    }
    return t;
  }

  const stage = V.stage($("[data-vz-lines]"), layout, (ctx, dt, now) => {
    const slides = V.sliding();
    if (slides || slid) trace();
    slid = slides;
    ctx.strokeStyle = colour("line-strong");
    ctx.lineWidth = 1;
    ctx.stroke(tracks);
    let glows = false;
    for (const [k, l] of lanes) {
      const p = at.get(k), glow = l.glow || 0;
      if (!p) continue;
      l.glow = Math.max(0, glow - dt * 1.4);
      glows ||= glow > 0;
      ctx.fillStyle = colour(l.bad ? "bad" : "good");
      ctx.globalAlpha = 0.35 + glow * 0.65;
      ctx.beginPath(); ctx.arc(p.x + p.w, p.y, 4 + glow * 5, 0, 7); ctx.fill();
      ctx.globalAlpha = 1;
    }
    const labelled = new Map();
    for (const d of dots) {
      if (d.wait > 0) { d.wait -= dt; continue; }
      d.x += dt / d.d;
      const p = at.get(d.key);
      if (!p) continue;
      const x = p.x + Math.min(1, d.x) * p.w, y = p.y + d.y * Math.sin(Math.min(1, d.x) * Math.PI);
      const c = colour(!d.ok ? "bad" : d.ms > 2000 ? "accent" : "good");
      const long = Math.min(TAIL, x - p.x);
      if (long > 0) ctx.drawImage(tail(c), (TAIL - long) * 2, 0, long * 2, 5, x - long, y - 1.25, long, 2.5);
      ctx.fillStyle = c;
      ctx.beginPath(); ctx.arc(x, y, 3.6 + Math.sin(now * 8 + d.y) * 0.5, 0, 7); ctx.fill();
      if (d.ms > 1000 && d.x < 0.9 && !(labelled.get(d.key) || []).some((o) => Math.abs(o - x) < 76)) {
        labelled.set(d.key, [...(labelled.get(d.key) || []), x]);
        ctx.font = "13px 'IBM Plex Mono', monospace"; ctx.fillStyle = colour("muted");
        ctx.fillText(time(d.ms), x + 9, y + 4);
      }
      if (d.x >= 1) { const l = lanes.get(d.key); if (l) { l.glow = 1; l.bad = !d.ok; } }
    }
    dots = dots.filter((d) => d.x < 1);
    return slides || glows || dots.length > 0 || [...lanes.values()].some((l) => l.glow);
  });

  function takeTelemetry(t) {
    const d = t[view];
    if (!d) throw new Error("no telemetry");
    known = true;
    const five = d.windows["5m"], hour = d.windows["1h"];
    const lastMinute = d.series.slice(-7, -1).reduce((n, p) => n + p.count, 0);
    set("rate", num(lastMinute));
    set("count1h", num(hour.total.count));
    set("avg", time(five.total.avg_ms));
    set("p95", time(five.total.p95_ms));
    set("max", time(five.total.max_ms));
    set("refused", num(five.total.refused));
    set("errors", num(five.total.errors), five.total.errors > 0);
    takeLanes(five.by_name.length ? five.by_name : hour.by_name.map((r) => ({ ...r, count: 0 })));
    takeCalls(d.recent);
    const axis = el("p", "vz-axis");
    axis.append(el("span", "", "10 minutes ago"), el("span", "", `most in 10 seconds: ${num(Math.max(...d.series.map((p) => p.count)))}`), el("span", "", "now"));
    const box = el("div", "vz-pulse");
    box.append(chart(d.series.map((p) => ({ n: p.count, bad: p.errors })), d.series.map((p) => p.avg_ms), "Calls in each 10 seconds of the last 10 minutes, with their average time", true), axis);
    fill("pulse", box);
    const start = Date.parse(d.series[0]?.at);
    if (began) V.slideChart($('[data-vz-body="pulse"] .vz-chart'), Math.round((start - began) / 10_000), d.series.length);
    began = start;
    const slow = [...five.by_name].filter((r) => r.count > 1).sort((a, b) => b.avg_ms - a.avg_ms).slice(0, 8);
    fill("slow", slow.length ? bars(slow.map((r) => ({ label: label(r), value: r.avg_ms, text: `${time(r.avg_ms)} × ${num(r.count)}`, bad: r.avg_ms > 2000 }))) : el("p", "vz-line", "No calls in the last 5 minutes."));
  }

  /** Until the API has the telemetry route: what the status document says about writes. Averages over 5 minutes, no dots. */
  function fallback() {
    if (known) return;
    const holds = live?.service?.writer?.holds_5m;
    set("lanes-note", view === "api" ? "Showing writes only. Every route and every call appears when the next API release is installed." : "Tool calls and their times appear when the next API release is installed.");
    fill("pulse", el("p", "vz-line vz-pulse", "The pulse starts when the next API release is installed."));
    if (view === "mcp") fill("slow", el("p", "vz-line", "Tool times start with the next API release."));
    if (view === "api" && holds) {
      const rows = holds.filter((h) => h.label.startsWith("http:")).map((h) => { const [method, name] = h.label.slice(5).split(" "); return { method, name, count: h.count, avg_ms: h.total_ms / Math.max(1, h.count), p95_ms: NaN, errors: NaN }; });
      takeLanes(rows);
      fill("slow", bars([...rows].sort((a, b) => b.avg_ms - a.avg_ms).slice(0, 8).map((r) => ({ label: label(r), value: r.avg_ms, text: `${time(r.avg_ms)} × ${num(r.count)}` }))));
    }
  }

  function renderService() {
    const s = live?.service;
    if (s) {
      const name = view === "api" ? "task-api" : "mcp";
      const state = s.components?.find((c) => c.name === name)?.state || "unknown";
      tag("service", state, state === "ok" ? "good" : "bad");
      const m = s.memory_detail, cpu = ops?.load?.cpu?.at(-1), row = el("div", "vz-gauges");
      const mem = m?.cgroup?.max_mb ? (m.rss_mb / m.cgroup.max_mb) * 100 : NaN;
      row.append(gauge(s.writer?.busy_pct_1m, "Database writer", "busy, last minute", s.writer?.busy_pct_1m > 80), gauge(mem, "Memory", m?.cgroup ? `${(m.rss_mb / 1024).toFixed(1)} of ${Math.round(m.cgroup.max_mb / 1024)} GB` : "not reported", mem > 85));
      if (Number.isFinite(cpu)) row.append(gauge(cpu, "Host CPU", "alarm at 85%", cpu > 85));
      fill("service", row, el("p", "vz-line", `Up ${V.ago(s.uptime_seconds * 1000)} · release ${s.release}${V.age(live) > 60_000 ? ` · seen ${V.ago(V.age(live))} ago` : ""}`));
    }
    if (s && view === "api") {
      const wait = (s.writer?.waits_5m || []).map((x) => ({ label: x.label, value: x.total_ms / Math.max(1, x.count), text: `${time(x.total_ms / Math.max(1, x.count))} / ${time(x.max_ms)}`, bad: x.max_ms > 5000 }));
      const no = (s.write_refusals?.["1h"] || []).map((x) => ({ label: x.class ? `${x.class}: ${x.reason}` : x.reason, value: x.count, bad: true }));
      const refused = no.reduce((n, x) => n + x.value, 0), oom = s.memory_detail?.cgroup?.events?.oom_kill || 0, age = s.content_sync?.age_seconds;
      tag("limits", refused ? `${num(refused)} refused in 1h` : "none refused", refused ? "bad" : "good");
      fill("limits", ...(wait.length ? [el("h3", "vz-subhead", "Wait for the database: average / longest"), bars(wait)] : []), ...(no.length ? [el("h3", "vz-subhead", "Writes refused in the last hour"), bars(no)] : []),
        el("p", `vz-line${oom ? " is-bad" : ""}`, `Main was last read ${V.ago(age * 1000)} ago. Stopped for lack of memory: ${num(oom)} times.`),
        ...(s.pauses || []).map((p) => el("p", "vz-line", `Paused: ${p.scope}`)));
    }
    if (V.isLocal && ops) {
      if (view === "api") {
        const l = ops.load;
        fill("ops", ...(l ? [chart((l.requests || []).map((n) => ({ n })), null, "Requests in each 5 minutes"), el("p", "vz-line", `${num(l.requests?.at(-1))} requests in 5 minutes · ${Number(l.errors?.at(-1) ?? NaN).toFixed(2)}% server errors · ${time(l.latency?.at(-1))} origin latency`)] : [el("p", "vz-line", ops.errors?.load || "Waiting for the cockpit feed.")]));
      } else {
        const p = ops.mcp_probe || [];
        fill("ops", chart([...Array(Math.max(0, 60 - p.length)).fill({ n: 0 }), ...p.slice(-60).map((c) => ({ n: c.ms, bad: c.ok ? 0 : c.ms }))], null, "Time of a test call, each minute"), el("p", "vz-line", p.length ? `Last ping ${p.at(-1).ok ? `answered in ${time(p.at(-1).ms)}` : "failed"}` : "Waiting for the first ping."));
      }
    }
  }

  let missing = false, again = 0;
  V.poll(POLL_MS, async () => {
    // Before the release that has the route, ask once a minute.
    if (missing && performance.now() < again) return;
    try {
      takeTelemetry(await V.getJson("/api/v1/telemetry/live", 8000));
      missing = false;
      V.connection(true, "Live");
    } catch (e) {
      missing = e.status === 404;
      again = performance.now() + 60_000;
      if (missing) return fallback();
      V.connection(false, "No answer, trying again");
      throw e;
    }
  });
  V.poll(10_000, async () => {
    live = await V.getJson("/api/v1/status/live", 40_000);
    if (missing) V.connection(true, view === "api" ? "Live, writes only" : "Service state only, for now");
    renderService(); fallback();
  });
  if (V.isLocal) V.poll(20_000, async () => { ops = await V.getJson("/ops.json"); renderService(); });
})();
