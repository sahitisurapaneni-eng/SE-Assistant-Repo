-- CRO Signals: Device Performance by Browser
-- Source: Shopify CRO Signals Looker Studio Report (Fabian's canonical query)
-- Purpose: Conversion rate by browser type
-- Usage: Replace 'SHOP_ID_HERE' with target shop ID
-- Returns: Sessions and conversion rate aggregated by ua_browser
-- Note: Original query missing WHERE clause - likely error, added shop_id filter

SELECT
  ua_browser,
  SUM(sessions) AS sessions,
  SUM(completed_checkouts) / SUM(sessions) AS conversion_rate
FROM
  `sdp-for-analysts-platform.growth_services_prod.devices_generally`
WHERE
  CAST(shop_id AS STRING) = 'SHOP_ID_HERE'
GROUP BY
  1
ORDER BY sessions DESC
;


