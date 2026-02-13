-- CRO Signals: Site Search Analysis (Last 90 Days)
-- Source: Shopify CRO Signals Looker Studio Report (Fabian's canonical query)
-- Purpose: Analyze search queries, result counts, and search frequency
-- Usage: Replace 'SHOP_ID_HERE' with target shop ID
-- Returns: Search queries ordered by frequency with result counts

SELECT
  original_query,
  returned_results,
  COUNT(*) as frequency
FROM
  `sdp-prd-discovery-experience.mart.reportify_search_online_searches`
WHERE
  CAST(shop_id AS STRING) = 'SHOP_ID_HERE'
  AND CAST(search_happened_at AS DATE) >= DATE_ADD(CURRENT_DATE(), INTERVAL - 90 DAY)
GROUP BY
  1,2
ORDER BY
  3 DESC
;


