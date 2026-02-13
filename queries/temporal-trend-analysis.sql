-- Temporal Trend Analysis for Shop Performance
-- Purpose: Identify launch patterns, traffic trajectories, and conversion consistency over time
-- Use Case: Diagnose traffic acquisition vs conversion optimization issues
-- 
-- Parameters:
--   @shop_id: The shop ID to analyze
--   @lookback_days: Number of days to analyze (default: 120)
--
-- Key Metrics:
--   - Daily sessions, orders, conversion rates
--   - Week-over-week percentage changes
--   - 7-day rolling averages for trend smoothing
--   - Peak detection patterns (spikes, troughs, normal)
--
-- Critical for identifying:
--   - Launch → cliff → plateau patterns
--   - Traffic acquisition vs conversion rate correlation
--   - Seasonal trends and momentum shifts

WITH daily_trends AS (
  SELECT 
    event_date as date,
    shop_id,
    HLL_COUNT.MERGE(sessions_hll) as sessions,
    HLL_COUNT.MERGE(visitors_hll) as visitors,
    -- Track funnel completion rates
    HLL_COUNT.MERGE(CASE WHEN has_checkout_completed THEN sessions_hll END) as completed_checkout_sessions,
    HLL_COUNT.MERGE(CASE WHEN has_checkout_started THEN sessions_hll END) as started_checkout_sessions,
    HLL_COUNT.MERGE(CASE WHEN has_product_added_to_cart THEN sessions_hll END) as cart_add_sessions
  FROM `shopify-dw.buyer_activity.daily_active_users`
  WHERE shop_id = @shop_id  -- Replace with actual shop_id, e.g., 73030467733
    AND event_date >= DATE_SUB(CURRENT_DATE(), INTERVAL @lookback_days DAY)
  GROUP BY event_date, shop_id
),
trend_analysis AS (
  SELECT 
    date,
    sessions,
    visitors,
    completed_checkout_sessions as orders,
    SAFE_DIVIDE(completed_checkout_sessions, sessions) * 100 as conversion_rate,
    -- Week-over-week changes
    LAG(sessions, 7) OVER (ORDER BY date) as sessions_7d_prior,
    LAG(completed_checkout_sessions, 7) OVER (ORDER BY date) as orders_7d_prior,
    LAG(SAFE_DIVIDE(completed_checkout_sessions, sessions) * 100, 7) OVER (ORDER BY date) as conversion_rate_7d_prior,
    -- Calculate percentage changes
    ROUND(SAFE_DIVIDE(sessions - LAG(sessions, 7) OVER (ORDER BY date), LAG(sessions, 7) OVER (ORDER BY date)) * 100, 1) as sessions_wow_change,
    ROUND(SAFE_DIVIDE(completed_checkout_sessions - LAG(completed_checkout_sessions, 7) OVER (ORDER BY date), LAG(completed_checkout_sessions, 7) OVER (ORDER BY date)) * 100, 1) as orders_wow_change,
    -- Rolling averages for trend smoothing
    AVG(sessions) OVER (ORDER BY date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) as sessions_7d_avg,
    AVG(completed_checkout_sessions) OVER (ORDER BY date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) as orders_7d_avg,
    AVG(SAFE_DIVIDE(completed_checkout_sessions, sessions) * 100) OVER (ORDER BY date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) as conversion_rate_7d_avg
  FROM daily_trends
  WHERE sessions IS NOT NULL AND sessions > 0
)
SELECT 
  date,
  sessions,
  orders,
  ROUND(conversion_rate, 2) as conversion_rate,
  sessions_7d_prior,
  orders_7d_prior,
  ROUND(conversion_rate_7d_prior, 2) as conversion_rate_7d_prior,
  sessions_wow_change as sessions_wow_change_pct,
  orders_wow_change as orders_wow_change_pct,
  ROUND(sessions_7d_avg, 0) as sessions_7d_avg,
  ROUND(orders_7d_avg, 0) as orders_7d_avg,
  ROUND(conversion_rate_7d_avg, 2) as conversion_rate_7d_avg,
  -- Peak detection flags
  CASE 
    WHEN sessions > sessions_7d_avg * 2 THEN 'HIGH_SPIKE'
    WHEN sessions < sessions_7d_avg * 0.3 THEN 'LOW_TROUGH'
    ELSE 'NORMAL'
  END as session_pattern
FROM trend_analysis
WHERE date >= DATE_SUB(CURRENT_DATE(), INTERVAL 60 DAY)
ORDER BY date DESC;

-- Sample Usage:
-- Replace @shop_id with: 73030467733 (Details by Tati)
-- Replace @lookback_days with: 120 for 4-month analysis

-- Analysis Framework:
-- 1. Identify peak sessions day for launch patterns
-- 2. Look for cliff patterns (>50% session drops)
-- 3. Analyze conversion rate consistency during traffic changes
-- 4. Week-over-week trends for momentum assessment
-- 5. Rolling averages to filter noise from real trends
