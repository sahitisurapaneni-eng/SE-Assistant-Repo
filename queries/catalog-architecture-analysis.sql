-- Catalog Architecture Analysis
-- Purpose: Analyze product structure, variant complexity, and pricing strategy
-- Usage: Replace SHOP_ID_HERE with target shop ID

WITH variant_analysis AS (
  SELECT 
    p.product_id,
    p.title as product_title,
    p.type as product_type,
    p.category,
    p.vendor,
    
    v.variant_id,
    v.title as variant_title,
    v.price_local,
    v.compare_at_price_local,
    v.is_price_reduced,
    v.option_1_value,
    v.option_2_value,
    v.option_3_value,
    v.position as variant_position,
    v.created_at as variant_created_at,
    v.updated_at as variant_updated_at
    
  FROM `shopify-dw.merchandising.products` p
  INNER JOIN `shopify-dw.merchandising.variants` v ON p.product_id = v.product_id
  WHERE p.shop_id = SHOP_ID_HERE
    AND NOT p.is_deleted
    AND NOT v.is_deleted
)

SELECT 
  -- Product-level summary
  product_id,
  product_title,
  product_type,
  category,
  vendor,
  
  -- Variant count and structure
  COUNT(*) as total_variants,
  
  -- Pricing analysis
  MIN(price_local) as min_variant_price,
  MAX(price_local) as max_variant_price,
  AVG(price_local) as avg_variant_price,
  COUNT(CASE WHEN compare_at_price_local > price_local THEN 1 END) as variants_on_sale,
  
  -- Option analysis
  COUNT(DISTINCT option_1_value) as option_1_count,
  COUNT(DISTINCT option_2_value) as option_2_count,  
  COUNT(DISTINCT option_3_value) as option_3_count,
  STRING_AGG(DISTINCT option_1_value, ', ' LIMIT 10) as option_1_values,
  STRING_AGG(DISTINCT option_2_value, ', ' LIMIT 10) as option_2_values,
  STRING_AGG(DISTINCT option_3_value, ', ' LIMIT 10) as option_3_values,
  
  -- Timestamps
  MIN(variant_created_at) as first_variant_created,
  MAX(variant_updated_at) as last_variant_updated

FROM variant_analysis
GROUP BY 
  product_id, product_title, product_type, category, vendor
ORDER BY product_id
