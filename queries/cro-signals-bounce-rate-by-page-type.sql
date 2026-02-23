-- CRO Signals: Bounce Rate by Page Type and Device
-- Source: Shopify CRO Signals Looker Studio Report (Fabian's canonical query)
-- Purpose: Bounce rate analysis with peer benchmarking by landing page and device
-- Usage: Replace 'SHOP_ID_HERE' with target shop ID
-- Returns: Bounce rates by landing page/device with peer 50th percentile comparison

WITH
  br_per_shop AS (
  SELECT
    shop_id,
    landing_page,
    device,
    SUM(sessions) AS sessions,
    SUM(sessions_bounced)/SUM(sessions) AS bounce_rate
  FROM
    `sdp-for-analysts-platform.growth_services_prod.br_per_shop_daily`
  WHERE
    calc_date >= DATE_SUB(CURRENT_DATE(), INTERVAL 90 day)
    AND CAST(shop_id AS STRING) = 'SHOP_ID_HERE'
  GROUP BY
    1,2,3 ),
  br_all_shops as (
    SELECT
    shop_id,
    landing_page,
    device,
    SUM(sessions) AS sessions,
    SUM(sessions_bounced)/SUM(sessions) AS bounce_rate
  FROM
    `sdp-for-analysts-platform.growth_services_prod.br_per_shop_daily`
  WHERE
    calc_date >= DATE_SUB(CURRENT_DATE(), INTERVAL 90 day)
  GROUP BY
    1,2,3
  )
SELECT
  b.shop_id,
  b.landing_page,
  b.device,
  b.sessions AS sessions,
  b.bounce_rate AS bounce_rate,
  APPROX_QUANTILES(r.bounce_rate, 100)[OFFSET(50)] AS p_50_bouncerate
FROM
  br_per_shop b
LEFT JOIN
  `sdp-prd-merchant-analytics.intermediate.shop_similarity` s
ON
  b.shop_id = s.shop_id
LEFT JOIN
  br_all_shops r
ON
  r.shop_id = s.cohort_shop_id
  AND r.landing_page = b.landing_page
  AND r.device = b.device
GROUP BY
  1,
  2,
  3,
  4,
  5
;


