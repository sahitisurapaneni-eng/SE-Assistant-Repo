-- Comprehensive Metrics Diagnostic
-- Purpose: Complete performance analysis covering conversion, bounce rate, AOV, purchase funnel, and device metrics
-- Usage: Replace 'SHOP_ID_HERE' with target shop_id (e.g., 20817385)
-- Time Period: Last 90 days
-- Tables: buyer_activity.storefront_sessions_summary_v3, merchant_sales.order_line_gmv, merchant_sales.orders

WITH 
-- Session-level buyer activity data (last 90 days)
session_metrics AS (
  SELECT
    shop_id,
    DATE(first_event_at) as date,
    
    -- Basic session counts
    COUNT(DISTINCT session_id) as total_sessions,
    COUNT(DISTINCT CASE WHEN duration_seconds >= 30 THEN session_id END) as quality_sessions,
    
    -- Engagement metrics
    SUM(page_view_count) as total_pageviews,
    AVG(page_view_count) as avg_pages_per_session,
    AVG(duration_seconds) as avg_session_duration_seconds,
    
    -- Bounce rate calculation (single page sessions)
    COUNT(DISTINCT CASE WHEN page_view_count = 1 THEN session_id END) as single_page_sessions,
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
      COUNT(DISTINCT CASE WHEN has_checkout_started THEN session_id END),
      COUNT(DISTINCT CASE WHEN has_product_added_to_cart THEN session_id END)
    ) * 100 as cart_to_checkout_rate_pct,
    
    SAFE_DIVIDE(
      COUNT(DISTINCT CASE WHEN has_checkout_completed THEN session_id END),
      COUNT(DISTINCT CASE WHEN has_checkout_started THEN session_id END)
    ) * 100 as checkout_completion_rate_pct,
    
    -- Overall conversion rate (sessions to purchase)
    SAFE_DIVIDE(
      COUNT(DISTINCT CASE WHEN has_checkout_completed THEN session_id END),
      COUNT(DISTINCT session_id)
    ) * 100 as overall_conversion_rate_pct,
    
    -- Device breakdown
    COUNT(DISTINCT CASE WHEN client_user_agent.device_type = 'Desktop' THEN session_id END) as desktop_sessions,
    COUNT(DISTINCT CASE WHEN client_user_agent.device_type = 'Mobile' THEN session_id END) as mobile_sessions,
    COUNT(DISTINCT CASE WHEN client_user_agent.device_type = 'Tablet' THEN session_id END) as tablet_sessions
    
  FROM `shopify-dw.buyer_activity.storefront_sessions_summary_v3`
  WHERE shop_id = SHOP_ID_HERE
    AND DATE(first_event_at) >= CURRENT_DATE() - 90
    AND DATE(first_event_at) < CURRENT_DATE()
  GROUP BY 1, 2
),

-- Order and GMV metrics (last 90 days) with customer data from orders table
order_metrics AS (
  SELECT
    olg.shop_id,
    DATE(olg.order_sale_created_at) as date,
    
    -- Order counts and values
    COUNT(DISTINCT olg.order_id) as total_orders,
    SUM(olg.realized_gmv_usd) as total_gmv_usd,
    SUM(olg.expected_gmv_usd) as total_expected_gmv_usd,
    
    -- Average Order Value
    SAFE_DIVIDE(SUM(olg.realized_gmv_usd), COUNT(DISTINCT olg.order_id)) as aov_usd,
    SAFE_DIVIDE(SUM(olg.expected_gmv_usd), COUNT(DISTINCT olg.order_id)) as expected_aov_usd,
    
    -- Customer metrics (from orders table)
    COUNT(DISTINCT CASE WHEN o.customer_id IS NOT NULL THEN o.customer_id END) as unique_customers,
    SAFE_DIVIDE(
      COUNT(DISTINCT olg.order_id),
      COUNT(DISTINCT CASE WHEN o.customer_id IS NOT NULL THEN o.customer_id END)
    ) as orders_per_customer
    
  FROM `shopify-dw.merchant_sales.order_line_gmv` olg
  LEFT JOIN `shopify-dw.merchant_sales.orders` o ON olg.order_id = o.order_id
  WHERE olg.shop_id = SHOP_ID_HERE
    AND DATE(olg.order_sale_created_at) >= CURRENT_DATE() - 90
    AND DATE(olg.order_sale_created_at) < CURRENT_DATE()
    AND olg.is_monetized = TRUE
    AND olg.sales_are_trusted = TRUE
    AND (o.is_test IS NULL OR o.is_test = FALSE)
    AND (o.is_cancelled IS NULL OR o.is_cancelled = FALSE)
  GROUP BY 1, 2
),

