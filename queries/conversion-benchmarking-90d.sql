-- Conversion Rate with Benchmarking (90 days)
-- Purpose: Compare shop conversion rate against industry benchmarks
-- Usage: Replace 'SHOP_ID_HERE' with target shop ID

SELECT * 
FROM `sdp-for-analysts-platform.growth_services_prod.cr_with_bm_90d`
WHERE CAST(shop_id AS STRING) = 'SHOP_ID_HERE';
