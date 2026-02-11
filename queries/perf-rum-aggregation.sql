-- Performance: RUM Aggregation - Core Web Vitals
-- Source: Mateusz's Performance Looker Studio Report
-- Purpose: Analyze Core Web Vitals performance metrics (TTFB, FCP, LCP, INP, CLS)
-- Usage: Set @shop_id parameter
-- Returns: Performance metrics by device with good/moderate/poor counts and percentiles

SELECT
  INITCAP(LOWER(cohort)) AS device_type,
  
  -- Time to First Byte (TTFB)
  MAX(IF(metric = 'TTFB', num_views_good, 0)) AS ttfb_good,
  MAX(IF(metric = 'TTFB', num_views_ok, 0)) AS ttfb_moderate,
  MAX(IF(metric = 'TTFB', num_views_poor, 0)) AS ttfb_poor,
  MAX(IF(metric = 'TTFB', percentiles[OFFSET(50)], 0)) AS ttfb_p50,
  MAX(IF(metric = 'TTFB', percentiles[OFFSET(75)], 0)) AS ttfb_p75,
  MAX(IF(metric = 'TTFB', percentiles[OFFSET(90)], 0)) AS ttfb_p90,

  -- First Contentful Paint (FCP)
  MAX(IF(metric = 'FCP', num_views_good, 0)) AS fcp_good,
  MAX(IF(metric = 'FCP', num_views_ok, 0)) AS fcp_moderate,
  MAX(IF(metric = 'FCP', num_views_poor, 0)) AS fcp_poor,
  MAX(IF(metric = 'FCP', percentiles[OFFSET(50)], 0)) AS fcp_p50,
  MAX(IF(metric = 'FCP', percentiles[OFFSET(75)], 0)) AS fcp_p75,
  MAX(IF(metric = 'FCP', percentiles[OFFSET(90)], 0)) AS fcp_p90,

  -- Largest Contentful Paint (LCP)
  MAX(IF(metric = 'LCP', num_views_good, 0)) AS lcp_good,
  MAX(IF(metric = 'LCP', num_views_ok, 0)) AS lcp_moderate,
  MAX(IF(metric = 'LCP', num_views_poor, 0)) AS lcp_poor,
  MAX(IF(metric = 'LCP', percentiles[OFFSET(50)], 0)) AS lcp_p50,
  MAX(IF(metric = 'LCP', percentiles[OFFSET(75)], 0)) AS lcp_p75,
  MAX(IF(metric = 'LCP', percentiles[OFFSET(90)], 0)) AS lcp_p90,

  -- Interaction to Next Paint (INP)
  MAX(IF(metric = 'INP', num_views_good, 0)) AS inp_good,
  MAX(IF(metric = 'INP', num_views_ok, 0)) AS inp_moderate,
  MAX(IF(metric = 'INP', num_views_poor, 0)) AS inp_poor,
  MAX(IF(metric = 'INP', percentiles[OFFSET(50)], 0)) AS inp_p50,
  MAX(IF(metric = 'INP', percentiles[OFFSET(75)], 0)) AS inp_p75,
  MAX(IF(metric = 'INP', percentiles[OFFSET(90)], 0)) AS inp_p90,

  -- Cumulative Layout Shift (CLS)
  MAX(IF(metric = 'CLS', num_views_good, 0)) AS cls_good,
  MAX(IF(metric = 'CLS', num_views_ok, 0)) AS cls_moderate,
  MAX(IF(metric = 'CLS', num_views_poor, 0)) AS cls_poor,
  MAX(IF(metric = 'CLS', percentiles[OFFSET(50)], 0)) AS cls_p50,
  MAX(IF(metric = 'CLS', percentiles[OFFSET(75)], 0)) AS cls_p75,
  MAX(IF(metric = 'CLS', percentiles[OFFSET(90)], 0)) AS cls_p90
FROM
  `sdp-prd-storefronts.intermediate.perf_kit_rolling_shop_performance_facts`
WHERE
  TRUE
  AND shop_id = SAFE_CAST(@shop_id AS INT64)
  AND ARRAY_LENGTH(percentiles) > 0
GROUP BY 1
ORDER BY device_type
;


