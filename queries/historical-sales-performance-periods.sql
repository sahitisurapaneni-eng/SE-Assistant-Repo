-- Historical Sales Performance by Time Periods
-- Purpose: Compare sales performance across 30d, 90d, 365d periods with previous period and year-over-year analysis
-- Usage: Replace SHOP_ID_HERE with target shop ID

WITH time_periods AS (
  SELECT 
    '30 days' as period_name,
    30 as days_back,
    DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY) as start_date,
    DATE_SUB(CURRENT_DATE(), INTERVAL 60 DAY) as prev_start_date,
    DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY) as prev_end_date,
    DATE_SUB(CURRENT_DATE(), INTERVAL 395 DAY) as prev_year_start_date,
    DATE_SUB(CURRENT_DATE(), INTERVAL 365 DAY) as prev_year_end_date
  
  UNION ALL
  
  SELECT 
    '90 days' as period_name,
    90 as days_back,
    DATE_SUB(CURRENT_DATE(), INTERVAL 90 DAY) as start_date,
    DATE_SUB(CURRENT_DATE(), INTERVAL 180 DAY) as prev_start_date,
    DATE_SUB(CURRENT_DATE(), INTERVAL 90 DAY) as prev_end_date,
    DATE_SUB(CURRENT_DATE(), INTERVAL 455 DAY) as prev_year_start_date,
    DATE_SUB(CURRENT_DATE(), INTERVAL 365 DAY) as prev_year_end_date
  
  UNION ALL
  
  SELECT 
    '365 days' as period_name,
    365 as days_back,
    DATE_SUB(CURRENT_DATE(), INTERVAL 365 DAY) as start_date,
    DATE_SUB(CURRENT_DATE(), INTERVAL 730 DAY) as prev_start_date,
    DATE_SUB(CURRENT_DATE(), INTERVAL 365 DAY) as prev_end_date,
    DATE_SUB(CURRENT_DATE(), INTERVAL 730 DAY) as prev_year_start_date,
    DATE_SUB(CURRENT_DATE(), INTERVAL 365 DAY) as prev_year_end_date
),

sales_summary AS (
  SELECT 
    tp.period_name,
    
    -- Current period
    COUNT(DISTINCT CASE 
      WHEN DATE(osh.event_at) >= tp.start_date 
      THEN osh.order_id 
    END) as current_orders,
    
    SUM(CASE 
      WHEN DATE(osh.event_at) >= tp.start_date 
      THEN osh.total_sales_usd 
    END) as current_revenue_usd,
    
    SUM(CASE 
      WHEN DATE(osh.event_at) >= tp.start_date 
      THEN osh.gross_quantity 
    END) as current_units_sold,
    
    -- Previous period  
    COUNT(DISTINCT CASE 
      WHEN DATE(osh.event_at) >= tp.prev_start_date AND DATE(osh.event_at) < tp.prev_end_date
      THEN osh.order_id 
    END) as prev_orders,
    
    SUM(CASE 
      WHEN DATE(osh.event_at) >= tp.prev_start_date AND DATE(osh.event_at) < tp.prev_end_date
      THEN osh.total_sales_usd 
    END) as prev_revenue_usd,
    
    SUM(CASE 
      WHEN DATE(osh.event_at) >= tp.prev_start_date AND DATE(osh.event_at) < tp.prev_end_date
      THEN osh.gross_quantity 
    END) as prev_units_sold,
    
    -- Previous year same period
    COUNT(DISTINCT CASE 
      WHEN DATE(osh.event_at) >= tp.prev_year_start_date AND DATE(osh.event_at) < tp.prev_year_end_date
      THEN osh.order_id 
    END) as prev_year_orders,
    
    SUM(CASE 
      WHEN DATE(osh.event_at) >= tp.prev_year_start_date AND DATE(osh.event_at) < tp.prev_year_end_date
      THEN osh.total_sales_usd 
    END) as prev_year_revenue_usd,
    
    SUM(CASE 
      WHEN DATE(osh.event_at) >= tp.prev_year_start_date AND DATE(osh.event_at) < tp.prev_year_end_date
      THEN osh.gross_quantity 
    END) as prev_year_units_sold

  FROM time_periods tp
  CROSS JOIN `shopify-dw.merchant_sales.order_sales_history` osh
  WHERE osh.shop_id = SHOP_ID_HERE
    AND osh.valid_to IS NULL  -- Current state only
    AND osh.business_process = 'Order Placed'
    AND osh.is_trusted = TRUE
    -- Need to include all data for comparison periods
    AND DATE(osh.event_at) >= DATE_SUB(CURRENT_DATE(), INTERVAL 730 DAY)
  GROUP BY tp.period_name
)

SELECT 
  period_name,
  
  -- Current period metrics
  current_orders,
  current_revenue_usd,
  current_units_sold,
  CASE WHEN current_orders > 0 THEN current_revenue_usd / current_orders ELSE 0 END as current_aov_usd,
  
  -- Previous period metrics  
  prev_orders,
  prev_revenue_usd,
  prev_units_sold,
  CASE WHEN prev_orders > 0 THEN prev_revenue_usd / prev_orders ELSE 0 END as prev_aov_usd,
  
  -- Previous year metrics
  prev_year_orders,
  prev_year_revenue_usd,
  prev_year_units_sold,
  CASE WHEN prev_year_orders > 0 THEN prev_year_revenue_usd / prev_year_orders ELSE 0 END as prev_year_aov_usd,
  
  -- Growth calculations vs previous period
  CASE WHEN prev_orders > 0 THEN 
    ROUND(((current_orders - prev_orders) / prev_orders) * 100, 2) 
  ELSE NULL END as orders_growth_vs_prev_pct,
  
  CASE WHEN prev_revenue_usd > 0 THEN 
    ROUND(((current_revenue_usd - prev_revenue_usd) / prev_revenue_usd) * 100, 2) 
  ELSE NULL END as revenue_growth_vs_prev_pct,
  
  -- Growth calculations vs previous year
  CASE WHEN prev_year_orders > 0 THEN 
    ROUND(((current_orders - prev_year_orders) / prev_year_orders) * 100, 2) 
  ELSE NULL END as orders_growth_vs_prev_year_pct,
  
  CASE WHEN prev_year_revenue_usd > 0 THEN 
    ROUND(((current_revenue_usd - prev_year_revenue_usd) / prev_year_revenue_usd) * 100, 2) 
  ELSE NULL END as revenue_growth_vs_prev_year_pct

FROM sales_summary
ORDER BY 
  CASE period_name
    WHEN '30 days' THEN 1
    WHEN '90 days' THEN 2
    WHEN '365 days' THEN 3
  END
