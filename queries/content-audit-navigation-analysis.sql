-- Content Audit: Collection Navigation and Discovery Analysis
-- Purpose: Analyze collection traffic patterns and content discovery paths
-- Use Case: Content diagnostic to identify navigation optimization opportunities
-- Expected Results: 1-20 collection paths with traffic distribution metrics
-- Methodology: Map content discovery behavior vs available navigation architecture
-- Validation: Successful with Details by Tati (shop_id: 73030467733) - revealed single collection dominance

SELECT DISTINCT
  shop_id,
  collection_id,
  collection_title,
  page_path,
  COUNT(*) as page_views,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1) as traffic_percentage
FROM `shopify-dw.buyer_activity.storefront_collection_page_viewed_v1`
WHERE shop_id = [SHOP_ID] -- Replace with actual shop_id
  AND event_at >= TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 30 DAY)
GROUP BY 1, 2, 3, 4
ORDER BY page_views DESC;

-- Analysis Framework:
-- 1. Identify primary collection traffic patterns
-- 2. Assess navigation complexity vs traffic distribution
-- 3. Evaluate content discovery optimization opportunities
-- 4. Correlate collection structure with product decision-making barriers

-- Key Insights from Details by Tati:
-- - Single primary collection receives 100% of collection traffic (100,536 views)
-- - Only 3 collection paths available vs extensive theme capabilities
-- - Navigation simplification opportunity vs content categorization needs
-- - Collection architecture underutilized for product discovery optimization
