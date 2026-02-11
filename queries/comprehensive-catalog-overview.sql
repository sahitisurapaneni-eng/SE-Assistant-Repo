-- Comprehensive Product Catalog Overview
-- Purpose: Complete product and variant analysis with pricing and structure
-- Usage: Replace SHOP_ID_HERE with target shop ID

SELECT 
  p.product_id,
  p.title as product_title,
  p.type as product_type,
  p.vendor,
  p.category,
  p.full_category,
  p.status,
  p.created_at as product_created_at,
  p.updated_at as product_updated_at,
  p.is_deleted as product_deleted,
  p.is_gift_card,
  p.is_duplicate,
  p.source_product_id,
  
  -- Variant details
  COUNT(v.variant_id) as total_variants,
  COUNT(CASE WHEN NOT v.is_deleted THEN v.variant_id END) as active_variants,
  
  -- Pricing analysis
  MIN(v.price_local) as min_price,
  MAX(v.price_local) as max_price,
  AVG(v.price_local) as avg_price,
  COUNT(CASE WHEN v.compare_at_price_local > v.price_local THEN v.variant_id END) as variants_on_sale,
  
  -- Option structure
  STRING_AGG(DISTINCT v.option_1_value, ', ' LIMIT 20) as option_1_values,
  STRING_AGG(DISTINCT v.option_2_value, ', ' LIMIT 20) as option_2_values,
  STRING_AGG(DISTINCT v.option_3_value, ', ' LIMIT 20) as option_3_values

FROM `shopify-dw.merchandising.products` p
LEFT JOIN `shopify-dw.merchandising.variants` v ON p.product_id = v.product_id
WHERE p.shop_id = SHOP_ID_HERE
GROUP BY 
  p.product_id, p.title, p.type, p.vendor, p.category, p.full_category, p.status,
  p.created_at, p.updated_at, p.is_deleted, p.is_gift_card, p.is_duplicate, p.source_product_id
ORDER BY p.created_at DESC
LIMIT 50
