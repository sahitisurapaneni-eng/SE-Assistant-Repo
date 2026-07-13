#!/usr/bin/env node
/**
 * Captures deck slides + companion demo screenshots for the condensed presenter guide.
 * Usage: node capture-screenshots.mjs
 */
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import puppeteer from "puppeteer";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const FLASHSALES = path.resolve(__dirname, "..");
const OUT = path.join(FLASHSALES, "presenter-screenshots");
const DECK = path.join(FLASHSALES, "flash-sale-developer-issues-deck-CONDENSED.html");
const DEMO = path.join(FLASHSALES, "cursor-sdk-demo");
const STOREFRONT = path.join(DEMO, "sample-storefront");
const TMP = path.join(OUT, ".tmp");

const VIEWPORT = { width: 1440, height: 900, deviceScaleFactor: 1 };
const CHROME =
  process.env.PUPPETEER_EXECUTABLE_PATH ||
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome";

function escapeHtml(s) {
  return s
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;");
}

function codePage(title, subtitle, filepath, highlightLines = []) {
  const abs = path.join(STOREFRONT, filepath);
  const raw = fs.readFileSync(abs, "utf8");
  const lines = raw.split("\n");
  const hl = new Set(highlightLines);
  const body = lines
    .map((line, i) => {
      const n = i + 1;
      const cls = hl.has(n) ? "hl" : "";
      return `<div class="line ${cls}"><span class="n">${n}</span><span class="c">${escapeHtml(line)}</span></div>`;
    })
    .join("\n");

  return `<!DOCTYPE html>
<html><head><meta charset="utf-8">
<style>
  *{box-sizing:border-box;margin:0;padding:0}
  body{background:#0b0e14;color:#e8ecf3;font-family:'SF Mono',ui-monospace,Menlo,monospace;font-size:13px}
  .chrome{background:#121722;border-bottom:1px solid #26304a;padding:12px 20px}
  .title{font-family:Inter,sans-serif;font-size:15px;font-weight:700;color:#e8ecf3}
  .sub{font-family:Inter,sans-serif;font-size:12px;color:#9aa7bd;margin-top:4px}
  .path{color:#5ff0cd;font-size:11px;margin-top:6px}
  .editor{padding:16px 0}
  .line{display:flex;line-height:1.55}
  .line.hl{background:rgba(255,180,84,.12)}
  .n{width:48px;text-align:right;padding:0 12px;color:#5a677f;user-select:none;flex-shrink:0}
  .c{white-space:pre;color:#cdd8ef;padding-right:20px}
</style></head><body>
<div class="chrome">
  <div class="title">${escapeHtml(title)}</div>
  <div class="sub">${escapeHtml(subtitle)}</div>
  <div class="path">sample-storefront/${escapeHtml(filepath)}</div>
</div>
<div class="editor">${body}</div>
</body></html>`;
}

function treePage(title, subtitle, tree) {
  return `<!DOCTYPE html>
<html><head><meta charset="utf-8">
<style>
  body{background:#0b0e14;color:#e8ecf3;font-family:Inter,sans-serif;padding:40px}
  h1{font-size:22px;margin-bottom:8px}
  p{color:#9aa7bd;font-size:14px;margin-bottom:24px}
  pre{background:#121722;border:1px solid #26304a;border-radius:12px;padding:24px;font-family:'SF Mono',monospace;font-size:14px;line-height:1.7;color:#cdd8ef}
  .dir{color:#5ff0cd}.file{color:#e8ecf3}.comment{color:#5a677f}
</style></head><body>
<h1>${escapeHtml(title)}</h1>
<p>${escapeHtml(subtitle)}</p>
<pre>${tree}</pre>
</body></html>`;
}

async function launchBrowser() {
  if (!fs.existsSync(CHROME)) {
    throw new Error(`Chrome not found at ${CHROME}`);
  }
  return puppeteer.launch({
    headless: true,
    executablePath: CHROME,
    args: [
      "--no-sandbox",
      "--disable-setuid-sandbox",
      "--disable-gpu",
      "--disable-dev-shm-usage",
      "--single-process",
    ],
  });
}