-- Combined daily metrics
daily_metrics AS (
  SELECT
    COALESCE(s.date, o.date) as date,
    COALESCE(s.shop_id, o.shop_id) as shop_id,
    
    -- Session metrics
    COALESCE(s.total_sessions, 0) as total_sessions,
    COALESCE(s.quality_sessions, 0) as quality_sessions,
    COALESCE(s.total_pageviews, 0) as total_pageviews,
    COALESCE(s.avg_pages_per_session, 0) as avg_pages_per_session,
    COALESCE(s.avg_session_duration_seconds, 0) as avg_session_duration_seconds,
    COALESCE(s.bounce_rate_pct, 0) as bounce_rate_pct,
    
    -- Funnel metrics
    COALESCE(s.sessions_with_cart_add, 0) as sessions_with_cart_add,
    COALESCE(s.sessions_with_checkout_start, 0) as sessions_with_checkout_start,
    COALESCE(s.sessions_with_purchase, 0) as sessions_with_purchase,
    
    -- Conversion rates
    COALESCE(s.session_to_cart_rate_pct, 0) as session_to_cart_rate_pct,
    COALESCE(s.cart_to_checkout_rate_pct, 0) as cart_to_checkout_rate_pct,
    COALESCE(s.checkout_completion_rate_pct, 0) as checkout_completion_rate_pct,
    COALESCE(s.overall_conversion_rate_pct, 0) as overall_conversion_rate_pct,
    
    -- Device breakdown
    COALESCE(s.desktop_sessions, 0) as desktop_sessions,
    COALESCE(s.mobile_sessions, 0) as mobile_sessions,
    COALESCE(s.tablet_sessions, 0) as tablet_sessions,
    
    -- Order metrics
    COALESCE(o.total_orders, 0) as total_orders,
    COALESCE(o.total_gmv_usd, 0) as total_gmv_usd,
    COALESCE(o.aov_usd, 0) as aov_usd,
    COALESCE(o.unique_customers, 0) as unique_customers,
    COALESCE(o.orders_per_customer, 0) as orders_per_customer
    
  FROM session_metrics s
  FULL OUTER JOIN order_metrics o ON s.date = o.date AND s.shop_id = o.shop_id
)

-- Summary metrics over the last 90 days
SELECT
  -- Period summary
  'Last 90 Days' as period,
  MIN(date) as start_date,
  MAX(date) as end_date,
  
  -- Session metrics
  SUM(total_sessions) as total_sessions,
  SUM(quality_sessions) as quality_sessions,
  SUM(total_pageviews) as total_pageviews,
  ROUND(SAFE_DIVIDE(SUM(total_pageviews), SUM(total_sessions)), 2) as avg_pages_per_session,
  ROUND(AVG(avg_session_duration_seconds), 0) as avg_session_duration_seconds,
  ROUND(SAFE_DIVIDE(
    SUM(CASE WHEN total_sessions > 0 THEN bounce_rate_pct * total_sessions END),
    SUM(total_sessions)
  ), 1) as avg_bounce_rate_pct,
  
  -- Purchase funnel
  SUM(sessions_with_cart_add) as total_sessions_with_cart_add,
  SUM(sessions_with_checkout_start) as total_sessions_with_checkout_start,
  SUM(sessions_with_purchase) as total_sessions_with_purchase,
  
  -- Conversion rates (calculated across all sessions)
  ROUND(SAFE_DIVIDE(SUM(sessions_with_cart_add), SUM(total_sessions)) * 100, 2) as session_to_cart_rate_pct,
  ROUND(SAFE_DIVIDE(SUM(sessions_with_checkout_start), SUM(sessions_with_cart_add)) * 100, 2) as cart_to_checkout_rate_pct,
  ROUND(SAFE_DIVIDE(SUM(sessions_with_purchase), SUM(sessions_with_checkout_start)) * 100, 2) as checkout_completion_rate_pct,
  ROUND(SAFE_DIVIDE(SUM(sessions_with_purchase), SUM(total_sessions)) * 100, 2) as overall_conversion_rate_pct,
  
  -- Device distribution
  ROUND(SAFE_DIVIDE(SUM(desktop_sessions), SUM(total_sessions)) * 100, 1) as desktop_sessions_pct,
  ROUND(SAFE_DIVIDE(SUM(mobile_sessions), SUM(total_sessions)) * 100, 1) as mobile_sessions_pct,  
  ROUND(SAFE_DIVIDE(SUM(tablet_sessions), SUM(total_sessions)) * 100, 1) as tablet_sessions_pct,
  
  -- Order and revenue metrics
  SUM(total_orders) as total_orders,
  ROUND(SUM(total_gmv_usd), 2) as total_gmv_usd,
  ROUND(SAFE_DIVIDE(SUM(total_gmv_usd), SUM(total_orders)), 2) as avg_order_value_usd,
  SUM(unique_customers) as total_unique_customers,
  ROUND(SAFE_DIVIDE(SUM(total_orders), SUM(unique_customers)), 2) as avg_orders_per_customer,
  
  -- Revenue per session
  ROUND(SAFE_DIVIDE(SUM(total_gmv_usd), SUM(total_sessions)), 2) as revenue_per_session_usd

FROM daily_metrics
WHERE date IS NOT NULL;
