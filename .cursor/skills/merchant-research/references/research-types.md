# Research Types Reference

Detailed mapping of each research type to queries, parameters, and output format.

---

## Conversion Research

**Queries:**
- `cro-signals-cr-with-benchmark-90d.sql` — Conversion rate with peer benchmarks (90-day)
- `cro-signals-purchase-funnel.sql` — Raw funnel data (all devices, landing pages)
- `cro-signals-cr-over-time.sql` — Historical CR trend (last 2 years)
- `cro-signals-aov-cr-benchmarking.sql` — AOV + CR with full percentile peer comparison
- `cro-signals-orders-trend.sql` — Monthly sessions vs orders trend

**Parameters:** `SHOP_ID_HERE`

**Output sections:** Conversion rate vs benchmarks, funnel breakdown by device, historical trends, AOV analysis

---

## Acquisition Research

**Queries:**
- `cro-signals-referrers.sql` — Marketing channel attribution (last 30 days)
- `marketing-channel-attribution.sql` — Detailed channel attribution
- `landing-page-analysis.sql` — Landing page performance
- `traffic-source-crisis-analysis.sql` — Traffic source crisis detection

**Parameters:** `SHOP_ID_HERE`

**Output sections:** Channel distribution, top referrers, landing page performance, traffic quality assessment

---

## App Ecosystem Research

**Queries:**
- `app-audit-canonical.sql` — CANONICAL app audit (most reliable, production-validated)
- Uses `app_install_permission_state_events_v1` for current installs
- Includes usage metrics (API requests, webhooks, app loads — last 28 days)
- Includes billing (recent month + lifetime)

**Parameters:** `SHOP_ID_HERE`

**Output sections:** Installed apps by category, usage metrics, billing analysis, redundancy check

**Note:** `merchant-app-audit.sql` is DEPRECATED — uses non-existent tables. Always use `app-audit-canonical.sql`.

---

## Catalog Research

**Queries:**
- `product-catalog-analysis.sql` — Product catalog structure
- `comprehensive-catalog-analysis.sql` — Comprehensive catalog overview
- `catalog-architecture-analysis.sql` — Catalog architecture
- `current-inventory-levels.sql` — Inventory levels
- `inventory-value-analysis.sql` — Inventory value analysis

**Parameters:** `SHOP_ID_HERE`

**Table:** `shopify-dw.merchandising.variants` (DO NOT use `merchandising.products_and_variants` or `raw_cdc_shopify.product_variants`)

**Output sections:** Product count and variant complexity, inventory levels and value, catalog structure

---

## Device & Browser Research

**Queries:**
- `cro-signals-devices-form-factor.sql` — Performance by device type
- `cro-signals-devices-os.sql` — Performance by OS
- `cro-signals-devices-browsers.sql` — Performance by browser
- `cro-signals-devices-raw.sql` — Complete device data
- `device-performance-breakdown.sql` — Device performance breakdown

**Parameters:** `SHOP_ID_HERE`

**Output sections:** Device distribution, conversion gap (mobile vs desktop), browser performance, OS breakdown

---

## Performance Research

**Queries:**
- `perf-rum-aggregation.sql` — Core Web Vitals by device (TTFB, FCP, LCP, INP, CLS) with p50/p75/p90 percentiles
- `perf-suspicious-traffic.sql` — Bot detection, bad connections, suspicious ASN identification

**Parameters:** `SHOP_ID_HERE`

**Output sections:** Core Web Vitals table with good/moderate/poor counts, traffic quality analysis, bot traffic percentage

---

## Behavior Research

**Queries:**
- `cro-signals-bounce-rate-by-page-type.sql` — Bounce rate by landing page + device with peer benchmarking
- `cro-signals-bounce-rate-benchmark.sql` — Overall bounce rate with benchmark
- `bounce-rate-benchmarking.sql` — Bounce rate with peer comparison
- `session-engagement-analysis.sql` — Session engagement patterns
- `cro-signals-searches.sql` — Site search queries and frequency

**Parameters:** `SHOP_ID_HERE`

**Output sections:** Bounce rate by page type and device, site search analysis, session engagement metrics

---

## Customer Lifecycle Research

**Queries:**
- `customer-lifecycle-behavior.sql` — Customer lifecycle analysis
- `retention-cohort-analysis.sql` — Retention cohort analysis

**Parameters:** `SHOP_ID_HERE`

**Output sections:** Customer lifecycle stages, retention by cohort, purchase frequency

---

## Trend Research

**Queries:**
- `cro-signals-cr-over-time.sql` — Historical CR trend (last 2 years)
- `metrics-trend-analysis.sql` — Metrics trend analysis
- `temporal-trend-analysis.sql` — Temporal trend analysis
- `historical-sales-performance-periods.sql` — Historical sales performance

**Parameters:** `SHOP_ID_HERE`

**Output sections:** Monthly trends, seasonal patterns, year-over-year comparison

**Note:** Always exclude partial/incomplete months from historical analysis.

---

## Comprehensive Research

Runs multiple research types in sequence:
1. Conversion (benchmarks + funnel)
2. Devices (mobile vs desktop gap)
3. Acquisition (channel attribution)
4. Performance (Core Web Vitals)
5. Apps (ecosystem audit)

Compile into single comprehensive document with executive summary.
