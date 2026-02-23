-- Customer Lifecycle Behavior Analysis
-- Purpose: Compare new vs returning visitor engagement, conversion, and behavior patterns
-- Usage: Replace 'SHOP_ID_HERE' with target shop ID
-- Tables: shopify-dw.buyer_activity.storefront_sessions_summary_v3
-- Note: Derives new vs returning by tracking customer first visit dates

WITH customer_first_session AS (
  SELECT
    customer_id,
    MIN(DATE(first_event_at)) as first_visit_date
  FROM `shopify-dw.buyer_activity.storefront_sessions_summary_v3`
  WHERE shop_id = SHOP_ID_HERE
    AND customer_id IS NOT NULL
    AND DATE(first_event_at) >= DATE_SUB(CURRENT_DATE(), INTERVAL 180 DAY)
  GROUP BY customer_id
),

lifecycle_metrics AS (
  SELECT
    CASE 
      WHEN s.customer_id IS NULL THEN 'New Visitors'
      WHEN f.first_visit_date = DATE(s.first_event_at) THEN 'New Visitors'
      ELSE 'Returning Visitors'
    END AS customer_type,
    s.session_id,
    s.duration_seconds as session_duration_sec,
    s.page_view_count as pages_per_session,
    CASE WHEN s.page_view_count = 1 THEN 1 ELSE 0 END as is_bounce,
    CASE WHEN s.has_checkout_completed THEN 1 ELSE 0 END as conversion
  FROM `shopify-dw.buyer_activity.storefront_sessions_summary_v3` s
  LEFT JOIN customer_first_session f ON s.customer_id = f.customer_id
  WHERE s.shop_id = SHOP_ID_HERE
    AND DATE(s.first_event_at) >= DATE_SUB(CURRENT_DATE(), INTERVAL 90 DAY)
    AND DATE(s.first_event_at) <= CURRENT_DATE()
)

SELECT
  customer_type,
  COUNT(session_id) AS sessions,
  SUM(conversion) AS conversions,
  ROUND(SUM(conversion) / COUNT(session_id) * 100, 3) AS conversion_rate_pct,
  ROUND(AVG(session_duration_sec), 1) AS avg_session_duration_sec,
  ROUND(AVG(pages_per_session), 2) AS avg_pages_per_session,
  SUM(is_bounce) AS bounced_sessions,
  ROUND(SUM(is_bounce) / COUNT(session_id) * 100, 2) AS bounce_rate_pct
FROM lifecycle_metrics
GROUP BY customer_type
ORDER BY customer_type;
