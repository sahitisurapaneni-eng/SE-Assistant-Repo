# BigQuery Query Library

> Shared query library for SE and PS teams. Originally curated by Growth Services (Fabian, Mateusz).
> Used by the `merchant-research` skill and `solutions-architect` agent for data-driven merchant analysis.

## CRO Signals Canonical Queries (Official - Fabian's Validated Queries)

**Source**: Shopify CRO Signals Looker Studio Report  
**Purpose**: Canonical queries validated by Growth Services team (Fabian) for official reporting  
**Prefix**: `cro-signals-` identifies these as authoritative reference queries

### Core Metrics
- `cro-signals-cr-with-benchmark-90d.sql` - Conversion rate with peer benchmarks (90-day)
- `cro-signals-cr-over-time.sql` - Historical CR trend (last 2 years)
- `cro-signals-aov-cr-benchmarking.sql` - AOV + CR with full percentile peer comparison
- `cro-signals-orders-trend.sql` - Monthly sessions vs orders trend

### Funnel & Behavior
- `cro-signals-purchase-funnel.sql` - Raw funnel data (all devices, landing pages)
- `cro-signals-bounce-rate-by-page-type.sql` - Bounce rate by landing page + device with peer benchmarking
- `cro-signals-bounce-rate-benchmark.sql` - Overall bounce rate with benchmark

### Device Analysis
- `cro-signals-devices-raw.sql` - Complete device data (all metrics)
- `cro-signals-devices-form-factor.sql` - Performance by device type (Desktop/Mobile/Tablet)
- `cro-signals-devices-os.sql` - Performance by OS and form factor
- `cro-signals-devices-browsers.sql` - Performance by browser

### Traffic Sources
- `cro-signals-referrers.sql` - Marketing channel attribution (last 30 days)
- `cro-signals-searches.sql` - Site search queries and frequency

**Status**: ✅ All queries added 2025-10-20 - matching CRO Signals report exactly

---

## Performance Canonical Queries (Official - Mateusz's Validated Queries)

**Source**: Mateusz's Performance Looker Studio Report  
**Purpose**: Canonical queries for performance monitoring and technical health analysis  
**Prefix**: `perf-` identifies performance-focused queries from official reporting

### Technical Performance
- `perf-suspicious-traffic.sql` - Bot detection, bad connections, suspicious ASN identification
- `perf-rum-aggregation.sql` - Core Web Vitals by device (TTFB, FCP, LCP, INP, CLS)

**Bot Detection Logic**:
- Cloudflare bot status + browser family regex matching
- Bad connection identification (protocol + worker status)
- Excluded ASNs (known bot/datacenter networks)
- Suspicious ASNs (potentially problematic traffic sources)

**Core Web Vitals Returned**:
- **TTFB** (Time to First Byte): Server response time
- **FCP** (First Contentful Paint): Initial content rendering
- **LCP** (Largest Contentful Paint): Main content load time
- **INP** (Interaction to Next Paint): Interactivity responsiveness
- **CLS** (Cumulative Layout Shift): Visual stability

Each metric includes: good/moderate/poor counts + p50/p75/p90 percentiles

**Status**: ✅ Queries added 2025-10-20 - matching Performance report exactly

---

## Working Queries (Verified 2025-10-03)

### Shop & Customer Analysis ✅
- `shop-identification-by-domain.sql` - ✅ Working
- `customer-lifecycle-behavior.sql` - ✅ Working with storefront_sessions_summary_v3
- `conversion-benchmarking-90d.sql` - ✅ Working
- `device-performance-breakdown.sql` - ✅ Working 
- `improved-purchase-funnel-analysis.sql` - ✅ Working (updated 2025-10-20 with optional filters)
- `purchase-funnel-analysis.sql` - ✅ Working (raw data with optional filters)
- `bounce-rate-benchmarking.sql` - ✅ Working (updated 2025-10-20 with correct dataset and peer comparison)

### App Ecosystem Analysis ✅
- `app-audit-canonical.sql` - ✅ CANONICAL - Most reliable app audit query (validated in production)
- `merchant-app-audit-corrected.sql` - ✅ Working (older version)
- ❌ `merchant-app-audit.sql` - DEPRECATED - Uses non-existent tables

**Canonical App Audit Details**:
- Uses `app_install_permission_state_events_v1` for current installs
- Includes usage metrics (API requests, webhooks, app loads - last 28 days)
- Includes billing (recent month + lifetime)
- Only shows public apps with granted permissions
- Sorted by lifetime billing (highest cost apps first)

### Acquisition & Traffic Analysis ✅
- Traffic attribution via `referrer_channel`, `utm_source`, `utm_medium` in storefront_sessions_summary_v3 ✅

### Product Catalog Analysis ✅  
- `product-catalog-analysis.sql` - ✅ NEW - Working verified query
- ✅ USE: `shopify-dw.merchandising.variants` table
- ❌ DON'T USE: `merchandising.products_and_variants`, `raw_cdc_shopify.product_variants`
- **App Installation Tables**: Multiple table confusion resolved
  - ✅ USE: `app_active_shop_install_state` + `apps` tables
  - ❌ DON'T USE: `app_installs`, `app_active_shop_install_state_history_v1`

## Query Development Standards

### Verified Table Structures
```sql
-- App installations (WORKING)
shopify-dw.apps_and_developers.app_active_shop_install_state
-- Fields: api_client_id, shop_id, is_active_shop_installed

-- App metadata (WORKING)  
shopify-dw.apps_and_developers.apps
-- Fields: api_client_id, app_name, distribution_model, is_shopify_developed, is_published

-- Session data (WORKING)
shopify-dw.buyer_activity.storefront_sessions_summary_v3
-- Fields: shop_id, referrer_channel, utm_source, has_checkout_completed, etc.

-- Product catalog (WORKING)
shopify-dw.merchandising.variants  
-- Fields: shop_id, product_id, variant_id, title, option_1_value, price_local, etc.
```

### Schema Validation Required
Before using any new table, run:
```sql
SELECT column_name, data_type
FROM `[project].[dataset]`.INFORMATION_SCHEMA.COLUMNS
WHERE table_name = '[table_name]'
ORDER BY ordinal_position;
```

## Critical Query Corrections

### Bounce Rate Analysis (2025-10-20)
**Issue**: Previous query used simplified `bounce_rate_bm` dataset without device/landing page breakdown

**Correct Query**: `bounce-rate-benchmarking.sql` now uses:
- `br_per_shop_daily` — Daily bounce rates by landing page and device (90-day rolling)
- `shop_similarity` — Peer cohort matching for benchmarking
- Returns: Bounce rates with peer 50th percentile comparison

**Why This Matters**: Bounce rate (single-page sessions) is distinct from browse-to-cart failure (sessions without engagement). Proper analysis requires device and landing page segmentation to identify specific friction points.

### Purchase Funnel Analysis (2025-10-20)
**Enhancement**: Both funnel queries now include optional filters for:
- **Landing page type filtering**: Focus analysis on specific entry points (Product, Collection, Homepage, Custom Page)
- **Bot traffic exclusion**: Remove bot sessions that skew conversion metrics

**Usage**: Filters are commented out by default. Uncomment to apply:
```sql
-- AND (landing_page_type = "Product" OR landing_page_type = "Homepage")
-- AND device <> "Bot"
```

**Dataset**: `purchase_funnel_new` includes device, landing_page_type, and aggregated funnel metrics (sessions, cart adds, checkout starts, purchases)

## Last Updated
2025-10-20 - Corrected bounce rate query with proper dataset and peer benchmarking  
2025-10-03 - Added working app audit query, documented product catalog limitations