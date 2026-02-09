-- Weekly Metrics Trend Analysis
-- Purpose: Track performance changes over time to identify trends and patterns
-- Usage: Replace 'SHOP_ID_HERE' with target shop_id (e.g., 20817385)
-- Time Period: Last 12 weeks
-- Tables: buyer_activity.storefront_sessions_summary_v3, merchant_sales.order_line_gmv, merchant_sales.orders

WITH 
-- Session-level buyer activity data by week
weekly_session_metrics AS (
  SELECT
    shop_id,
    DATE_TRUNC(DATE(first_event_at), WEEK(MONDAY)) as week_start,
    
    -- Basic session counts
    COUNT(DISTINCT session_id) as total_sessions,
    COUNT(DISTINCT CASE WHEN duration_seconds >= 30 THEN session_id END) as quality_sessions,
    
    -- Engagement metrics
    SUM(page_view_count) as total_pageviews,
    AVG(page_view_count) as avg_pages_per_session,
    AVG(duration_seconds) as avg_session_duration_seconds,
    
    -- Bounce rate calculation (single page sessions)
    SAFE_DIVIDE(
      COUNT(DISTINCT CASE WHEN page_view_count = 1 THEN session_id END),
      COUNT(DISTINCT session_id)
    ) * 100 as bounce_rate_pct,
    
    -- Purchase funnel metrics
    COUNT(DISTINCT CASE WHEN has_product_added_to_cart THEN session_id END) as sessions_with_cart_add,
    COUNT(DISTINCT CASE WHEN has_checkout_started THEN session_id END) as sessions_with_checkout_start,
    COUNT(DISTINCT CASE WHEN has_checkout_completed THEN session_id END) as sessions_with_purchase,
    
    -- Conversion rates
    SAFE_DIVIDE(
      COUNT(DISTINCT CASE WHEN has_product_added_to_cart THEN session_id END),
      COUNT(DISTINCT session_id)
    ) * 100 as session_to_cart_rate_pct,
    
    SAFE_DIVIDE(
      COUNT(DISTINCT CASE WHEN has_checkout_completed THEN session_id END),
      COUNT(DISTINCT session_id)
    ) * 100 as overall_conversion_rate_pct,
    
    -- Device breakdown percentages
    SAFE_DIVIDE(
      COUNT(DISTINCT CASE WHEN client_user_agent.device_type = 'Desktop' THEN session_id END),
      COUNT(DISTINCT session_id)
    ) * 100 as desktop_sessions_pct,
    
    SAFE_DIVIDE(
      COUNT(DISTINCT CASE WHEN client_user_agent.device_type = 'Mobile' THEN session_id END),
      COUNT(DISTINCT session_id)
    ) * 100 as mobile_sessions_pct
    
  FROM `shopify-dw.buyer_activity.storefront_sessions_summary_v3`
  WHERE shop_id = SHOP_ID_HERE
    AND DATE(first_event_at) >= DATE_TRUNC(CURRENT_DATE() - 84, WEEK(MONDAY))  -- Last 12 weeks
    AND DATE(first_event_at) < CURRENT_DATE()
  GROUP BY 1, 2
),

-- Order and GMV metrics by week
weekly_order_metrics AS (
  SELECT
    olg.shop_id,
    DATE_TRUNC(DATE(olg.order_sale_created_at), WEEK(MONDAY)) as week_start,
    
    -- Order counts and values
    COUNT(DISTINCT olg.order_id) as total_orders,
    SUM(olg.realized_gmv_usd) as total_gmv_usd,
    
    -- Average Order Value
    SAFE_DIVIDE(SUM(olg.realized_gmv_usd), COUNT(DISTINCT olg.order_id)) as aov_usd
    
  FROM `shopify-dw.merchant_sales.order_line_gmv` olg
  LEFT JOIN `shopify-dw.merchant_sales.orders` o ON olg.order_id = o.order_id
  WHERE olg.shop_id = SHOP_ID_HERE
    AND DATE(olg.order_sale_created_at) >= DATE_TRUNC(CURRENT_DATE() - 84, WEEK(MONDAY))  -- Last 12 weeks
    AND DATE(olg.order_sale_created_at) < CURRENT_DATE()
    AND olg.is_monetized = TRUE
    AND olg.sales_are_trusted = TRUE
    AND (o.is_test IS NULL OR o.is_test = FALSE)
    AND (o.is_cancelled IS NULL OR o.is_cancelled = FALSE)
  GROUP BY 1, 2
)

-- Combined weekly metrics with trends
SELECT
  COALESCE(s.week_start, o.week_start) as week_start,
  
  -- Session metrics
  COALESCE(s.total_sessions, 0) as total_sessions,
  COALESCE(s.quality_sessions, 0) as quality_sessions,
  COALESCE(s.total_pageviews, 0) as total_pageviews,
  ROUND(COALESCE(s.avg_pages_per_session, 0), 2) as avg_pages_per_session,
  ROUND(COALESCE(s.avg_session_duration_seconds, 0), 0) as avg_session_duration_seconds,
  ROUND(COALESCE(s.bounce_rate_pct, 0), 1) as bounce_rate_pct,
  
  -- Funnel metrics
  COALESCE(s.sessions_with_cart_add, 0) as sessions_with_cart_add,
  COALESCE(s.sessions_with_checkout_start, 0) as sessions_with_checkout_start,
  COALESCE(s.sessions_with_purchase, 0) as sessions_with_purchase,
  
  -- Conversion rates
  ROUND(COALESCE(s.session_to_cart_rate_pct, 0), 2) as session_to_cart_rate_pct,
  ROUND(COALESCE(s.overall_conversion_rate_pct, 0), 2) as overall_conversion_rate_pct,
  
  -- Device breakdown
  ROUND(COALESCE(s.desktop_sessions_pct, 0), 1) as desktop_sessions_pct,
  ROUND(COALESCE(s.mobile_sessions_pct, 0), 1) as mobile_sessions_pct,
  
  -- Order metrics
  COALESCE(o.total_orders, 0) as total_orders,
  ROUND(COALESCE(o.total_gmv_usd, 0), 2) as total_gmv_usd,
  ROUND(COALESCE(o.aov_usd, 0), 2) as aov_usd,
  
  -- Revenue per session
  ROUND(SAFE_DIVIDE(COALESCE(o.total_gmv_usd, 0), COALESCE(s.total_sessions, 0)), 2) as revenue_per_session_usd
  
FROM weekly_session_metrics s
FULL OUTER JOIN weekly_order_metrics o ON s.week_start = o.week_start AND s.shop_id = o.shop_id
WHERE COALESCE(s.week_start, o.week_start) IS NOT NULL
ORDER BY week_start DESC;
