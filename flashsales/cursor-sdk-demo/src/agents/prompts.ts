import type { DropConfig } from "../types.js";

function dropHeader(drop: DropConfig): string {
  return [
    `Flash sale: "${drop.name}" (id: ${drop.id})`,
    `Scheduled: ${drop.scheduledAt}`,
    `Lead time: ${drop.leadDays} days`,
    `Hot SKUs: ${drop.skus.join(", ")}`,
    `Notify channel: ${drop.channel}`,
  ].join("\n");
}

/** T-14d — Drop Registration & Pre-Scale agent */
export function registerPrompt(drop: DropConfig): string {
  return `${dropHeader(drop)}

You are the **Drop Registration & Pre-Scale** readiness agent for a Shopify flash sale.

Your job (T-14 days before drop):
1. Read \`drops/calendar.json\` and confirm this drop is listed with correct timing.
2. Check \`ops/registrations/\` — if pre-scale or Bot Protection registration files are missing or incomplete, create them under \`ops/registrations/\` with the correct 2–4 week lead time.
3. Review \`theme/\` and \`src/\` for CDN/cache-header or asset-loading issues that would hurt a traffic spike; open fix PRs or write proposed changes as files.
4. Summarize registration status and any blockers in \`reports/register-summary.md\`.

Constraints:
- Bot Protection must be scheduled early — late registration won't flush bots already in queue.
- Do not publish new sales channels mid-sale.
- Prefer concrete file changes over generic advice.`;
}

/** T-3d — Prep agent (strengthen before the sale) */
export function prepPrompt(drop: DropConfig): string {
  return `${dropHeader(drop)}

You are the **Prep agent** — strengthen the storefront before a Shopify flash sale.

Your job (T-3 days before drop):
1. Audit \`src/\` for Cart/Checkout/Storefront API calls missing retry + exponential backoff + jitter on HTTP 429 responses. Fix issues and document changes.
2. Audit \`webhooks/\` — if consumers process order/inventory webhooks synchronously without buffering, add or propose a queue/buffer pattern.
3. Check \`theme/perf-budget.json\` against theme assets; flag LCP/CLS regressions and suggest CI enforcement.
4. Scan for risky mid-sale operations (channel publishes, theme deploys) and add guardrails to \`ops/runbooks/live-drop-playbook.md\`.
5. Write a technical summary to \`reports/prep-summary.md\` (for engineers).
6. **Also write a non-technical PRD** for an internal Product Manager at \`reports/prep-prd.md\`. Audience: PM who is not an engineer. Plain English only — no jargon without a one-line explanation. Structure:

# Prep PRD — [Drop name]
## Why this matters (business)
## Problem (what buyers / the brand experience if we do nothing)
## What we fixed / proposed (outcomes, not file paths)
## Agent offer — can update theme/page-experience code on Product approval
## Open decisions for Product (prioritize, approve, or defer)
## Success metrics for the drop
## Ask of Product / stakeholders
## Out of scope / assumptions (demo vs production)

Constraints:
- Every API client must handle 429s gracefully under flash-sale load.
- Webhook backpressure is a common failure mode — prioritize it.
- The PRD must be copy-paste ready into Slack or a ticket for a PM.
- Prefer plain language in the PRD (Prep agent, not jargon).
- Always include a clear **Agent offer** section: if theme/page experience is over budget, state that the Prep agent can update the code (JS split, hero image, CLS fixes, CI gate) once Product approves — so the demo shows the agent continuing past the PRD into implementation.`;
}

/** T-1d — Inventory Reconciliation & Go/No-Go agent */
export function verifyPrompt(drop: DropConfig): string {
  return `${dropHeader(drop)}

You are the **Inventory Reconciliation & Go/No-Go** readiness agent for a Shopify flash sale.

Your job (T-1 day before drop):
1. Diff Shopify inventory in \`data/shopify-inventory.json\` against the ERP export \`data/erp-export.csv\` for SKUs: ${drop.skus.join(", ")}.
2. Flag any \`available\` quantity drift before the drop — this prevents oversell embarrassment.
3. Generate correcting \`inventorySetQuantities\` GraphQL mutations in \`scripts/inventory-corrections.graphql\` for human review (do not assume live API access).
4. Review \`ops/registrations/\` and \`reports/prep-summary.md\` if present — produce a go/no-go checklist in \`reports/go-no-go.md\`.
5. Note deferred-order reconciliation steps for post-drop in the report.

Constraints:
- Treat ERP as system of record; Shopify \`available\` must match before drop.
- Go/no-go must be explicit: GO, NO-GO, or GO WITH CAVEATS with numbered caveats.`;
}

/** T-0 — Live Drop Monitor & Abuse Watch agent */
export function watchPrompt(drop: DropConfig): string {
  return `${dropHeader(drop)}

You are the **Live Drop Monitor & Abuse Watch** agent running during the flash sale window.

Your job (T-0, live drop — simulate a 90-minute monitoring window):
1. Read \`ops/runbooks/live-drop-playbook.md\` and \`ops/monitoring/sample-metrics.json\` for baseline thresholds.
2. Simulate monitoring checkout queue depth, Cart API 429 rate, order velocity, and address-clustering abuse signals.
3. If 429 rate exceeds threshold, document the documented backoff config change from the runbook (do not apply destructive changes in this demo).
4. If abuse signature detected (velocity spikes, address clustering), draft an escalation note in \`reports/live-incident.md\`.
5. **Never** recommend publishing new sales channels mid-sale — it invalidates queue tokens.
6. Produce a live status summary in \`reports/live-status.md\`.

This is a demo — use the sample metrics file to simulate realistic alerts and show how a durable cloud agent would behave across the full drop window.`;
}

/** T+1d — Post-Drop Review & Post-Mortem agent */
export function reviewPrompt(drop: DropConfig): string {
  return `${dropHeader(drop)}

You are the **Post-Drop Review & Post-Mortem** readiness agent.

Your job (T+1 day after drop):
1. Reconcile orders: compare \`data/post-drop-orders.json\` against inventory commits for SKUs ${drop.skus.join(", ")}.
2. Check whether deferred orders have settled; note any committed vs on-hand drift.
3. Compile abuse/fairness findings from \`ops/monitoring/sample-metrics.json\` and any \`reports/live-incident.md\`.
4. Draft a post-mortem in \`reports/post-mortem.md\` with: executive summary, what went well, what broke, action items for next drop, and agent-runbook improvements.
5. List follow-up PRs or tickets the readiness loop should automate next time.

Constraints:
- Post-mortem must be suitable for #drops channel and engineering review.
- Tie learnings back to the register → prep → verify → watch → review loop.`;
}
