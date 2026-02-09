-- Landing Page Analysis
-- Purpose: Analyze entry page performance including bounce rates, time on page, and conversion
-- Usage: Replace 'SHOP_ID_HERE' with target shop ID
-- Tables: shopify-dw.buyer_activity.storefront_sessions_summary_v3
-- Note: Uses page_url as landing page (first page in session)

SELECT
  page_url as landing_page_url,
  COUNT(session_id) AS sessions,
  ROUND(SUM(CASE WHEN page_view_count = 1 THEN 1 ELSE 0 END) / COUNT(session_id) * 100, 2) AS bounce_rate_pct,
  ROUND(AVG(duration_seconds), 1) AS avg_time_on_page_sec,
  ROUND(SUM(CASE WHEN has_checkout_completed THEN 1 ELSE 0 END) / COUNT(session_id) * 100, 3) AS conversion_rate_pct
FROM `shopify-dw.buyer_activity.storefront_sessions_summary_v3`
WHERE shop_id = SHOP_ID_HERE
  AND DATE(first_event_at) >= DATE_SUB(CURRENT_DATE(), INTERVAL 90 DAY)
  AND page_url IS NOT NULL
GROUP BY page_url
HAVING sessions >= 10
ORDER BY sessions DESC
LIMIT 25;
