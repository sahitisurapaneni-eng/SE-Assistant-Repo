# Flash-Sale Readiness Demo — Cursor SDK

Programmatic demo of the **register → prep → verify → monitor → review** readiness loop from the flash-sales deck. Each phase maps to a dedicated Cursor SDK agent that operates on a mock merchant storefront.

## The five agents

| Phase | Timing | Agent | What it does |
|-------|--------|-------|--------------|
| **Register** | T-14d | Drop Registration & Pre-Scale | Files pre-scale + Bot Protection, reviews cache/theme readiness |
| **Prep**  | T-3d | Strengthen before the sale | Audits API/webhook resilience + page speed; writes eng summary **and a PM-ready PRD** |
| **Verify** | T-1d | Inventory Reconciliation & Go/No-Go | Diffs ERP vs Shopify inventory, drafts corrections, go/no-go |
| **Monitor** (`watch`) | T-0 | Babysit during the sale | Live monitor for queue, 429s, abuse signals → status reports |
| **Review** | T+1d | Post-Drop Review & Post-Mortem | Reconciles orders, compiles abuse report, drafts post-mortem |

## Quick start

**Requirements:** Node.js 22.13+, `CURSOR_API_KEY` from [Cursor Dashboard → Integrations](https://cursor.com/dashboard/integrations)

```bash
cd cursor-sdk-demo
pnpm install
cp .env.example .env   # add your API key
```

### Preview prompts (no API key)

```bash
pnpm demo register --dry-run
pnpm demo loop --dry-run
```

### Run a single agent (local — against sample-storefront)

```bash
pnpm demo register --local
pnpm demo prep --local   # → prep-summary.md (eng) + prep-prd.md (PM)
pnpm demo verify --local
pnpm demo review --local
```

### Prep agent dual output (engineers + Product)

After `pnpm demo prep --local`, open both:

| File | Audience | Purpose |
|------|----------|---------|
| `sample-storefront/reports/prep-summary.md` | Engineering | What changed in code, severity, remaining tech work |
| `sample-storefront/reports/prep-prd.md` | Product Manager | Plain-English why / buyer impact / decisions to approve / success metrics |

**Demo cue:** “Prep doesn’t stop at a code fix — it drafts a PRD the internal PM can share without reading the repo.”

Demo scenario: **Limited Edition Sneaker Drop** (SKUs `SNK-LE-001`…`003`) — SNKRS-style timed launch.

### Run the live monitor (cloud — durable VM)

```bash
export CLOUD_REPO_URL=https://github.com/your-org/your-storefront
pnpm demo watch --cloud
```

### Run the full readiness loop

```bash
pnpm demo loop --local
```

### Reconnect to a durable cloud run

After starting `watch`, close your laptop — the VM keeps running. Reconnect later:

```bash
pnpm demo reconnect <runId> <agentId>
```

## Project layout

```
cursor-sdk-demo/
├── src/
│   ├── agents/          One module per readiness phase + shared prompts
│   ├── lib/             Agent client, streaming helpers
│   ├── orchestrator.ts  Runs all five phases in sequence
│   └── cli.ts           Demo entrypoint
└── sample-storefront/   Mock merchant repo (intentional gaps for agents to fix)
    ├── drops/           Merchandising calendar
    ├── data/            ERP + Shopify inventory snapshots
    ├── src/             API clients (missing 429 backoff)
    ├── webhooks/        Sync consumer (needs queue/buffer)
    ├── ops/             Runbooks, registrations, monitoring samples
    └── reports/         Agent output
```

## Demo script (20 min live)

1. **Show the problem** — open `sample-storefront/src/cart-api.ts` (no 429 retry) and `data/` inventory drift.
2. **Dry-run the loop** — `pnpm demo loop --dry-run` to show prompts map to the deck.
3. **Run Register locally** — `pnpm demo register --local` → agent creates registration files + summary.
4. **Run Prep ** — agent finds API/webhook issues, proposes fixes, and writes **`prep-prd.md`** for Product + **`prep-summary.md`** for Eng.
5. **Show the PRD handoff** — open `reports/prep-prd.md` — “this is what you’d forward to an internal PM.”
6. **Run Verify** — agent diffs inventory, writes go/no-go + GraphQL corrections.
7. **Kick off Monitor (`watch`)** — show status + incident reports.
8. **Run Review** — post-mortem lands in `reports/post-mortem.md`.

## Mapping to the deck

| Deck concept | Demo artifact |
|--------------|---------------|
| Platform owns crisis / team owns readiness | Agent prompts focus on readiness layer only |
| T-14 Register pre-scale + Bot Protection | `src/agents/register.ts` |
| T-3 Prep · APIs & webhooks | `src/agents/prep.ts` |
| T-1 Inventory reconcile + go/no-go | `src/agents/verify.ts` |
| T-0 Durable live monitor | `src/agents/watch.ts` (cloud default) |
| T+1 Post-mortem | `src/agents/review.ts` |
| Reference architecture code sample | `src/lib/agent-client.ts` |

## CI integration

Each agent is a standalone script invokable from GitHub Actions or cron:

```yaml
# .github/workflows/pre-drop-readiness.yml
- run: pnpm demo verify --local
  env:
    CURSOR_API_KEY: ${{ secrets.CURSOR_API_KEY }}
```

## Environment variables

| Variable | Default | Description |
|----------|---------|-------------|
| `CURSOR_API_KEY` | — | Required for live runs |
| `CURSOR_MODEL` | `composer-2.5` | Model ID |
| `RUNTIME` | `local` | `local` or `cloud` |
| `CLOUD_REPO_URL` | se-assistant repo | Cloud agent repo clone |
| `CLOUD_REPO_REF` | `main` | Starting git ref |

## Related docs

- [Cursor TypeScript SDK](https://cursor.com/docs/sdk/typescript)
- Flash sales decks in parent folder: `../flash-sale-developer-issues-deck*.html`
