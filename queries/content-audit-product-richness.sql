-- Content Audit: Product Content Richness Analysis
-- Purpose: Evaluate product description depth and categorization for content strategy optimization
-- Use Case: Content diagnostic to identify content utilization gaps and messaging opportunities
-- Expected Results: 3-50 products with description length/richness metrics
-- Methodology: Analyze available content depth vs utilized content in messaging hierarchy
-- Validation: Successful with Details by Tati (shop_id: 73030467733) - revealed 4,800+ char descriptions underutilized

SELECT 
  product_id,
  title,
  handle,
  description,
  category,
  full_category,
  type,
  vendor,
  status,
  created_at,
  updated_at,
  -- Content richness metrics
  LENGTH(description) as description_length,
  CASE 
    WHEN description IS NULL OR TRIM(description) = '' THEN 'No Description'
    WHEN LENGTH(description) < 100 THEN 'Brief'
    WHEN LENGTH(description) < 500 THEN 'Medium'
    ELSE 'Detailed'
  END as description_richness,
  CASE 
    WHEN category IS NOT NULL THEN 'Categorized'
    ELSE 'Uncategorized'
  END as categorization_status,
  CASE 
    WHEN type IS NOT NULL THEN 'Has Custom Type'
    ELSE 'No Custom Type'
  END as custom_type_status
FROM `shopify-dw.merchandising.products_v6`
WHERE shop_id = [SHOP_ID] -- Replace with actual shop_id
  AND is_deleted = FALSE
ORDER BY created_at DESC;

-- Key Insights from Details by Tati:
-- - 3 products with 4,594-5,091 character descriptions (highly detailed)
-- - All properly categorized as "Makeup Brushes"
-- - Rich content available but underutilized in homepage messaging
-- - Content depth could address decision paralysis and conversion barriers
