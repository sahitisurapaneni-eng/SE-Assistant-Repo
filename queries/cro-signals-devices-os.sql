-- CRO Signals: Device Performance by Operating System
-- Source: Shopify CRO Signals Looker Studio Report (Fabian's canonical query)
-- Purpose: Conversion rate by OS and form factor combination
-- Usage: Replace 'SHOP_ID_HERE' with target shop ID
-- Returns: Sessions and conversion rate by ua_os and ua_form_factor

SELECT
  ua_os,
  ua_form_factor,
  SUM(sessions) AS sessions,
  SUM(completed_checkouts) / SUM(sessions) AS conversion_rate
FROM
  `sdp-for-analysts-platform.growth_services_prod.devices_generally`
WHERE
  CAST(shop_id AS STRING) = 'SHOP_ID_HERE'
GROUP BY
  1,2
ORDER BY sessions DESC
;


