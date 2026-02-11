-- Product Catalog Analysis - VERIFIED WORKING VERSION
-- Purpose: Comprehensive product catalog and variant analysis
-- Usage: Replace 'SHOP_ID_HERE' with target shop ID  
-- Tables: shopify-dw.merchandising.variants
-- Note: Schema verified 2025-10-03 - working table found

WITH variant_summary AS (
  SELECT 
    COUNT(DISTINCT product_id) as total_products,
    COUNT(*) as total_variants,
    AVG(price_local) as avg_price,
    MIN(price_local) as min_price,
    MAX(price_local) as max_price,
    COUNT(CASE WHEN option_1_value IS NOT NULL THEN 1 END) as variants_with_option1,
    COUNT(CASE WHEN option_2_value IS NOT NULL THEN 1 END) as variants_with_option2,
    COUNT(CASE WHEN option_3_value IS NOT NULL THEN 1 END) as variants_with_option3,
    COUNT(CASE WHEN compare_at_price_local IS NOT NULL AND compare_at_price_local > price_local THEN 1 END) as variants_on_sale,
    COUNT(CASE WHEN is_price_reduced THEN 1 END) as reduced_price_variants,
    COUNT(DISTINCT CASE WHEN option_1_value IS NOT NULL THEN option_1_value END) as unique_option1_values,
    COUNT(DISTINCT CASE WHEN option_2_value IS NOT NULL THEN option_2_value END) as unique_option2_values,
    COUNT(DISTINCT CASE WHEN option_3_value IS NOT NULL THEN option_3_value END) as unique_option3_values
  FROM `shopify-dw.merchandising.variants`
  WHERE shop_id = SHOP_ID_HERE
    AND NOT is_deleted
),

price_distribution AS (
  SELECT 
    CASE 
      WHEN price_local < 25 THEN 'Under $25'
      WHEN price_local BETWEEN 25 AND 50 THEN '$25-$50'
      WHEN price_local BETWEEN 51 AND 100 THEN '$51-$100'
      WHEN price_local BETWEEN 101 AND 200 THEN '$101-$200'
      ELSE 'Over $200'
    END as price_range,
    COUNT(*) as variant_count,
    COUNT(DISTINCT product_id) as product_count
  FROM `shopify-dw.merchandising.variants`
  WHERE shop_id = SHOP_ID_HERE
    AND NOT is_deleted
    AND price_local > 0
  GROUP BY 
    CASE 
      WHEN price_local < 25 THEN 'Under $25'
      WHEN price_local BETWEEN 25 AND 50 THEN '$25-$50'
      WHEN price_local BETWEEN 51 AND 100 THEN '$51-$100'
      WHEN price_local BETWEEN 101 AND 200 THEN '$101-$200'
      ELSE 'Over $200'
    END
),

product_complexity AS (
  SELECT 
    product_id,
    COUNT(*) as variants_per_product,
    MIN(price_local) as product_min_price,
    MAX(price_local) as product_max_price,
    MAX(price_local) - MIN(price_local) as price_range_width
  FROM `shopify-dw.merchandising.variants`
  WHERE shop_id = SHOP_ID_HERE
    AND NOT is_deleted
    AND price_local > 0
  GROUP BY product_id
)

SELECT 
  'CATALOG_SUMMARY' as analysis_type,
  vs.total_products,
  vs.total_variants,
  ROUND(vs.avg_price, 2) as avg_price,
  vs.min_price,
  vs.max_price,
  vs.variants_with_option1,
  vs.variants_with_option2,
  vs.variants_with_option3,
  vs.unique_option1_values,
  vs.unique_option2_values,
  vs.unique_option3_values,
  vs.variants_on_sale,
  vs.reduced_price_variants,
  ROUND(AVG(pc.variants_per_product), 2) as avg_variants_per_product,
  MAX(pc.variants_per_product) as max_variants_per_product
FROM variant_summary vs
CROSS JOIN product_complexity pc
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14

UNION ALL

SELECT 
  CONCAT('PRICE_RANGE_', price_range) as analysis_type,
  product_count as total_products,
  variant_count as total_variants,
  NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
FROM price_distribution

ORDER BY analysis_type
