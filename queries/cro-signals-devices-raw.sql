-- CRO Signals: Device Performance (Raw Data)
-- Source: Shopify CRO Signals Looker Studio Report (Fabian's canonical query)
-- Purpose: Complete device performance data for custom analysis
-- Usage: Replace 'SHOP_ID_HERE' with target shop ID
-- Returns: All device metrics (form factor, OS, browser) with sessions and conversions

SELECT * FROM `sdp-for-analysts-platform.growth_services_prod.devices_generally` 
WHERE CAST(shop_id AS STRING) = 'SHOP_ID_HERE'
;


