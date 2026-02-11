-- Bounce Rate Benchmarking with Peer Comparison
-- Purpose: Analyze bounce rate by landing page and device with peer cohort benchmarking
-- Usage: Replace 'SHOP_ID_HERE' with target shop ID
-- Returns: Bounce rates by landing page/device with peer 50th percentile comparison
-- Note: Uses br_per_shop_daily (90-day rolling) + shop_similarity for peer cohort matching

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
  AND s.date = CURRENT_DATE()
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
ORDER BY sessions DESC;
