---
name: merchant-research
description: "BigQuery-powered merchant analysis using validated query library. Supports conversion, acquisition, catalog, app, content, behavior, and performance research. Use when researching merchant data, analyzing conversion, or running app audits."
---

# Merchant Research Skill

**Purpose:** BigQuery-powered merchant analysis using the validated query library. Supports conversion, acquisition, catalog, app, content, behavior, and performance research.

**Triggers:** "research [merchant]", "analyze conversion for", "app audit", "catalog analysis", "traffic analysis", "bounce rate analysis", "funnel analysis", "device breakdown", "performance analysis", "run research on"

**Requires:** `data-portal-mcp` (BigQuery access), merchant folder with shop ID or domain

---

## Workflow

### Step 1: Identify Research Type

Map the user's request to a research type:

| Natural Language | Research Type | Primary Queries |
|---|---|---|
| "conversion analysis", "funnel", "checkout" | conversion | `cro-signals-cr-with-benchmark-90d`, `cro-signals-purchase-funnel` |
| "traffic", "acquisition", "referrers", "channels" | acquisition | `cro-signals-referrers`, `marketing-channel-attribution` |
| "app audit", "installed apps", "app ecosystem" | apps | `app-audit-canonical` |
| "catalog", "products", "inventory", "variants" | catalog | `product-catalog-analysis`, `comprehensive-catalog-analysis` |
| "bounce rate", "engagement" | behavior | `cro-signals-bounce-rate-by-page-type`, `bounce-rate-benchmarking` |
| "device", "mobile", "desktop" | devices | `cro-signals-devices-form-factor`, `cro-signals-devices-os` |
| "performance", "web vitals", "speed", "LCP" | performance | `perf-rum-aggregation`, `perf-suspicious-traffic` |
| "search", "site search" | search | `cro-signals-searches` |
| "customer", "retention", "lifecycle" | customer | `customer-lifecycle-behavior`, `retention-cohort-analysis` |
| "historical", "trends", "over time" | trends | `cro-signals-cr-over-time`, `metrics-trend-analysis` |
| "comprehensive", "full research", "everything" | comprehensive | Run multiple types in sequence |

If ambiguous, ask: "What aspect would you like me to research? Options: conversion, acquisition, apps, catalog, devices, performance, behavior, customer lifecycle, or comprehensive."

### Step 2: Resolve Shop ID

1. Check merchant folder for existing shop ID (in `raw-files/config.md` or briefing docs)
2. If not found, use `shop-identification-by-domain.sql` query via data-portal-mcp
3. If domain unknown, ask user for merchant domain

### Step 3: Load and Execute Query

1. Read the matching SQL query file from `queries/` directory
2. Replace `SHOP_ID_HERE` placeholder with resolved shop ID
3. Execute via `data-portal-mcp` `query_bigquery` tool
4. If query fails, check schema validation and retry with corrections

### Step 4: Analyze Results

1. Use `data-portal-mcp` `analyze_query_results` tool for data analysis
2. Format output following the research-methodology rule:
   - **What I Found**: Raw data tables, specific numbers
   - **Patterns Observed**: Descriptive observations only
   - **Anomalies Detected**: Historical deviations, benchmark comparisons
   - **Sources**: Query names, timestamps, datasets

### Step 5: Save Output

Save research to merchant folder:
```
merchants/[merchant-name]/research-[type]-[YYYY-MM-DD].md
```

If merchant folder doesn't exist, create it following account-manager conventions.

### Step 6: Role-Aware Summary

Provide a focused summary with key findings relevant to pre-sales conversations. Highlight anything that strengthens the business case for Shopify. Full advisory depth when needed for complex deals.

---

## Research Types Reference

See `.cursor/skills/merchant-research/references/research-types.md` for detailed mapping of each research type to specific queries, required parameters, and expected output format.

---

## Error Handling

- **MCP unavailable**: Report which MCP failed, suggest troubleshooting skill
- **Shop ID not found**: Ask user to confirm domain, try alternative resolution
- **Query returns empty**: Check date ranges, verify shop ID, report finding
- **Insufficient data**: Document limitation, suggest alternative queries

---

## Examples

**"Research conversion for acme-corp"**
→ Type: conversion → Load `cro-signals-cr-with-benchmark-90d` + `cro-signals-purchase-funnel` → Execute → Format with Facts/Patterns/Anomalies/Sources → Save to `merchants/acme-corp/research-conversion-2026-02-09.md`

**"Run an app audit for fitflop.com"**
→ Type: apps → Resolve shop ID from domain → Load `app-audit-canonical` → Execute → Analyze installed apps, billing, usage → Save research output

**"Comprehensive research on seasalt"**
→ Type: comprehensive → Run conversion, acquisition, devices, performance, apps in sequence → Compile into comprehensive research document
