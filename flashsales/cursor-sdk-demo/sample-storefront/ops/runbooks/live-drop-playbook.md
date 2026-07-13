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

## NEVER during live drop

- **Do not publish new sales channels** — invalidates queue tokens (see Parke incident)
- Do not deploy theme changes
- Do not run bulk inventory mutations without reconciliation review

## Post-drop (T+1)

- Reconcile deferred orders
- Draft post-mortem in `reports/post-mortem.md`
- Feed learnings into next agent run
