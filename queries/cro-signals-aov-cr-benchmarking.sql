-- CRO Signals: AOV and CR Benchmarking (90 days)
-- Source: Shopify CRO Signals Looker Studio Report (Fabian's canonical query)
-- Purpose: Compare shop AOV and CR to peer benchmarks (min, p25, p50, p75, max)
-- Usage: Replace 'SHOP_ID_HERE' with target shop ID
-- Returns: Single row with shop metrics and full percentile peer comparison

SELECT 
  AVG(CASE WHEN metric = 'conversion rate' THEN shop_metric ELSE NULL END) AS cr,
  AVG(CASE WHEN metric = 'conversion rate' THEN benchmark_min ELSE NULL END) AS compare_cr_min,
  AVG(CASE WHEN metric = 'conversion rate' THEN benchmark_p25 ELSE NULL END) AS compare_cr_25,
  AVG(CASE WHEN metric = 'conversion rate' THEN benchmark_p50 ELSE NULL END) AS compare_cr,
  AVG(CASE WHEN metric = 'conversion rate' THEN benchmark_p75 ELSE NULL END) AS compare_cr_75,
  AVG(CASE WHEN metric = 'conversion rate' THEN benchmark_max ELSE NULL END) AS compare_cr_max,
  AVG(CASE WHEN metric = 'average order value' THEN shop_metric ELSE NULL END) AS aov,
  AVG(CASE WHEN metric = 'average order value' THEN benchmark_min ELSE NULL END) AS compare_aov_min,
  AVG(CASE WHEN metric = 'average order value' THEN benchmark_p25 ELSE NULL END) AS compare_aov_25,
  AVG(CASE WHEN metric = 'average order value' THEN benchmark_p50 ELSE NULL END) AS compare_aov,
  AVG(CASE WHEN metric = 'average order value' THEN benchmark_p75 ELSE NULL END) AS compare_aov_75,
  AVG(CASE WHEN metric = 'average order value' THEN benchmark_max ELSE NULL END) AS compare_aov_max
FROM
  `sdp-prd-merchant-analytics.intermediate.daily_benchmark_union_new_reportify`
WHERE
  CAST(shop_id AS STRING) = 'SHOP_ID_HERE'
  AND DATE(date_shop_timezone) >= date_sub(CURRENT_DATE(), interval 90 day)
;


