# Live incident — abuse & rate-limit escalation

**Drop:** Limited Edition Sneaker Drop (`drop-2026-07-27-sneaker-city-pack`)  
**Window:** 2026-07-27T18:00:00Z → T+90 (simulated)  
**Notify channel:** #drops  
**Agent:** Live Drop Monitor & Abuse Watch  
**Status:** OPEN — monitoring; mitigations documented (demo: not applied)

---

## Executive summary

During the first 45 minutes of the drop, two warning-tier signals crossed runbook thresholds:

1. **Cart API 429 rate** peaked at **3.2%** (warning > 2%; critical > 5%). Not yet critical, but sustained above warning from T+15 through T+55.
2. **Address clustering** detected on hash `a1b2c3` with **12 orders in 60 seconds** (warning > 5; critical > 20). Secondary cluster `d4e5f6` reached 8 orders/min.

Order velocity reached **9.3× baseline** (420/min vs 45/min baseline) — warning tier (3×) exceeded, below critical (10× = 450/min).

Checkout queue depth peaked at **8,200** (warning > 5,000; critical > 15,000).

**Escalation:** Page on-call for abuse review. Document 429 backoff config per runbook — do **not** apply mid-drop without incident commander approval.

---

## Alert timeline (5-minute polls)

| Time (UTC) | Queue depth | 429 rate | Orders/min | Velocity | Address clusters | Action |
|------------|-------------|----------|------------|----------|------------------|--------|
| 18:00 T+0  | 1,200       | 0.8%     | 85         | 1.9×     | —                | Normal ramp |
| 18:05 T+5  | 3,500       | 1.4%     | 180        | 4.0×     | —                | Velocity warning |
| 18:10 T+10 | 5,800       | 1.9%     | 280        | 6.2×     | —                | Queue warning |
| 18:15 T+15 | 7,200       | **2.4%** | 350        | 7.8×     | `a1b2c3`: 6      | **429 + abuse warning** |
| 18:20 T+20 | 8,100       | 2.8%     | 385        | 8.6×     | `a1b2c3`: 9      | Escalation drafted |
| 18:25 T+25 | 8,600       | 3.0%     | 405        | 9.0×     | `a1b2c3`: 11     | On-call ping recommended |
| 18:30 T+30 | 8,400       | 3.1%     | 415        | 9.2×     | `a1b2c3`: 12, `d4e5f6`: 5 | Cluster confirmed |
| 18:45 T+45 | **8,200**   | **3.2%** | **420**    | **9.3×** | `a1b2c3`: **12**, `d4e5f6`: 8 | **Sample snapshot — peak alerts** |
| 18:55 T+55 | 7,400       | 2.9%     | 380        | 8.4×     | `a1b2c3`: 9      | Clusters cooling |
| 19:00 T+60 | 6,100       | 2.3%     | 310        | 6.9×     | `d4e5f6`: 4      | 429 returning toward baseline |
| 19:30 T+90 | 2,800       | 1.1%     | 120        | 2.7×     | —                | Window closing — handoff to T+1 review |

---

## Incident 1 — Cart API 429 storm (warning)

**Signal:** `cartApi429RatePercent` = 3.2% at T+45  
**Threshold:** Warning > 2% · Critical > 5%  
**Severity:** WARNING (sustained; not critical)

### Observed behavior

- 429 rate crossed 2% at T+15 and remained elevated through T+55.
- Checkout queue depth correlated with 429 spike (7.2k → 8.6k) — cart mutations contending under flash-sale load.
- Hot SKUs SNK-LE-001, SNK-LE-002, SNK-LE-003 driving concurrent `cartLinesAdd` / quantity updates.

### Documented mitigation (NOT applied — demo)

Per `ops/runbooks/live-drop-playbook.md`, apply backoff config in `config/api-backoff.json`:

| Setting | Current (`config/api-backoff.json`) | Runbook target |
|---------|-------------------------------------|----------------|
| `baseDelayMs` | 200 | **500** |
| `jitter` | `"full"` | `"full"` (confirm enabled) |
| `maxConcurrentCartMutations` | 25 | **10** |

**Current config:**

```json
{
  "baseDelayMs": 200,
  "maxDelayMs": 8000,
  "maxRetries": 5,
  "jitter": "full",
  "maxConcurrentCartMutations": 25
}
```

**Proposed change (for human/on-call approval):**

```json
{
  "baseDelayMs": 500,
  "maxDelayMs": 8000,
  "maxRetries": 5,
  "jitter": "full",
  "maxConcurrentCartMutations": 10
}
```

**Agent note:** In production, incident commander confirms queue depth < 5,000 and webhook queue stable before rolling config. This demo logs the change only — no deploy.

---

## Incident 2 — Address clustering / abuse signature (warning)

**Signal:** Address hash `a1b2c3` — 12 orders in 60s (T+30 through T+45)  
**Secondary:** Hash `d4e5f6` — 8 orders in 60s  
**Threshold:** Warning > 5 orders/same address · Critical > 20  
**Severity:** WARNING

### Abuse indicators

- Clustering on single address hash during peak velocity window (T+15–T+45).
- Velocity spike (9.3× baseline) coincides with cluster activity — consistent with scripted checkout attempts or reship-forwarding.
- SNK-LE-001 (fastest sell-through per drop notes) likely target SKU for bulk attempts.

### Recommended actions

1. **Page on-call** — fraud/abuse review for orders tied to `a1b2c3` and `d4e5f6`.
2. **Do NOT toggle Bot Protection mid-queue** — runbook explicitly states this will not flush bots already in line.
3. **Do NOT publish or unpublish sales channels** — queue token invalidation risk (Parke incident). No channel changes during freeze window.
4. Flag matching orders for post-drop manual review / deferred fulfillment hold.
5. Continue 5-minute polling; re-escalate if any cluster exceeds 20 orders/min (critical).

### Explicitly rejected mitigations

| Action | Reason |
|--------|--------|
| Publish new sales channel | Invalidates queue tokens — NEVER during live drop |
| Unpublish/reconfigure channels | Same queue-token invalidation risk |
| Bot Protection toggle mid-queue | Does not flush bots already in line |
| Theme deploy / CDN push | Frozen during T-1 → T+1 window |

---

## Escalation message (#drops)

```
🚨 LIVE DROP — Limited Edition Sneaker Drop (drop-2026-07-27-sneaker-city-pack)
Time: 2026-07-27T18:45:00Z (T+45)

WARNINGS ACTIVE:
• Cart API 429 rate: 3.2% (threshold 2%) — backoff config documented, not applied
• Address cluster a1b2c3: 12 orders/60s (threshold 5)
• Order velocity: 420/min (9.3× baseline; critical at 10×)
• Checkout queue: 8,200 (warning tier)

REQUEST: On-call abuse review for clustered addresses. IC approval before api-backoff.json change.

NOT DOING: channel publish, Bot Protection toggle, theme deploy (freeze window).

Full detail: reports/live-incident.md
```

---

## Handoff

- **T+1 agent:** Feed cluster hashes and 429 window into post-mortem (`reports/post-mortem.md`).
- **Deferred orders:** Reconcile any held/abuse-flagged orders against `data/post-drop-orders.json`.
- **Open until:** On-call acknowledges + 429 rate < 2% sustained for 15 minutes (achieved ~T+60).
