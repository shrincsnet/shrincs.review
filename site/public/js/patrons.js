// Client-side progressive enhancement for /patrons/ (ADR 5101):
// 1. Self-contained, zero-dependency ISO/IEC 18004 QR Code SVG data-URI encoder (Versions 1..20, ECC Level L,
//    Alphanumeric + Byte modes) — zero external requests, zero inline style="..." attributes, strict CSP compliant.
// 2. Live 3-provider status hydration via GET /api/v1/patron-live/providers (graceful standby pre-cutover).
// 3. Self-serve Bitcoin & Lightning sponsorship checkout via POST /api/v1/patron-checkout/invoices + 3s settlement polling.
// 4. Parallel live + corpus Patron receipt & hunt tracker (/patrons/?id=PAT-xxxxxx).
// 5. Live scoreboard refresh via GET /api/v1/patrons.
(function () {
  "use strict";

  var PATRON_ID_RE = /^PAT-\d{6,}$/;
  var HANDLE_RE = /^[A-Za-z0-9_.\-@ ]{1,64}$/;
  var NPUB_RE = /^npub1[02-9ac-hj-np-z]{58}$/;
  var ALNUM_CHARS = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:";

  // ISO/IEC 18004 Table 9: ECC Level L error-correction codewords per block and block count for Versions 1..20.
  var EC_CODEWORDS_PER_BLOCK_L = [0, 7, 10, 15, 20, 26, 18, 20, 24, 30, 18, 20, 24, 26, 30, 22, 24, 28, 30, 28, 28];
  var NUM_EC_BLOCKS_L = [0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 4, 4, 4, 4, 4, 6, 6, 6, 6, 7, 8];

  // ---- Pure-JS ISO/IEC 18004 QR Code Encoder -----------------------------------------------------------------------

  function gfMul(x, y) {
    var z = 0;
    for (var i = 7; i >= 0; i--) {
      z = (z << 1) ^ ((z >>> 7) * 0x11d);
      z ^= ((y >>> i) & 1) * x;
    }
    return z;
  }

  function rsDivisor(degree) {
    var result = [];
    for (var i = 0; i < degree - 1; i++) result.push(0);
    result.push(1);
    var root = 1;
    for (var d = 0; d < degree; d++) {
      for (var j = 0; j < result.length; j++) {
        result[j] = gfMul(result[j], root);
        if (j + 1 < result.length) result[j] ^= result[j + 1];
      }
      root = gfMul(root, 0x02);
    }
    return result;
  }

  function rsRemainder(data, divisor) {
    var result = [];
    for (var i = 0; i < divisor.length; i++) result.push(0);
    for (var k = 0; k < data.length; k++) {
      var factor = data[k] ^ result.shift();
      result.push(0);
      for (var j = 0; j < divisor.length; j++) {
        result[j] ^= gfMul(divisor[j], factor);
      }
    }
    return result;
  }

  function getAlignmentCoords(ver) {
    if (ver === 1) return [];
    var numAlign = Math.floor(ver / 7) + 2;
    var step = Math.ceil((ver * 4 + 4) / (numAlign * 2 - 2)) * 2;
    var result = [6];
    for (var pos = ver * 4 + 10; result.length < numAlign; pos -= step) {
      result.splice(1, 0, pos);
    }
    return result;
  }

  function numRawDataModules(ver) {
    var size = ver * 4 + 17;
    var result = size * size;
    result -= 8 * 8 * 3; // 3 finder patterns + separators
    result -= 15 * 2 + 1; // format info + dark module
    result -= (size - 16) * 2; // timing patterns
    if (ver >= 2) {
      var numAlign = Math.floor(ver / 7) + 2;
      result -= (numAlign * numAlign - 3) * 25;
      result += (numAlign - 2) * 2 * 5; // timing overlap with alignment patterns
    }
    if (ver >= 7) result -= 6 * 3 * 2; // version info
    return result;
  }

  function numDataCodewordsL(ver) {
    return Math.floor(numRawDataModules(ver) / 8) - EC_CODEWORDS_PER_BLOCK_L[ver] * NUM_EC_BLOCKS_L[ver];
  }

  function isAlphanumericText(s) {
    for (var i = 0; i < s.length; i++) {
      if (ALNUM_CHARS.indexOf(s.charAt(i)) === -1) return false;
    }
    return s.length > 0;
  }

  function utf8Bytes(str) {
    if (typeof TextEncoder !== "undefined") {
      return Array.from(new TextEncoder().encode(str));
    }
    var out = [];
    for (var i = 0; i < str.length; i++) {
      var c = str.charCodeAt(i);
      if (c < 0x80) out.push(c);
      else if (c < 0x800) out.push(0xc0 | (c >> 6), 0x80 | (c & 0x3f));
      else out.push(0xe0 | (c >> 12), 0x80 | ((c >> 6) & 0x3f), 0x80 | (c & 0x3f));
    }
    return out;
  }

  function appendBits(val, len, bb) {
    for (var i = len - 1; i >= 0; i--) bb.push((val >>> i) & 1);
  }

  function getBit(x, i) {
    return ((x >>> i) & 1) !== 0;
  }

  function encodeQrMatrix(rawText) {
    var text = String(rawText || "");
    if (!text) return null;
    // BOLT11 Lightning invoices are bech32 case-insensitive; uppercasing standalone BOLT11 unlocks compact QR Alphanumeric mode.
    if (/^(lnbc|lntb|lnbcrt)[0-9a-z]+$/i.test(text)) {
      text = text.toUpperCase();
    }
    var alnum = isAlphanumericText(text);
    var bytes = alnum ? null : utf8Bytes(text);
    var count = alnum ? text.length : bytes.length;

    var ver = 0;
    for (var v = 1; v <= 20; v++) {
      var capBits = numDataCodewordsL(v) * 8;
      var ccBits = alnum ? (v <= 9 ? 9 : 11) : (v <= 9 ? 8 : 16);
      var payloadBits = alnum ? Math.floor(count / 2) * 11 + (count % 2) * 6 : count * 8;
      if (4 + ccBits + payloadBits <= capBits) {
        ver = v;
        break;
      }
    }
    if (ver === 0) return null;

    var bb = [];
    var countBits = alnum ? (ver <= 9 ? 9 : 11) : (ver <= 9 ? 8 : 16);
    appendBits(alnum ? 0x2 : 0x4, 4, bb);
    appendBits(count, countBits, bb);
    if (alnum) {
      var idx = 0;
      while (idx + 1 < text.length) {
        var pairVal = ALNUM_CHARS.indexOf(text.charAt(idx)) * 45 + ALNUM_CHARS.indexOf(text.charAt(idx + 1));
        appendBits(pairVal, 11, bb);
        idx += 2;
      }
      if (idx < text.length) appendBits(ALNUM_CHARS.indexOf(text.charAt(idx)), 6, bb);
    } else {
      for (var bi = 0; bi < bytes.length; bi++) appendBits(bytes[bi], 8, bb);
    }

    var dataCapacityBits = numDataCodewordsL(ver) * 8;
    appendBits(0, Math.min(4, dataCapacityBits - bb.length), bb);
    appendBits(0, (8 - (bb.length % 8)) % 8, bb);
    for (var padByte = 0xec; bb.length < dataCapacityBits; padByte ^= 0xec ^ 0x11) {
      appendBits(padByte, 8, bb);
    }

    var dataCodewords = [];
    for (var bitIdx = 0; bitIdx < bb.length; bitIdx += 8) {
      var bVal = 0;
      for (var sub = 0; sub < 8; sub++) bVal = (bVal << 1) | bb[bitIdx + sub];
      dataCodewords.push(bVal);
    }

    // Split into RS blocks, append ECC, and interleave (ISO/IEC 18004 §8.5–8.6).
    var numBlocks = NUM_EC_BLOCKS_L[ver];
    var blockEcLen = EC_CODEWORDS_PER_BLOCK_L[ver];
    var rawCodewords = Math.floor(numRawDataModules(ver) / 8);
    var numShortBlocks = numBlocks - (rawCodewords % numBlocks);
    var shortBlockLen = Math.floor(rawCodewords / numBlocks);
    var rsDiv = rsDivisor(blockEcLen);
    var blocks = [];
    var kPos = 0;
    for (var blk = 0; blk < numBlocks; blk++) {
      var datLen = shortBlockLen - blockEcLen + (blk < numShortBlocks ? 0 : 1);
      var dat = dataCodewords.slice(kPos, kPos + datLen);
      kPos += datLen;
      var ecc = rsRemainder(dat, rsDiv);
      if (blk < numShortBlocks) dat.push(null);
      blocks.push(dat.concat(ecc));
    }
    var allCodewords = [];
    for (var col = 0; col < blocks[0].length; col++) {
      for (var rowBlk = 0; rowBlk < blocks.length; rowBlk++) {
        if (blocks[rowBlk][col] !== null) allCodewords.push(blocks[rowBlk][col]);
      }
    }

    // Construct size x size module matrix and function-module mask.
    var size = ver * 4 + 17;
    var modules = [];
    var isFunction = [];
    for (var y = 0; y < size; y++) {
      var mRow = [];
      var fRow = [];
      for (var x = 0; x < size; x++) {
        mRow.push(false);
        fRow.push(false);
      }
      modules.push(mRow);
      isFunction.push(fRow);
    }

    function setFunc(x, y, dark) {
      modules[y][x] = dark;
      isFunction[y][x] = true;
    }

    function drawFinder(cx, cy) {
      for (var dy = -4; dy <= 4; dy++) {
        for (var dx = -4; dx <= 4; dx++) {
          var xx = cx + dx;
          var yy = cy + dy;
          if (xx >= 0 && xx < size && yy >= 0 && yy < size) {
            var dist = Math.max(Math.abs(dx), Math.abs(dy));
            setFunc(xx, yy, dist !== 2 && dist !== 4);
          }
        }
      }
    }

    function drawAlignment(cx, cy) {
      for (var dy = -2; dy <= 2; dy++) {
        for (var dx = -2; dx <= 2; dx++) {
          setFunc(cx + dx, cy + dy, Math.max(Math.abs(dx), Math.abs(dy)) !== 1);
        }
      }
    }

    // Timing patterns
    for (var ti = 0; ti < size; ti++) {
      setFunc(6, ti, ti % 2 === 0);
      setFunc(ti, 6, ti % 2 === 0);
    }
    // Finder patterns
    drawFinder(3, 3);
    drawFinder(size - 4, 3);
    drawFinder(3, size - 4);
    // Alignment patterns
    var align = getAlignmentCoords(ver);
    for (var ai = 0; ai < align.length; ai++) {
      for (var aj = 0; aj < align.length; aj++) {
        var skipCorner =
          (ai === 0 && aj === 0) ||
          (ai === 0 && aj === align.length - 1) ||
          (ai === align.length - 1 && aj === 0);
        if (!skipCorner) drawAlignment(align[ai], align[aj]);
      }
    }

    function drawFormatBits(mask) {
      // ECC Level L format indicator = 01 (1).
      var data = (1 << 3) | mask;
      var rem = data;
      for (var i = 0; i < 10; i++) rem = (rem << 1) ^ ((rem >>> 9) * 0x537);
      var bits = ((data << 10) | rem) ^ 0x5412;
      for (var b0 = 0; b0 <= 5; b0++) setFunc(8, b0, getBit(bits, b0));
      setFunc(8, 7, getBit(bits, 6));
      setFunc(8, 8, getBit(bits, 7));
      setFunc(7, 8, getBit(bits, 8));
      for (var b1 = 9; b1 < 15; b1++) setFunc(14 - b1, 8, getBit(bits, b1));
      for (var b2 = 0; b2 < 8; b2++) setFunc(size - 1 - b2, 8, getBit(bits, b2));
      for (var b3 = 8; b3 < 15; b3++) setFunc(8, size - 15 + b3, getBit(bits, b3));
      setFunc(8, size - 8, true); // Fixed dark module
    }

    drawFormatBits(0);
    if (ver >= 7) {
      var vRem = ver;
      for (var vi = 0; vi < 12; vi++) vRem = (vRem << 1) ^ ((vRem >>> 11) * 0x1f25);
      var vBits = (ver << 12) | vRem;
      for (var vb = 0; vb < 18; vb++) {
        var dark = getBit(vBits, vb);
        var va = size - 11 + (vb % 3);
        var vc = Math.floor(vb / 3);
        setFunc(va, vc, dark);
        setFunc(vc, va, dark);
      }
    }

    // Zigzag codeword placement
    var cwBitIdx = 0;
    var totalBits = allCodewords.length * 8;
    for (var right = size - 1; right >= 1; right -= 2) {
      if (right === 6) right = 5;
      for (var vert = 0; vert < size; vert++) {
        for (var lr = 0; lr < 2; lr++) {
          var px = right - lr;
          var upward = ((right + 1) & 2) === 0;
          var py = upward ? size - 1 - vert : vert;
          if (!isFunction[py][px] && cwBitIdx < totalBits) {
            modules[py][px] = getBit(allCodewords[cwBitIdx >>> 3], 7 - (cwBitIdx & 7));
            cwBitIdx++;
          }
        }
      }
    }

    function applyMask(mask) {
      for (var my = 0; my < size; my++) {
        for (var mx = 0; mx < size; mx++) {
          if (isFunction[my][mx]) continue;
          var invert = false;
          if (mask === 0) invert = (mx + my) % 2 === 0;
          else if (mask === 1) invert = my % 2 === 0;
          else if (mask === 2) invert = mx % 3 === 0;
          else if (mask === 3) invert = (mx + my) % 3 === 0;
          else if (mask === 4) invert = (Math.floor(mx / 3) + Math.floor(my / 2)) % 2 === 0;
          else if (mask === 5) invert = ((mx * my) % 2) + ((mx * my) % 3) === 0;
          else if (mask === 6) invert = (((mx * my) % 2) + ((mx * my) % 3)) % 2 === 0;
          else if (mask === 7) invert = (((mx + my) % 2) + ((mx * my) % 3)) % 2 === 0;
          if (invert) modules[my][mx] = !modules[my][mx];
        }
      }
    }

    function penaltyScore() {
      var score = 0;
      for (var y0 = 0; y0 < size; y0++) {
        var runColor = modules[y0][0];
        var runLen = 1;
        for (var x0 = 1; x0 < size; x0++) {
          if (modules[y0][x0] === runColor) {
            runLen++;
            if (runLen === 5) score += 3;
            else if (runLen > 5) score += 1;
          } else {
            runColor = modules[y0][x0];
            runLen = 1;
          }
        }
      }
      for (var x1 = 0; x1 < size; x1++) {
        var cColor = modules[0][x1];
        var cLen = 1;
        for (var y1 = 1; y1 < size; y1++) {
          if (modules[y1][x1] === cColor) {
            cLen++;
            if (cLen === 5) score += 3;
            else if (cLen > 5) score += 1;
          } else {
            cColor = modules[y1][x1];
            cLen = 1;
          }
        }
      }
      for (var y2 = 0; y2 < size - 1; y2++) {
        for (var x2 = 0; x2 < size - 1; x2++) {
          var c = modules[y2][x2];
          if (c === modules[y2][x2 + 1] && c === modules[y2 + 1][x2] && c === modules[y2 + 1][x2 + 1]) {
            score += 3;
          }
        }
      }
      return score;
    }

    var bestMask = 0;
    var minPenalty = Infinity;
    for (var m = 0; m < 8; m++) {
      applyMask(m);
      drawFormatBits(m);
      var pen = penaltyScore();
      if (pen < minPenalty) {
        minPenalty = pen;
        bestMask = m;
      }
      applyMask(m); // restore
    }
    applyMask(bestMask);
    drawFormatBits(bestMask);
    return { version: ver, size: size, modules: modules };
  }

  function qrSvgDataUri(text) {
    var qr = encodeQrMatrix(text);
    if (!qr) return null;
    var quiet = 4;
    var dim = qr.size + quiet * 2;
    var parts = [];
    for (var y = 0; y < qr.size; y++) {
      for (var x = 0; x < qr.size; x++) {
        if (qr.modules[y][x]) {
          parts.push("M" + (x + quiet) + "," + (y + quiet) + "h1v1h-1z");
        }
      }
    }
    var svg =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ' +
      dim +
      " " +
      dim +
      '" shape-rendering="crispEdges">' +
      '<rect width="100%" height="100%" fill="#ffffff"/>' +
      '<path d="' +
      parts.join("") +
      '" fill="#000000"/></svg>';
    return "data:image/svg+xml;charset=utf-8," + encodeURIComponent(svg);
  }

  function resolveInvoicePollTransition(stateRaw, data) {
    var s = String((data && (data.status || data.state)) || stateRaw || "pending").toLowerCase();
    if (s === "settled" || s === "paid" || s === "confirmed" || s === "completed") {
      if (data && data.grant_credited === true) {
        return {
          phase: "credited",
          badgeState: "settled",
          badgeText: "Settled · grant active",
        };
      }
      if (data && data.quarantined === true) {
        return {
          phase: "quarantined",
          badgeState: "standby",
          badgeText: "Settled · queued for review",
        };
      }
      return {
        phase: "settling_grant",
        badgeState: "pending",
        badgeText: "Payment settled · confirming grant…",
      };
    }
    if (s === "expired" || s === "invalid" || s === "failed") {
      return {
        phase: "expired",
        badgeState: "expired",
        badgeText: "Invoice " + s,
      };
    }
    return {
      phase: "pending",
      badgeState: "pending",
      badgeText: s === "confirming" || s === "processing" ? "Confirming payment…" : "Awaiting payment",
    };
  }

  // Expose pure QR encoder and invoice receipt transition logic on globalThis for unit tests.
  globalThis.ShrincsPatronsQr = {
    encodeQrMatrix: encodeQrMatrix,
    qrSvgDataUri: qrSvgDataUri,
    resolveInvoicePollTransition: resolveInvoicePollTransition,
  };

  if (typeof document === "undefined") return;
  var root = document.querySelector("[data-patrons-page]");
  if (!root) return;

  // ---- Shared DOM & formatting helpers ------------------------------------------------------------------------------

  function el(tag, className, text) {
    var node = document.createElement(tag);
    if (className) node.className = className;
    if (text !== undefined && text !== null) node.textContent = String(text);
    return node;
  }

  function providerTrustLabel(provider) {
    if (provider === "numes") return "Numes.ai (Multi-Lab Frontier)";
    if (provider === "maple") return "Maple AI (AWS Nitro Enclave TEE)";
    if (provider === "mesh-llm") return "Mesh-LLM (P2P Lightning + Skippy Receipts)";
    return String(provider || "unknown");
  }

  function formatSharePct(bps) {
    var n = Math.trunc(Number(bps) || 0);
    if (n % 100 === 0) return n / 100 + "%";
    if (n % 10 === 0) return Math.trunc(n / 100) + "." + Math.trunc((n % 100) / 10) + "%";
    var rem = String(Math.abs(n % 100));
    return Math.trunc(n / 100) + "." + (rem.length < 2 ? "0" + rem : rem) + "%";
  }

  function formatShareEq(bps) {
    return ((Number(bps) || 0) / 10000).toFixed(2);
  }

  function formatUsdFromMicrosOrNumber(val, isMicros) {
    if (val === undefined || val === null || val === "") return null;
    var num = Number(val);
    if (!Number.isFinite(num)) return null;
    var dollars = isMicros ? num / 1000000 : num;
    return "$" + dollars.toFixed(2);
  }

  function recordHref(id, kind) {
    if (!id || id === "REDACTED" || !/^[A-Z]+-[A-Za-z0-9-]+$/.test(id)) return null;
    if (kind === "finding") return "/findings/" + encodeURIComponent(id) + "/";
    if (kind === "lead") return "/leads/" + encodeURIComponent(id) + "/";
    return "/node/" + encodeURIComponent(id) + "/";
  }

  function bindCopyButtons(scope) {
    var btns = scope.querySelectorAll("button[data-pat-copy]");
    Array.prototype.forEach.call(btns, function (btn) {
      if (btn._patCopyBound) return;
      btn._patCopyBound = true;
      btn.addEventListener("click", function () {
        var targetId = btn.getAttribute("data-pat-copy");
        var target = targetId ? document.getElementById(targetId) : null;
        var text = target && target.textContent ? target.textContent.trim() : "";
        if (!text) return;
        var orig = btn.getAttribute("data-orig-label") || btn.textContent;
        btn.setAttribute("data-orig-label", orig);
        if (navigator.clipboard && navigator.clipboard.writeText) {
          navigator.clipboard.writeText(text).then(
            function () {
              btn.textContent = "Copied";
              setTimeout(function () {
                btn.textContent = orig;
              }, 1800);
            },
            function () {
              btn.textContent = "Select text to copy";
            },
          );
        }
      });
    });
  }
  bindCopyButtons(root);

  // ---- Section A: Live 3-Provider Hydration -------------------------------------------------------------------------

  function hydrateProviders() {
    var summaryEl = root.querySelector("[data-providers-live-summary]");
    fetch("/api/v1/patron-live/providers", { headers: { Accept: "application/json" } })
      .then(function (res) {
        if (!res.ok) return null;
        return res.json();
      })
      .then(function (payload) {
        if (!payload || typeof payload !== "object") {
          if (summaryEl) summaryEl.textContent = "Corpus attribution active · live gateway activating at Checkpoint 3 cutover";
          return;
        }
        var rawList = Array.isArray(payload)
          ? payload
          : Array.isArray(payload.providers)
            ? payload.providers
            : payload.providers && typeof payload.providers === "object"
              ? Object.keys(payload.providers).map(function (k) {
                  return Object.assign({ id: k }, payload.providers[k]);
                })
              : [];
        var onlineCount = 0;
        rawList.forEach(function (item) {
          if (!item || typeof item !== "object") return;
          var slug = String(item.id || item.provider || "");
          if (slug !== "numes" && slug !== "maple" && slug !== "mesh-llm") return;
          var pill = root.querySelector('[data-provider-status="' + slug + '"]');
          var detail = root.querySelector('[data-provider-detail="' + slug + '"]');
          var healthy = item.healthy === true || item.status === "online" || item.status === "ok" || item.state === "online";
          var stateLabel =
            typeof item.status === "string"
              ? item.status
              : typeof item.state === "string"
                ? item.state
                : healthy
                  ? "Online"
                  : "Standby";
          if (healthy) onlineCount++;
          if (pill) {
            pill.setAttribute("data-state", healthy ? "online" : "standby");
            pill.textContent = stateLabel.charAt(0).toUpperCase() + stateLabel.slice(1);
          }
          if (detail) {
            var activeSlices = item.active_slices !== undefined ? item.active_slices : item.activeSlices;
            if (typeof activeSlices === "number") {
              detail.textContent = activeSlices + (activeSlices === 1 ? " active slice" : " active slices");
            }
          }
        });
        if (summaryEl) {
          summaryEl.textContent =
            rawList.length > 0
              ? onlineCount + " of " + rawList.length + " compute gateways online"
              : "Corpus attribution active";
        }
      })
      .catch(function () {
        if (summaryEl) summaryEl.textContent = "Corpus attribution active · live gateway standby";
      });
  }

  // ---- Section D: Live Scoreboard Refresh ---------------------------------------------------------------------------

  function renderScoreboard(payload) {
    if (!payload || typeof payload !== "object" || !Array.isArray(payload.patrons)) return;
    var totals = payload.totals || {};
    var byKind = totals.by_kind || {};
    var patronsCount = Number(totals.patrons_count) || payload.patrons.length;
    var recordsCount = Number(totals.sponsored_records_count) || 0;

    var setKpi = function (key, val) {
      var node = root.querySelector('[data-patron-kpi="' + key + '"]');
      if (node) node.textContent = String(val);
    };
    setKpi("patrons_count", patronsCount);
    setKpi("sponsored_records_count", recordsCount);
    setKpi("findings_leads", (Number(byKind.finding) || 0) + (Number(byKind.lead) || 0));
    setKpi("proofs", Number(byKind.proof) || 0);
    setKpi("holds_coverage", (Number(byKind.graveyard) || 0) + (Number(byKind.coverage) || 0));
    setKpi("vectors_adapters", (Number(byKind["test-vector-set"]) || 0) + (Number(byKind.adapter) || 0));

    var countEl = root.querySelector("[data-scoreboard-count]");
    if (countEl) {
      countEl.textContent =
        patronsCount +
        (patronsCount === 1 ? " Patron" : " Patrons") +
        " · " +
        recordsCount +
        (recordsCount === 1 ? " sponsored record" : " sponsored records");
    }

    var emptyEl = root.querySelector("[data-scoreboard-empty]");
    var wrapEl = root.querySelector("[data-scoreboard-table-wrap]");
    var tbody = root.querySelector("[data-scoreboard-tbody]");
    if (!tbody) return;

    if (payload.patrons.length === 0) {
      if (emptyEl) emptyEl.hidden = false;
      if (wrapEl) wrapEl.hidden = true;
      tbody.replaceChildren();
      return;
    }

    if (emptyEl) emptyEl.hidden = true;
    if (wrapEl) wrapEl.hidden = false;

    var rows = payload.patrons.map(function (p, idx) {
      var pid = String(p.patron_id || "");
      var tr = el("tr");
      tr.setAttribute("data-patron-row", pid);

      tr.appendChild(el("td", "num lb-rank", idx + 1));

      var patronTd = el("td");
      var link = el("a");
      link.href = "/patrons/?id=" + encodeURIComponent(pid);
      if (typeof p.handle === "string" && p.handle.trim().length > 0) {
        link.appendChild(el("strong", "verbatim", p.handle));
        link.appendChild(document.createTextNode(" "));
        link.appendChild(el("span", "mono muted", "(" + pid + ")"));
      } else {
        link.appendChild(el("span", "mono", pid));
      }
      patronTd.appendChild(link);
      tr.appendChild(patronTd);

      var pk = p.by_kind || {};
      tr.appendChild(el("td", "num mono", Number(p.records_count) || 0));
      tr.appendChild(el("td", "num mono", formatShareEq(p.total_share_bps)));
      tr.appendChild(el("td", "num mono", Number(pk.finding) || 0));
      tr.appendChild(el("td", "num mono", Number(pk.lead) || 0));
      tr.appendChild(el("td", "num mono", Number(pk.proof) || 0));
      tr.appendChild(el("td", "num mono", (Number(pk.graveyard) || 0) + (Number(pk.coverage) || 0)));
      tr.appendChild(el("td", "num mono", (Number(pk["test-vector-set"]) || 0) + (Number(pk.adapter) || 0)));

      var providers = Array.isArray(p.providers) ? p.providers.map(providerTrustLabel).join(", ") : "";
      tr.appendChild(el("td", "mono", providers));
      return tr;
    });
    tbody.replaceChildren.apply(tbody, rows);
  }

  function refreshScoreboard() {
    fetch("/api/v1/patrons", { headers: { Accept: "application/json" } })
      .then(function (res) {
        return res.ok ? res.json() : null;
      })
      .then(function (data) {
        if (data) renderScoreboard(data);
      })
      .catch(function () {});
  }

  // ---- Section C: Instant Live Receipt & Hunt Tracker ---------------------------------------------------------------

  var lookupForm = root.querySelector("[data-patron-lookup-form]");
  var lookupInput = root.querySelector("[data-patron-lookup-input]");
  var trackerStatus = root.querySelector("[data-tracker-status]");
  var trackerCard = root.querySelector("[data-patron-tracker-result]");
  var trackerHeading = root.querySelector("[data-tracker-heading]");
  var trackerSubtitle = root.querySelector("[data-tracker-subtitle]");
  var trackerBadge = root.querySelector("[data-tracker-badge]");
  var trackerLiveBody = root.querySelector("[data-tracker-live-body]");
  var trackerCorpusBody = root.querySelector("[data-tracker-corpus-body]");

  function setStatusMessage(target, text, tone) {
    if (!target) return;
    if (!text) {
      target.hidden = true;
      target.textContent = "";
      target.removeAttribute("data-tone");
      return;
    }
    target.textContent = text;
    if (tone) target.setAttribute("data-tone", tone);
    else target.removeAttribute("data-tone");
    target.hidden = false;
  }

  function renderKvRow(term, valText) {
    var row = el("div");
    row.appendChild(el("dt", "", term));
    row.appendChild(el("dd", "mono", valText));
    return row;
  }

  function renderLiveColumn(liveData, liveStatus) {
    if (!trackerLiveBody) return;
    trackerLiveBody.replaceChildren();
    if (!liveData) {
      var msg =
        liveStatus === 502 || liveStatus === 503
          ? "Live slice gateway is activating at Checkpoint 3 cutover. Merged corpus records remain available alongside."
          : "No active or queued live grant slices currently reported for this Patron ID.";
      trackerLiveBody.appendChild(el("p", "note", msg));
      return;
    }

    var dl = el("dl", "kv");
    var confirmedUsd =
      formatUsdFromMicrosOrNumber(liveData.confirmed_usd_micros, true) ||
      formatUsdFromMicrosOrNumber(liveData.original_usd_micros, true) ||
      formatUsdFromMicrosOrNumber(liveData.confirmed_usd, false);
    if (confirmedUsd) dl.appendChild(renderKvRow("Confirmed grants", confirmedUsd));

    var remainingUsd =
      formatUsdFromMicrosOrNumber(liveData.remaining_usd_micros, true) ||
      formatUsdFromMicrosOrNumber(liveData.queue_remaining_usd_micros, true) ||
      formatUsdFromMicrosOrNumber(liveData.remaining_usd, false);
    if (remainingUsd) dl.appendChild(renderKvRow("Remaining FIFO queue", remainingUsd));

    if (liveData.donated_sats !== undefined && liveData.donated_sats !== null) {
      dl.appendChild(renderKvRow("Donated sats", String(liveData.donated_sats) + " sats"));
    }
    if (liveData.clean_audits_count !== undefined) {
      dl.appendChild(renderKvRow("Clean zero-bug audits", String(liveData.clean_audits_count)));
    }
    var refundUsd =
      formatUsdFromMicrosOrNumber(liveData.refunded_usd_micros, true) ||
      formatUsdFromMicrosOrNumber(liveData.pro_rata_refund_usd, false);
    if (refundUsd) dl.appendChild(renderKvRow("Pro-rata unspent credits", refundUsd));
    if (dl.children.length > 0) trackerLiveBody.appendChild(dl);

    var slices = Array.isArray(liveData.active_slices)
      ? liveData.active_slices
      : Array.isArray(liveData.slices)
        ? liveData.slices
        : [];
    if (slices.length > 0) {
      var list = el("ul", "pat-record-list");
      slices.forEach(function (s) {
        if (!s || typeof s !== "object") return;
        var li = el("li");
        var label = String(s.lease_id || s.leaseId || s.task_id || s.taskId || s.slice_id || s.sliceId || "slice");
        var kind = String(s.task_kind || s.taskKind || "constructive");
        var prov = String(s.provider || "auto");
        var state = String(s.state || "active");
        li.appendChild(el("span", "mono", label));
        li.appendChild(document.createTextNode(" · " + kind + " · " + providerTrustLabel(prov) + " (" + state + ")"));
        list.appendChild(li);
      });
      trackerLiveBody.appendChild(list);
    } else if (dl.children.length === 0) {
      trackerLiveBody.appendChild(el("p", "note", "Grant registered in FIFO queue; awaiting next constructive slice dispatch."));
    }
  }

  function renderCorpusColumn(corpusData) {
    if (!trackerCorpusBody) return;
    trackerCorpusBody.replaceChildren();
    if (!corpusData) {
      trackerCorpusBody.appendChild(
        el(
          "p",
          "note",
          "No merged corpus deliverables yet. Active hunting slices take 30–90 minutes to complete verification and merge on main.",
        ),
      );
      return;
    }

    var dl = el("dl", "kv");
    dl.appendChild(renderKvRow("Sponsored records", String(corpusData.records_count || 0)));
    dl.appendChild(renderKvRow("Cumulative share", formatShareEq(corpusData.total_share_bps) + " eq (" + (corpusData.total_share_bps || 0) + " bps)"));
    if (Array.isArray(corpusData.providers) && corpusData.providers.length > 0) {
      dl.appendChild(renderKvRow("Providers", corpusData.providers.map(providerTrustLabel).join(", ")));
    }
    trackerCorpusBody.appendChild(dl);

    var records = Array.isArray(corpusData.records) ? corpusData.records : [];
    if (records.length > 0) {
      var ul = el("ul", "pat-record-list");
      records.forEach(function (r) {
        var li = el("li");
        var recId = String(r.id || "");
        var href = recordHref(recId, r.kind);
        if (href) {
          var a = el("a", "mono", recId);
          a.href = href;
          li.appendChild(a);
        } else {
          li.appendChild(el("strong", "mono", recId || "REDACTED"));
        }
        li.appendChild(document.createTextNode(": "));
        li.appendChild(el("span", "verbatim", String(r.title || recId)));
        var meta = " · " + String(r.kind || "record") + " · " + formatSharePct(r.share_bps);
        if (r.severity) meta += " · " + String(r.severity);
        if (r.status) meta += " (" + String(r.status) + ")";
        li.appendChild(el("span", "muted", meta));
        ul.appendChild(li);
      });
      trackerCorpusBody.appendChild(ul);
    }
  }

  function loadPatronTracker(rawId, updateUrl) {
    var trimmed = String(rawId || "").trim().toUpperCase();
    if (!PATRON_ID_RE.test(trimmed)) {
      if (trackerCard) trackerCard.hidden = true;
      setStatusMessage(trackerStatus, "Enter a valid Patron ID in PAT-xxxxxx format (at least 6 digits).", "error");
      return Promise.resolve();
    }
    if (lookupInput) lookupInput.value = trimmed;
    if (updateUrl && window.history && window.history.replaceState) {
      window.history.replaceState(null, "", "/patrons/?id=" + encodeURIComponent(trimmed));
    }
    setStatusMessage(trackerStatus, "Loading live grant status and merged corpus records for " + trimmed + "…");

    var encoded = encodeURIComponent(trimmed);
    return Promise.all([
      fetch("/api/v1/patron-live/patrons/" + encoded, { headers: { Accept: "application/json" } })
        .then(function (r) {
          return r.ok ? r.json().then(function (j) { return { ok: true, status: r.status, data: j }; }) : { ok: false, status: r.status, data: null };
        })
        .catch(function () {
          return { ok: false, status: 0, data: null };
        }),
      fetch("/api/v1/patrons/" + encoded, { headers: { Accept: "application/json" } })
        .then(function (r) {
          return r.ok ? r.json().then(function (j) { return { ok: true, status: r.status, data: j }; }) : { ok: false, status: r.status, data: null };
        })
        .catch(function () {
          return { ok: false, status: 0, data: null };
        }),
    ]).then(function (pair) {
      var liveRes = pair[0];
      var corpusRes = pair[1];
      if (!liveRes.ok && !corpusRes.ok) {
        if (trackerCard) trackerCard.hidden = true;
        setStatusMessage(
          trackerStatus,
          "No live grant or merged corpus records found yet for " + trimmed + ".",
        );
        return;
      }
      setStatusMessage(trackerStatus, "");
      if (trackerCard) trackerCard.hidden = false;
      var handle =
        (corpusRes.data && corpusRes.data.handle) ||
        (liveRes.data && (liveRes.data.display_handle || liveRes.data.handle)) ||
        null;
      if (trackerHeading) {
        trackerHeading.textContent = handle ? handle + " (" + trimmed + ")" : trimmed;
      }
      if (trackerSubtitle) {
        trackerSubtitle.textContent =
          liveRes.ok && corpusRes.ok
            ? "Live grant telemetry + merged corpus records"
            : liveRes.ok
              ? "Active in live FIFO queue · awaiting first merged corpus PR"
              : "Merged corpus attribution verified";
      }
      if (trackerBadge) {
        trackerBadge.setAttribute("data-state", liveRes.ok ? "online" : "settled");
        trackerBadge.textContent = liveRes.ok ? "Live + Corpus" : "Corpus verified";
      }
      renderLiveColumn(liveRes.data, liveRes.status);
      renderCorpusColumn(corpusRes.data);
    });
  }

  if (lookupForm) {
    lookupForm.addEventListener("submit", function (ev) {
      ev.preventDefault();
      loadPatronTracker(lookupInput ? lookupInput.value : "", true);
    });
  }

  // ---- Section B: Sponsorship Checkout Form, Pure-JS QR Generation & 3s Settlement Polling -------------------------

  var isPublicOpen = root.getAttribute("data-patrons-public-open") === "true";
  var checkoutLayout = root.querySelector("[data-checkout-layout]");
  var previewKeyWrap = root.querySelector("[data-checkout-preview-key-wrap]");
  var previewKeyInput = root.querySelector("[data-checkout-preview-key]");
  var checkoutForm = root.querySelector("[data-patron-checkout-form]");
  var amountInput = root.querySelector("[data-checkout-amount]");
  var providerSelect = root.querySelector("[data-checkout-provider]");
  var focusSelect = root.querySelector("[data-checkout-focus]");
  var handleInput = root.querySelector("[data-checkout-handle]");
  var npubInput = root.querySelector("[data-checkout-npub]");
  var existingIdInput = root.querySelector("[data-checkout-patron-id]");
  var claimTokenInput = root.querySelector("[data-checkout-claim-token]");
  var submitBtn = root.querySelector("[data-checkout-submit]");
  var checkoutStatus = root.querySelector("[data-checkout-status]");
  var presetBtns = root.querySelectorAll("button[data-amount-preset]");

  var invoicePlaceholder = root.querySelector("[data-invoice-placeholder]");
  var invoiceBox = root.querySelector("[data-checkout-invoice]");
  var invoicePatronIdEl = root.querySelector("[data-invoice-patron-id]");
  var invoiceStateEl = root.querySelector("[data-invoice-state]");
  var invoiceSummaryEl = root.querySelector("[data-invoice-summary]");
  var invoiceReceiptLink = root.querySelector("[data-invoice-receipt-link]");
  var claimBox = root.querySelector("[data-invoice-claim-box]");
  var claimPatronEl = root.querySelector("[data-invoice-claim-patron]");
  var claimTokenEl = root.querySelector("[data-invoice-claim-token]");
  var bolt11Pane = root.querySelector("[data-qr-bolt11-pane]");
  var bolt11Img = root.querySelector("[data-qr-bolt11-img]");
  var bolt11Text = root.querySelector("[data-qr-bolt11-text]");
  var bip21Pane = root.querySelector("[data-qr-bip21-pane]");
  var bip21Img = root.querySelector("[data-qr-bip21-img]");
  var bip21Text = root.querySelector("[data-qr-bip21-text]");

  var pollTimer = 0;

  var initialParams = new URLSearchParams(window.location.search || "");
  if (!isPublicOpen && initialParams.get("preview") === "1") {
    if (checkoutLayout) checkoutLayout.hidden = false;
    if (previewKeyWrap) previewKeyWrap.hidden = false;
    if (previewKeyInput) {
      try {
        var savedPreviewKey = window.sessionStorage.getItem("shrincs_patron_preview_key");
        if (savedPreviewKey) previewKeyInput.value = savedPreviewKey;
      } catch (_e) {}
    }
  }

  function syncPresetButtons(val) {
    Array.prototype.forEach.call(presetBtns, function (btn) {
      var match = String(btn.getAttribute("data-amount-preset")) === String(val);
      btn.setAttribute("aria-pressed", match ? "true" : "false");
    });
  }

  Array.prototype.forEach.call(presetBtns, function (btn) {
    btn.addEventListener("click", function () {
      var amt = btn.getAttribute("data-amount-preset");
      if (amountInput && amt) {
        amountInput.value = amt;
        syncPresetButtons(amt);
      }
    });
  });

  if (amountInput) {
    amountInput.addEventListener("input", function () {
      syncPresetButtons(amountInput.value.trim());
    });
  }

  function stopInvoicePoll() {
    if (pollTimer) {
      clearInterval(pollTimer);
      pollTimer = 0;
    }
  }

  function updateInvoiceStatusBadge(stateRaw, data) {
    var resolved = resolveInvoicePollTransition(stateRaw, data);
    if (invoiceStateEl) {
      invoiceStateEl.setAttribute("data-state", resolved.badgeState);
      invoiceStateEl.textContent = resolved.badgeText;
    }
    return resolved.phase;
  }

  function startInvoicePoll(invoiceId, patronId) {
    stopInvoicePoll();
    if (!invoiceId || !/^[A-Za-z0-9_.-]{1,128}$/.test(invoiceId)) return;
    var url = "/api/v1/patron-checkout/invoices/" + encodeURIComponent(invoiceId);
    pollTimer = setInterval(function () {
      fetch(url, { headers: { Accept: "application/json" } })
        .then(function (res) {
          return res.ok ? res.json() : null;
        })
        .then(function (data) {
          if (!data || typeof data !== "object") return;
          var nextPhase = updateInvoiceStatusBadge(data.status || data.state, data);
          if (nextPhase === "credited") {
            stopInvoicePoll();
            setStatusMessage(
              checkoutStatus,
              "Payment settled! Grant credited to " + patronId + " and queued for constructive hunting.",
              "good",
            );
            if (patronId && PATRON_ID_RE.test(patronId)) {
              loadPatronTracker(patronId, true);
            }
          } else if (nextPhase === "quarantined") {
            stopInvoicePoll();
            var qrnRef = typeof data.quarantine_id === "string" && data.quarantine_id ? " (" + data.quarantine_id + ")" : "";
            setStatusMessage(
              checkoutStatus,
              "Payment settled; receipt retained for operator review" + qrnRef + " before grant activation.",
            );
          } else if (nextPhase === "settling_grant") {
            setStatusMessage(
              checkoutStatus,
              "Payment settled — confirming FIFO compute grant credit for " + patronId + "…",
            );
          } else if (nextPhase === "expired") {
            stopInvoicePoll();
            setStatusMessage(checkoutStatus, "Invoice expired before payment completed. Generate a fresh invoice to continue.", "error");
          }
        })
        .catch(function () {});
    }, 3000);
  }

  function renderCreatedInvoice(inv, requestedAmountUsd) {
    if (invoicePlaceholder) invoicePlaceholder.hidden = true;
    if (invoiceBox) invoiceBox.hidden = false;

    var patronId = String(inv.patron_id || inv.patronId || "PAT-000000");
    var invoiceId = String(inv.invoice_id || inv.invoiceId || inv.id || "");
    var claimToken = typeof inv.claim_token === "string" ? inv.claim_token : typeof inv.claimToken === "string" ? inv.claimToken : "";
    var bolt11 = String(inv.bolt11 || inv.lightning_invoice || inv.ln_invoice || "");
    var onchainAddr = String(inv.onchain_address || inv.btc_address || "");
    var bip21 = String(inv.bip21 || inv.payment_uri || (onchainAddr ? "bitcoin:" + onchainAddr : ""));

    if (invoicePatronIdEl) invoicePatronIdEl.textContent = patronId;
    var normState = updateInvoiceStatusBadge(inv.status || inv.state || "pending", inv);

    if (invoiceSummaryEl) {
      var parts = ["$" + Number(requestedAmountUsd).toFixed(2) + " sponsorship"];
      if (inv.amount_sats || inv.sats) parts.push(String(inv.amount_sats || inv.sats) + " sats");
      if (invoiceId) parts.push("invoice " + invoiceId);
      invoiceSummaryEl.textContent = parts.join(" · ");
    }

    if (invoiceReceiptLink && PATRON_ID_RE.test(patronId)) {
      var receiptPath = "/patrons/?id=" + encodeURIComponent(patronId);
      invoiceReceiptLink.href = receiptPath;
      invoiceReceiptLink.textContent = receiptPath;
    }

    if (claimBox && claimTokenEl) {
      if (claimToken) {
        claimBox.hidden = false;
        if (claimPatronEl) claimPatronEl.textContent = patronId;
        claimTokenEl.textContent = claimToken;
      } else {
        claimBox.hidden = true;
        claimTokenEl.textContent = "";
      }
    }

    if (bolt11Pane && bolt11Img && bolt11Text) {
      var lnQr = bolt11 ? qrSvgDataUri(bolt11) : null;
      if (bolt11 && lnQr) {
        bolt11Pane.hidden = false;
        bolt11Img.src = lnQr;
        bolt11Text.textContent = bolt11;
      } else {
        bolt11Pane.hidden = true;
      }
    }

    if (bip21Pane && bip21Img && bip21Text) {
      var btcQr = bip21 ? qrSvgDataUri(bip21) : null;
      if (bip21 && btcQr) {
        bip21Pane.hidden = false;
        bip21Img.src = btcQr;
        bip21Text.textContent = bip21;
      } else {
        bip21Pane.hidden = true;
      }
    }

    if ((normState === "pending" || normState === "settling_grant") && invoiceId) {
      startInvoicePoll(invoiceId, patronId);
    }
  }

  if (checkoutForm) {
    checkoutForm.addEventListener("submit", function (ev) {
      ev.preventDefault();
      var previewKey = previewKeyInput ? previewKeyInput.value.trim() : "";
      if (!isPublicOpen && !previewKey) {
        setStatusMessage(
          checkoutStatus,
          "Enter the operator burn-in preview key — public donations are not open yet.",
          "error",
        );
        return;
      }
      if (previewKey) {
        try {
          window.sessionStorage.setItem("shrincs_patron_preview_key", previewKey);
        } catch (_e) {}
      }

      var amt = Number(amountInput ? amountInput.value : 0);
      if (!Number.isFinite(amt) || amt < 1 || amt > 10000) {
        setStatusMessage(checkoutStatus, "Enter a sponsorship amount between $1 and $10,000.", "error");
        return;
      }
      var handle = handleInput ? handleInput.value.trim() : "";
      if (handle.length > 0 && !HANDLE_RE.test(handle)) {
        setStatusMessage(
          checkoutStatus,
          "Display handle must be 1–64 characters using only letters, digits, spaces, and _ . - @.",
          "error",
        );
        return;
      }
      var npub = npubInput ? npubInput.value.trim() : "";
      if (npub.length > 0 && !NPUB_RE.test(npub)) {
        setStatusMessage(checkoutStatus, "Nostr public key must be a valid Bech32 npub1... key (or left blank).", "error");
        return;
      }
      var existingPid = existingIdInput ? existingIdInput.value.trim().toUpperCase() : "";
      var claimTok = claimTokenInput ? claimTokenInput.value.trim() : "";
      if (existingPid.length > 0 || claimTok.length > 0) {
        if (!PATRON_ID_RE.test(existingPid) || claimTok.length === 0) {
          setStatusMessage(
            checkoutStatus,
            "Returning top-ups require both your PAT-xxxxxx ID and your one-time claim token.",
            "error",
          );
          return;
        }
      }

      var payload = {
        amount_usd: amt,
        provider: providerSelect ? providerSelect.value : "auto",
        mission_focus: focusSelect ? focusSelect.value : "auto",
      };
      if (handle) payload.display_handle = handle;
      if (npub) payload.npub = npub;
      if (existingPid) {
        payload.patron_id = existingPid;
        payload.claim_token = claimTok;
      }

      if (submitBtn) submitBtn.disabled = true;
      setStatusMessage(checkoutStatus, "Requesting Bitcoin & Lightning invoice…");

      var reqHeaders = {
        "Content-Type": "application/json",
        Accept: "application/json",
      };
      if (previewKey) {
        reqHeaders["X-Patron-Preview-Key"] = previewKey;
      }

      fetch("/api/v1/patron-checkout/invoices", {
        method: "POST",
        headers: reqHeaders,
        body: JSON.stringify(payload),
      })
        .then(function (res) {
          if (res.status === 404 || res.status === 502 || res.status === 503) {
            setStatusMessage(
              checkoutStatus,
              "Checkout activating at Checkpoint 3 cutover — track live corpus & dry-run readiness below.",
            );
            return null;
          }
          return res
            .json()
            .catch(function () {
              return {};
            })
            .then(function (body) {
              if (!res.ok) {
                var reason = (body && (body.message || body.reason || body.error)) || "Unable to create invoice (" + res.status + ").";
                setStatusMessage(checkoutStatus, String(reason), "error");
                return null;
              }
              return body;
            });
        })
        .then(function (inv) {
          if (submitBtn) submitBtn.disabled = false;
          if (!inv) return;
          setStatusMessage(checkoutStatus, "Invoice ready. Scan with any Lightning or Bitcoin wallet; polling settlement every 3s.", "good");
          renderCreatedInvoice(inv, amt);
        })
        .catch(function () {
          if (submitBtn) submitBtn.disabled = false;
          setStatusMessage(
            checkoutStatus,
            "Checkout activating at Checkpoint 3 cutover — track live corpus & dry-run readiness below.",
          );
        });
    });
  }

  // ---- Initial boot -------------------------------------------------------------------------------------------------

  hydrateProviders();
  refreshScoreboard();

  try {
    var params = new URLSearchParams(window.location.search || "");
    var initialId = params.get("id");
    if (initialId) {
      loadPatronTracker(initialId, false);
    }
  } catch (e) {
    // URLSearchParams unavailable
  }
})();
