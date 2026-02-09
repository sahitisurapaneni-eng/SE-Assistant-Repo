-- CRO Signals: Device Performance by Form Factor
-- Source: Shopify CRO Signals Looker Studio Report (Fabian's canonical query)
-- Purpose: Conversion rate by device form factor (Desktop, Mobile, Tablet)
-- Usage: Replace 'SHOP_ID_HERE' with target shop ID
-- Returns: Sessions and conversion rate aggregated by ua_form_factor

SELECT
  ua_form_factor,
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


