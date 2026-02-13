-- CRO Signals: Bounce Rate with Benchmark
-- Source: Shopify CRO Signals Looker Studio Report (Fabian's canonical query)
-- Purpose: Overall bounce rate with peer comparison
-- Usage: Replace 'SHOP_ID_HERE' with target shop ID
-- Returns: Aggregated bounce rate with benchmark comparison

SELECT *
FROM `sdp-for-analysts-platform.growth_services_prod.bounce_rate_bm`
WHERE CAST(shop_id AS STRING) = 'SHOP_ID_HERE'
;


