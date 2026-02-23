-- Device Performance Breakdown
-- Purpose: Analyze conversion rates by device type (mobile, desktop, tablet)
-- Usage: Replace 'SHOP_ID_HERE' with target shop ID

SELECT
    ua_form_factor,
    SUM(sessions) AS sessions,
    SUM(completed_checkouts) / SUM(sessions) AS conversion_rate
FROM `sdp-for-analysts-platform.growth_services_prod.devices_generally`
WHERE CAST(shop_id AS STRING) = 'SHOP_ID_HERE'
GROUP BY 1;
