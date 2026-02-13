-- Traffic Source Crisis Analysis
-- Purpose: Compare peak performance periods with current traffic patterns to identify acquisition issues
-- Use Case: Diagnose traffic acquisition vs conversion problems, identify what drove spikes vs what collapsed
--
-- Parameters:
--   @shop_id: The shop ID to analyze
--   @peak_date: The peak traffic day to analyze (usually found via temporal-trend-analysis.sql)
--   @recent_days: Number of recent days to average for comparison (default: 7)
--
-- Key Insights:
--   - Traffic source breakdown during peak vs current periods
--   - Identification of viral/earned media moments (direct traffic spikes)
--   - Detection of paid vs organic traffic strategies
--   - UTM campaign analysis to identify marketing activity
--   - Social platform performance comparison
--
-- Critical for identifying:
--   - Launch momentum loss patterns
--   - Systematic acquisition failures  
--   - Technical failure impact on traffic momentum
--   - Missing marketing strategy gaps

WITH peak_day_sources AS (
  SELECT 
    'PEAK_DAY' as period,
    COALESCE(referrer_channel, 'Direct/Unknown') as referrer_channel,
    COALESCE(referrer_platform, 'Other') as referrer_platform,
    COALESCE(referrer_traffic, 'Other') as referrer_traffic,
    COALESCE(utm_source, 'None') as utm_source,
    COALESCE(utm_medium, 'None') as utm_medium,
    COALESCE(utm_campaign, 'None') as utm_campaign,
    COUNT(DISTINCT session_id) as sessions,
    COUNTIF(has_checkout_completed) as orders,
    SAFE_DIVIDE(COUNTIF(has_checkout_completed), COUNT(DISTINCT session_id)) * 100 as conversion_rate
  FROM `shopify-dw.buyer_activity.storefront_sessions_summary_v3`
  WHERE shop_id = @shop_id  -- Replace with actual shop_id, e.g., 73030467733
    AND DATE(first_event_at) = @peak_date  -- Replace with peak date, e.g., '2025-09-05'
  GROUP BY referrer_channel, referrer_platform, referrer_traffic, utm_source, utm_medium, utm_campaign
  HAVING sessions >= 500  -- Focus on major sources during peak
),
recent_sources AS (
  SELECT 
    'RECENT_PERIOD' as period,
    COALESCE(referrer_channel, 'Direct/Unknown') as referrer_channel,
    COALESCE(referrer_platform, 'Other') as referrer_platform,
    COALESCE(referrer_traffic, 'Other') as referrer_traffic,
    COALESCE(utm_source, 'None') as utm_source,
    COALESCE(utm_medium, 'None') as utm_medium,
    COALESCE(utm_campaign, 'None') as utm_campaign,
    ROUND(AVG(daily_sessions), 0) as avg_daily_sessions,
    ROUND(AVG(daily_orders), 0) as avg_daily_orders,
    ROUND(AVG(daily_conversion_rate), 2) as avg_conversion_rate
  FROM (
    SELECT 
      DATE(first_event_at) as date,
      COALESCE(referrer_channel, 'Direct/Unknown') as referrer_channel,
      COALESCE(referrer_platform, 'Other') as referrer_platform,
      COALESCE(referrer_traffic, 'Other') as referrer_traffic,
      COALESCE(utm_source, 'None') as utm_source,
      COALESCE(utm_medium, 'None') as utm_medium,
      COALESCE(utm_campaign, 'None') as utm_campaign,
      COUNT(DISTINCT session_id) as daily_sessions,
      COUNTIF(has_checkout_completed) as daily_orders,
      SAFE_DIVIDE(COUNTIF(has_checkout_completed), COUNT(DISTINCT session_id)) * 100 as daily_conversion_rate
    FROM `shopify-dw.buyer_activity.storefront_sessions_summary_v3`
    WHERE shop_id = @shop_id
      AND DATE(first_event_at) >= DATE_SUB(CURRENT_DATE(), INTERVAL @recent_days DAY)
    GROUP BY 1, 2, 3, 4, 5, 6, 7
  )
  GROUP BY referrer_channel, referrer_platform, referrer_traffic, utm_source, utm_medium, utm_campaign
  HAVING avg_daily_sessions >= 5  -- Filter noise in recent data
)
SELECT * FROM peak_day_sources
UNION ALL
SELECT 
  period,
  referrer_channel,
  referrer_platform,
  referrer_traffic,
  utm_source,
  utm_medium,
  utm_campaign,
  avg_daily_sessions as sessions,
  avg_daily_orders as orders,
  avg_conversion_rate as conversion_rate
FROM recent_sources
ORDER BY period DESC, sessions DESC;

-- Sample Usage:
-- Replace @shop_id with: 73030467733 (Details by Tati)
-- Replace @peak_date with: '2025-09-05' (identified from temporal-trend-analysis.sql)
-- Replace @recent_days with: 7 for recent week comparison

-- Analysis Framework:
-- 1. Identify what drove peak traffic (organic viral vs paid campaigns)
-- 2. Measure decline by traffic source to find biggest losses  
-- 3. Check for UTM campaign activity (paid media strategy presence)
-- 4. Analyze social platform performance patterns
-- 5. Detect direct traffic spikes (viral/earned media indicators)
-- 6. Calculate source-specific conversion rates for optimization priorities
