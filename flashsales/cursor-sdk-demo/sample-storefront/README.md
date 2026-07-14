# Acme Limited Drop — Sample Storefront

Mock merchant repo for the Flash-Sale Readiness demo. Scenario: **Limited Edition Sneaker Drop** (SNKRS-style timed launch).

Agents audit and fix issues here, then hand Product a plain-English PRD.

## Known gaps (intentional, for demo)

- Missing pre-scale / Bot Protection registration files
- Cart API client lacks 429 retry/backoff (until Prep agent runs)
- Webhook consumer processes orders synchronously (until buffered)
- ERP vs Shopify inventory drift on hot SKUs `SNK-LE-001`…`003`
- Theme perf budget not enforced in CI

## After Prep (`pnpm demo prep --local`)

| Output | Who reads it |
|--------|----------------|
| `reports/prep-summary.md` | Engineering |
| `reports/prep-prd.md` | Product Manager (non-technical) |

## Layout

```
drops/           Merchandising calendar (sneaker drop)
data/            ERP export + Shopify inventory snapshots
src/             Storefront API clients
webhooks/        Order/inventory consumers
theme/           Perf budget config
ops/             Runbooks, registrations, monitoring samples
reports/         Agent output (eng summary + PM PRD + live reports)
```
