-- CRO Signals: Conversion Rate Over Time (Last 2 Years)
-- Source: Shopify CRO Signals Looker Studio Report (Fabian's canonical query)
-- Purpose: Historical conversion rate trend analysis
-- Usage: Replace 'SHOP_ID_HERE' with target shop ID
-- Returns: Monthly CR data with previous period and year-over-year comparisons
-- Schema: shop_id, datemonth, cr_prev, cr, cr_prev_year, [other fields]

SELECT * FROM `sdp-for-analysts-platform.growth_services_prod.cr_last_2_years` 
WHERE CAST(shop_id AS STRING) = 'SHOP_ID_HERE'
ORDER BY datemonth DESC
;

