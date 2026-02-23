-- Marketing Channel Attribution (30 days)
-- Purpose: Analyze traffic sources and their conversion performance
-- Usage: Replace 'SHOP_ID_HERE' with target shop ID

SELECT
  DATE(first_event_at) as date,
  CASE
    WHEN referrer_traffic = "internal" THEN "direct"
    WHEN referrer_traffic = "paid" AND referrer_category IS NULL THEN "paid unknown"
    WHEN referrer_type = "paid media" THEN "paid media"
    WHEN referrer_traffic = "unknown" AND referrer_type = "unknown" THEN "unknown"
    ELSE CONCAT(referrer_traffic, ' ', referrer_type)
  END AS marketing_channel,
  referrer_name,
  COUNT(DISTINCT session_id) AS sessions,
  COUNT(DISTINCT CASE WHEN has_checkout_completed THEN session_id END) as checkout_completions
FROM `shopify-dw.intermediate.storefront_sessions_summary_v2_2`
WHERE CAST(shop_id AS STRING) = 'SHOP_ID_HERE'
  AND DATE(first_event_at) >= date_sub(CURRENT_DATE(), interval 30 day)
  AND referrer_type IS NOT NULL
  AND referrer_domain IS NOT NULL
GROUP BY 1,2,3
ORDER BY 4 DESC;
