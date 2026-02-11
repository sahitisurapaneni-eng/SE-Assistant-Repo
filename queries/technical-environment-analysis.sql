-- Technical Environment Analysis
-- Purpose: Analyze browser and device distribution with performance metrics
-- Usage: Replace 'SHOP_ID_HERE' with target shop ID
-- Tables: shopify-dw.buyer_activity.storefront_sessions_summary_v3
-- Note: Browser extracted from client_user_agent.family struct

WITH total_sessions AS (
  SELECT COUNT(session_id) AS total
  FROM `shopify-dw.buyer_activity.storefront_sessions_summary_v3`
  WHERE shop_id = SHOP_ID_HERE
    AND DATE(first_event_at) >= DATE_SUB(CURRENT_DATE(), INTERVAL 90 DAY)
)

SELECT
  client_user_agent.family AS browser,
  COUNT(session_id) AS sessions,
  ROUND(COUNT(session_id) / (SELECT total FROM total_sessions) * 100, 2) AS pct_of_total,
  ROUND(SUM(CASE WHEN has_checkout_completed THEN 1 ELSE 0 END) / COUNT(session_id) * 100, 3) AS conversion_rate_pct,
  ROUND(SUM(CASE WHEN page_view_count = 1 THEN 1 ELSE 0 END) / COUNT(session_id) * 100, 2) AS bounce_rate_pct
FROM `shopify-dw.buyer_activity.storefront_sessions_summary_v3`
WHERE shop_id = SHOP_ID_HERE
  AND DATE(first_event_at) >= DATE_SUB(CURRENT_DATE(), INTERVAL 90 DAY)
  AND client_user_agent.family IS NOT NULL
GROUP BY browser
HAVING sessions >= 100
ORDER BY sessions DESC
LIMIT 15;
