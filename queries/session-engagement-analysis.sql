-- Session Engagement Analysis
-- Purpose: Analyze engagement depth by session duration, pages viewed, and interaction patterns
-- Usage: Replace 'SHOP_ID_HERE' with target shop ID
-- Tables: shopify-dw.buyer_activity.storefront_sessions_summary_v3
-- Note: Returns two separate result sets - duration distribution and overall metrics

-- Duration Distribution Analysis
WITH duration_analysis AS (
  SELECT
    CASE
      WHEN duration_seconds <= 30 THEN '0-30 seconds'
      WHEN duration_seconds <= 60 THEN '31-60 seconds'
      WHEN duration_seconds <= 180 THEN '1-3 minutes'
      WHEN duration_seconds <= 300 THEN '3-5 minutes'
      WHEN duration_seconds <= 600 THEN '5-10 minutes'
      ELSE '10+ minutes'
    END AS duration_bucket,
    session_id,
    page_view_count,
    CASE WHEN has_checkout_completed THEN 1 ELSE 0 END as conversion
  FROM `shopify-dw.buyer_activity.storefront_sessions_summary_v3`
  WHERE shop_id = SHOP_ID_HERE
    AND DATE(first_event_at) >= DATE_SUB(CURRENT_DATE(), INTERVAL 90 DAY)
    AND duration_seconds IS NOT NULL
)

SELECT
  duration_bucket,
  COUNT(session_id) AS session_count,
  ROUND(AVG(page_view_count), 2) AS avg_pages_viewed,
  ROUND(SUM(conversion) / COUNT(session_id) * 100, 3) AS conversion_rate_pct
FROM duration_analysis
GROUP BY duration_bucket
ORDER BY 
  CASE duration_bucket
    WHEN '0-30 seconds' THEN 1
    WHEN '31-60 seconds' THEN 2
    WHEN '1-3 minutes' THEN 3
    WHEN '3-5 minutes' THEN 4
    WHEN '5-10 minutes' THEN 5
    WHEN '10+ minutes' THEN 6
  END;

-- Run separately for overall metrics:
-- SELECT
--   COUNT(session_id) AS total_sessions,
--   APPROX_QUANTILES(duration_seconds, 100)[OFFSET(50)] AS median_duration_sec,
--   ROUND(AVG(page_view_count), 2) AS avg_pages_per_session,
--   ROUND(SUM(CASE WHEN page_view_count = 1 THEN 1 ELSE 0 END) / COUNT(session_id) * 100, 2) AS bounce_rate_pct
-- FROM `shopify-dw.buyer_activity.storefront_sessions_summary_v3`
-- WHERE shop_id = SHOP_ID_HERE
--   AND DATE(first_event_at) >= DATE_SUB(CURRENT_DATE(), INTERVAL 90 DAY);
