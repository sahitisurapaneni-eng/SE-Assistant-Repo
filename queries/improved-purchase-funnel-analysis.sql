-- Improved Purchase Funnel Analysis
-- Purpose: Actionable funnel analysis showing key stage performance, device gaps, and revenue opportunities
-- Usage: Replace 'SHOP_ID_HERE' with target shop ID
-- Returns: Overall + device-specific funnel metrics with conversion rates and drop-off points
-- Optional filters: Uncomment landing_page_type or bot exclusion filters if needed

-- Overall and device-specific funnel performance
SELECT 
  'Overall' as segment,
  SUM(sessions) AS total_sessions,
  SUM(added_to_cart_count) AS total_add_to_cart,
  SUM(checkout_started_count) AS total_checkout_started, 
  SUM(checkout_completed_count) AS total_purchases,
  
  -- Funnel conversion rates
  ROUND(SUM(added_to_cart_count) / SUM(sessions) * 100, 2) AS add_to_cart_rate_pct,
  ROUND(SUM(checkout_started_count) / SUM(added_to_cart_count) * 100, 2) AS cart_to_checkout_rate_pct,
  ROUND(SUM(checkout_completed_count) / SUM(checkout_started_count) * 100, 2) AS checkout_completion_rate_pct,
  ROUND(SUM(checkout_completed_count) / SUM(sessions) * 100, 2) AS overall_conversion_rate_pct,
  
  -- Drop-off analysis  
  SUM(sessions) - SUM(added_to_cart_count) AS sessions_lost_at_browse,
  SUM(added_to_cart_count) - SUM(checkout_started_count) AS sessions_lost_at_cart,
  SUM(checkout_started_count) - SUM(checkout_completed_count) AS sessions_lost_at_checkout

FROM `sdp-for-analysts-platform.growth_services_prod.purchase_funnel_new`
WHERE CAST(shop_id AS STRING) = 'SHOP_ID_HERE'
-- Optional filters (uncomment to use):
-- AND (landing_page_type = "Custom Page" OR landing_page_type = "Product" OR landing_page_type = "Homepage" OR landing_page_type = "Collection")
-- AND device <> "Bot"  -- Exclude bot traffic

UNION ALL

-- Device breakdown for gap analysis
SELECT 
  CONCAT(device, ' Device') as segment,
  SUM(sessions) AS total_sessions,
  SUM(added_to_cart_count) AS total_add_to_cart,
  SUM(checkout_started_count) AS total_checkout_started,
  SUM(checkout_completed_count) AS total_purchases,
  
  ROUND(SUM(added_to_cart_count) / SUM(sessions) * 100, 2) AS add_to_cart_rate_pct,
  ROUND(SUM(checkout_started_count) / SUM(added_to_cart_count) * 100, 2) AS cart_to_checkout_rate_pct, 
  ROUND(SUM(checkout_completed_count) / SUM(checkout_started_count) * 100, 2) AS checkout_completion_rate_pct,
  ROUND(SUM(checkout_completed_count) / SUM(sessions) * 100, 2) AS overall_conversion_rate_pct,
  
  SUM(sessions) - SUM(added_to_cart_count) AS sessions_lost_at_browse,
  SUM(added_to_cart_count) - SUM(checkout_started_count) AS sessions_lost_at_cart,
  SUM(checkout_started_count) - SUM(checkout_completed_count) AS sessions_lost_at_checkout

FROM `sdp-for-analysts-platform.growth_services_prod.purchase_funnel_new`
WHERE CAST(shop_id AS STRING) = 'SHOP_ID_HERE'
  AND device IN ('Desktop', 'Mobile', 'Tablet')
-- Optional filters (uncomment to use):
-- AND (landing_page_type = "Custom Page" OR landing_page_type = "Product" OR landing_page_type = "Homepage" OR landing_page_type = "Collection")
-- Note: Bot filter already excluded by device IN clause above
GROUP BY device
ORDER BY segment;









