# Acme Limited Drop — Sample Storefront

Mock merchant repo for the Flash-Sale Readiness demo. Agents audit and fix issues here.

## Known gaps (intentional, for demo)

- Missing pre-scale / Bot Protection registration files
- Cart API client lacks 429 retry/backoff
- Webhook consumer processes orders synchronously
- ERP vs Shopify inventory drift on hot SKUs
- Theme perf budget not enforced in CI

## Layout

```
drops/           Merchandising calendar
data/            ERP export + Shopify inventory snapshots
src/             Storefront API clients (needs hardening)
webhooks/        Order/inventory consumers
theme/           Perf budget config
ops/             Runbooks, registrations, monitoring samples
reports/         Agent output (created by SDK runs)
```
