-- CRO Signals: Purchase Funnel Analysis
-- Source: Shopify CRO Signals Looker Studio Report (Fabian's canonical query)
-- Purpose: Raw funnel data matching official Growth Services reporting
-- Usage: Replace 'SHOP_ID_HERE' with target shop ID
-- Returns: Granular funnel data by device, landing_page_type, etc.

SELECT * FROM `sdp-for-analysts-platform.growth_services_prod.purchase_funnel_new`
WHERE
CAST(shop_id AS STRING) = 'SHOP_ID_HERE'
--AND (landing_page_type = "Custom Page" OR landing_page_type = "Product" OR landing_page_type = "Homepage" OR landing_page_type = "Collection")
--AND device <> "Bot"
;


