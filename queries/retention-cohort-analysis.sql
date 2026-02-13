-- Retention & Cohort Analysis
-- Purpose: Analyze visitor return frequency and retention patterns
-- Usage: Replace 'SHOP_ID_HERE' with target shop ID
-- Tables: shopify-dw.buyer_activity.storefront_sessions_summary_v3
-- Note: Uses customer_id instead of visitor_id for identified customers only

WITH visitor_sessions AS (
  SELECT
    customer_id,
    COUNT(session_id) AS visit_count,
    SUM(CASE WHEN has_checkout_completed THEN 1 ELSE 0 END) AS total_conversions
  FROM `shopify-dw.buyer_activity.storefront_sessions_summary_v3`
  WHERE shop_id = SHOP_ID_HERE
    AND DATE(first_event_at) >= DATE_SUB(CURRENT_DATE(), INTERVAL 90 DAY)
    AND customer_id IS NOT NULL
  GROUP BY customer_id
),

return_frequency AS (
  SELECT
    CASE
      WHEN visit_count = 1 THEN '1 (first visit only)'
      WHEN visit_count = 2 THEN '2 visits'
      WHEN visit_count BETWEEN 3 AND 5 THEN '3-5 visits'
      WHEN visit_count BETWEEN 6 AND 10 THEN '6-10 visits'
      ELSE '11+ visits'
    END AS return_visit_bucket,
    COUNT(DISTINCT customer_id) AS unique_visitors,
    SUM(visit_count) AS cumulative_sessions,
    SUM(total_conversions) AS conversions
  FROM visitor_sessions
  GROUP BY return_visit_bucket
),

total_visitors AS (
  SELECT COUNT(DISTINCT customer_id) AS total
  FROM visitor_sessions
)

SELECT
  return_visit_bucket,
  unique_visitors,
  ROUND(unique_visitors / (SELECT total FROM total_visitors) * 100, 2) AS pct_of_total_visitors,
  cumulative_sessions,
  ROUND(conversions / cumulative_sessions * 100, 3) AS conversion_rate_pct
FROM return_frequency
ORDER BY 
  CASE return_visit_bucket
    WHEN '1 (first visit only)' THEN 1
    WHEN '2 visits' THEN 2
    WHEN '3-5 visits' THEN 3
    WHEN '6-10 visits' THEN 4
    WHEN '11+ visits' THEN 5
  END;
