-- Purchase Funnel Analysis - Raw Data
-- Purpose: Analyze customer journey through the purchase process
-- Usage: Replace 'SHOP_ID_HERE' with target shop ID
-- Returns: Granular funnel data by device, landing page, etc.
-- Note: For summarized analysis, use improved-purchase-funnel-analysis.sql

SELECT * FROM `sdp-for-analysts-platform.growth_services_prod.purchase_funnel_new`
WHERE CAST(shop_id AS STRING) = 'SHOP_ID_HERE'
-- Optional filters (uncomment to use):
-- AND (landing_page_type = "Custom Page" OR landing_page_type = "Product" OR landing_page_type = "Homepage" OR landing_page_type = "Collection")
-- AND device <> "Bot"  -- Exclude bot traffic
;
