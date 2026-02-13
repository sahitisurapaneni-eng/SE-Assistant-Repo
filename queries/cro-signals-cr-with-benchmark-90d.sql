-- CRO Signals: Conversion Rate with Benchmark (90 days)
-- Source: Shopify CRO Signals Looker Studio Report (Fabian's canonical query)
-- Purpose: Shop conversion rate compared to peer benchmarks
-- Usage: Replace 'SHOP_ID_HERE' with target shop ID
-- Returns: CR with min/p25/p50/p75/max peer comparison

SELECT * 
FROM `sdp-for-analysts-platform.growth_services_prod.cr_with_bm_90d`
WHERE CAST(shop_id AS STRING) = 'SHOP_ID_HERE'
;