async function shotHtml(browser, htmlOrPath, outFile, opts = {}) {
  const page = await browser.newPage();
  await page.setViewport(VIEWPORT);
  try {
    if (opts.fileUrl) {
      await page.goto(opts.fileUrl, { waitUntil: "domcontentloaded", timeout: 30000 });
    } else if (opts.html) {
      await page.setContent(opts.html, { waitUntil: "domcontentloaded", timeout: 30000 });
    } else {
      const htmlPath = htmlOrPath;
      await page.goto(pathToFileURL(htmlPath).href, {
        waitUntil: "domcontentloaded",
        timeout: 30000,
      });
    }
    if (opts.beforeShot) await opts.beforeShot(page);
    await new Promise((r) => setTimeout(r, opts.delay ?? 250));
    const dest = path.join(OUT, outFile);
    await page.screenshot({ path: dest, type: "png" });
    console.log("  ✓", outFile);
  } finally {
    await page.close().catch(() => {});
  }
}

async function captureDeckSlides() {
  console.log("\nDeck slides");
  let browser = await launchBrowser();
  try {
    const names = [
      "01-title",
      "02-problem",
      "03-mental-model",
      "04-solution",
      "05-modernize",
      "06-takeaway",
    ];
    for (let i = 0; i < names.length; i++) {
      try {
        await shotHtml(browser, null, `slide-${names[i]}.png`, {
          fileUrl: pathToFileURL(DECK).href,
          delay: 350,
          beforeShot: async (page) => {
            await page.evaluate((n) => {
              const slides = [...document.querySelectorAll(".slide")];
              slides.forEach((s, idx) => s.classList.toggle("active", idx === n));
              const counter = document.getElementById("counter");
              const bar = document.getElementById("bar");
              if (counter) counter.textContent = `${n + 1} / 6`;
              if (bar) bar.style.width = `${((n + 1) / 6) * 100}%`;
            }, i);
          },
        });
      } catch (err) {
        console.warn(`  ! retry slide ${i + 1}: ${err.message}`);
        await browser.close().catch(() => {});
        browser = await launchBrowser();
        await shotHtml(browser, null, `slide-${names[i]}.png`, {
          fileUrl: pathToFileURL(DECK).href,
          delay: 500,
          beforeShot: async (page) => {
            await page.evaluate((n) => {
              const slides = [...document.querySelectorAll(".slide")];
              slides.forEach((s, idx) => s.classList.toggle("active", idx === n));
              const counter = document.getElementById("counter");
              const bar = document.getElementById("bar");
              if (counter) counter.textContent = `${n + 1} / 6`;
              if (bar) bar.style.width = `${((n + 1) / 6) * 100}%`;
            }, i);
          },
        });
      }
    }
  } finally {
    await browser.close().catch(() => {});
  }
}

