# Live Drop Playbook

## Pre-drop (T-1)

- [ ] Confirm pre-scale + Bot Protection registered (2–4 weeks out)
- [ ] Inventory reconciled — ERP matches Shopify `available`
- [ ] Theme perf budget passing in CI
- [ ] All API clients have 429 retry + exponential backoff + jitter

## During drop (T-0)

Monitor every 5 minutes:

| Signal | Warning | Critical |
|--------|---------|----------|
| Checkout queue depth | > 5,000 | > 15,000 |
| Webhook queue depth | > 500 | > 2,000 |
| Cart API 429 rate | > 2% | > 5% |
| Order velocity (/min) | 3× baseline | 10× baseline |
| Address clustering | > 5 orders/same addr | > 20 |

## Mitigations

### 429 storm
Apply backoff config in `config/api-backoff.json`:
- Increase base delay to 500ms
- Enable jitter (full jitter)
- Reduce concurrent cart mutations to 10

### Abuse signature
Page on-call. Do **not** toggle Bot Protection mid-queue — it won't flush bots already in line.

## Freeze window (T-1 through T+1)

No structural changes during this window unless explicitly approved by incident commander:

- [ ] Sales channels frozen — no publish/unpublish
- [ ] Theme frozen — no deploys, no Online Store 2.0 section edits
- [ ] Webhook endpoints frozen — no URL or subscription changes
- [ ] API credentials frozen — no token rotation or scope changes
- [ ] Discount/price rules frozen — no new automatic discounts or compare-at bulk edits

## NEVER during live drop

- **Do not publish new sales channels** — invalidates queue tokens (see Parke incident)
- **Do not unpublish or reconfigure existing channels** — same queue-token invalidation risk
- Do not deploy theme changes or push asset updates to CDN
- Do not run bulk inventory mutations without reconciliation review
- Do not toggle Bot Protection mid-queue — it won't flush bots already in line
- Do not rotate Storefront/Admin API tokens — in-flight carts lose auth context
- Do not change checkout extensibility or payment provider settings
- Do not bulk-create or expire discount codes — race conditions with cart price locks
- Do not modify webhook subscriptions or ERP connector endpoints — causes duplicate/missed orders
- Do not trigger full catalog reindex or metafield definition migrations
- Do not scale down webhook workers or ERP sync concurrency without queue-depth review

### If you must change something mid-drop

1. Page on-call and incident commander.
2. Confirm checkout queue depth < 5,000 and webhook queue depth stable.
3. Apply change in a canary shop first; roll back plan documented before proceeding.
4. Log action + timestamp in `#drops` with expected customer impact.

## Post-drop (T+1)

- Reconcile deferred orders
- Draft post-mortem in `reports/post-mortem.md`
- Feed learnings into next agent run