async function captureCompanions() {
  console.log("\nDemo companions");
  fs.mkdirSync(TMP, { recursive: true });

  const agentSrc = fs.readFileSync(path.join(DEMO, "src/lib/agent-client.ts"), "utf8");
  const agentExcerpt = agentSrc.split("\n").slice(0, 45).join("\n");
  const agentHtml = `<!DOCTYPE html><html><head><meta charset="utf-8"><style>
    body{background:#0b0e14;color:#cdd8ef;font-family:'SF Mono',monospace;font-size:12px;padding:24px;line-height:1.55;white-space:pre}
    .h{font-family:Inter,sans-serif;color:#b7adff;font-size:14px;margin-bottom:16px}
  </style></head><body><div class="h">src/lib/agent-client.ts — real Cursor SDK shape</div>${escapeHtml(agentExcerpt)}</body></html>`;

  const jobs = [
    {
      file: "demo-01-sdk-demo-tree.png",
      html: treePage(
        "Live demo lives here",
        "Open this folder when you transition from slide 6 to the 20-min demo",
        `<span class="dir">cursor-sdk-demo/</span>
├── <span class="dir">src/agents/</span>     <span class="comment">← Register · Harden · Verify · Watch · Review</span>
├── <span class="dir">src/lib/</span>        <span class="comment">← Agent.create · stream · reconnect</span>
├── <span class="file">src/cli.ts</span>      <span class="comment">← pnpm demo register --local</span>
└── <span class="dir">sample-storefront/</span> <span class="comment">← mock merchant repo (intentional gaps)</span>`,
      ),
    },
    {
      file: "demo-02-cart-api-no-retry.png",
      html: codePage(
        "Issue 04 — APIs: your code is the failure mode",
        "Cart API client with no 429 retry/backoff — Harden agent finds this",
        "src/cart-api.ts",
        [33, 34, 35, 36],
      ),
    },
    {
      file: "demo-02-inventory-drift.png",
      html: codePage(
        "Issue 02 — Oversell risk: inventory drift before the drop",
        "ERP says 120 available · Shopify says 118 — Verify agent diffs these",
        "data/shopify-inventory.json",
        [8, 9, 10],
      ),
    },
    {
      file: "demo-02-missing-registrations.png",
      html: codePage(
        "Issue 01 — Scale: missing pre-scale registration",
        "Empty registrations folder — Register agent creates these at T-14d",
        "ops/registrations/README.md",
        [1, 2, 3, 4, 5, 6, 7, 8],
      ),
    },
    {
      file: "demo-02-webhook-backpressure.png",
      html: codePage(
        "Issue 04 — Webhook backpressure under order flood",
        "Synchronous consumer — no queue, no retry",
        "webhooks/order-consumer.ts",
        [7, 8, 9, 10, 11, 12],
      ),
    },
    {
      file: "demo-04-agent-loop-tree.png",
      html: treePage(
        "Slide 4 — map the loop to code",
        "Each step is a runnable agent: pnpm demo <phase> --local",
        `<span class="comment">T-14d</span>  <span class="file">pnpm demo register</span>  → ops/registrations/
<span class="comment">T-3d</span>   <span class="file">pnpm demo harden</span>    → src/ + webhooks/ fixes
<span class="comment">T-1d</span>   <span class="file">pnpm demo verify</span>    → reports/go-no-go.md
<span class="comment">T-0</span>    <span class="file">pnpm demo watch</span>     → cloud VM, reconnect later
<span class="comment">T+1d</span>   <span class="file">pnpm demo review</span>    → reports/post-mortem.md`,
      ),
    },
    {
      file: "demo-04-agent-client.png",
      html: agentHtml,
    },
    {
      file: "demo-06-transition-terminal.png",
      html: `<!DOCTYPE html><html><head><meta charset="utf-8"><style>
        body{background:#0a0a0a;color:#e8ecf3;font-family:'SF Mono',monospace;padding:32px;font-size:14px;line-height:1.7}
        .prompt{color:#5ff0cd}.cmd{color:#fff}.comment{color:#5a677f}.out{color:#9aa7bd}
        h2{font-family:Inter,sans-serif;font-size:18px;color:#b7adff;margin-bottom:20px;font-weight:600}
      </style></head><body>
      <h2>Slide 6 → Live demo transition</h2>
      <div><span class="prompt">$</span> <span class="cmd">cd cursor-sdk-demo</span></div>
      <div><span class="prompt">$</span> <span class="cmd">pnpm demo register --dry-run</span>  <span class="comment"># preview prompts</span></div>
      <div class="out">── Drop Registration & Pre-Scale (dry run) ──</div>
      <div class="out">Runtime: local · Drop: Limited Edition Guitar Drop</div>
      <div style="margin-top:16px"><span class="prompt">$</span> <span class="cmd">pnpm demo register --local</span>  <span class="comment"># live run</span></div>
      </body></html>`,
    },
  ];

  let browser = await launchBrowser();
  try {
    for (const job of jobs) {
      const htmlPath = path.join(TMP, job.file.replace(".png", ".html"));
      fs.writeFileSync(htmlPath, job.html);
      try {
        await shotHtml(browser, htmlPath, job.file);
      } catch (err) {
        console.warn(`  ! retry ${job.file}: ${err.message}`);
        await browser.close().catch(() => {});
        browser = await launchBrowser();
        await shotHtml(browser, htmlPath, job.file);
      }
    }
  } finally {
    await browser.close().catch(() => {});
  }
}

async function main() {
  fs.mkdirSync(OUT, { recursive: true });
  fs.mkdirSync(TMP, { recursive: true });

  await captureDeckSlides();
  await captureCompanions();

  fs.rmSync(TMP, { recursive: true, force: true });

  const pngs = fs.readdirSync(OUT).filter((f) => f.endsWith(".png"));
  console.log(`\nDone → ${OUT} (${pngs.length} PNGs)\n`);
  for (const f of pngs.sort()) console.log(" -", f);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
