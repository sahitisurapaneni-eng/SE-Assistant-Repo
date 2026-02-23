-- Comprehensive Catalog Analysis
-- Purpose: Complete product catalog overview including products, collections, and inventory
-- Usage: Replace SHOP_ID_HERE with target shop ID
-- Expected Results: 20-100 products with structure, collections, and inventory data
-- Methodology: Multi-dataset analysis combining products, variants, collections, and inventory

-- Product and Variant Analysis
WITH product_variant_analysis AS (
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
    p.description as product_description,
    p.handle as product_handle,
    
    -- Variant summary
    COUNT(v.variant_id) as total_variants,
    COUNT(CASE WHEN NOT v.is_deleted THEN v.variant_id END) as active_variants,
    
    -- Pricing analysis
    MIN(v.price_local) as min_price,
    MAX(v.price_local) as max_price,
    AVG(v.price_local) as avg_price,
    COUNT(CASE WHEN v.compare_at_price_local > v.price_local THEN v.variant_id END) as variants_on_sale,
    
    -- Option complexity
    COUNT(DISTINCT v.option_1_value) as option_1_count,
    COUNT(DISTINCT v.option_2_value) as option_2_count,  
    COUNT(DISTINCT v.option_3_value) as option_3_count,
    STRING_AGG(DISTINCT v.option_1_value, ', ' LIMIT 10) as option_1_values,
    STRING_AGG(DISTINCT v.option_2_value, ', ' LIMIT 10) as option_2_values,
    STRING_AGG(DISTINCT v.option_3_value, ', ' LIMIT 10) as option_3_values

  FROM `shopify-dw.merchandising.products` p
  LEFT JOIN `shopify-dw.merchandising.variants` v ON p.product_id = v.product_id
  WHERE p.shop_id = SHOP_ID_HERE
    AND NOT p.is_deleted
  GROUP BY 
    p.product_id, p.title, p.type, p.vendor, p.category, p.full_category, p.status,
    p.created_at, p.updated_at, p.is_deleted, p.is_gift_card, p.is_duplicate,
    p.description, p.handle
),

-- Inventory Analysis
inventory_summary AS (
  SELECT 
    v.product_id,
    COUNT(DISTINCT iq.inventory_group_id) as inventory_locations,
    SUM(iq.available_quantity) as total_available,
    SUM(iq.on_hand_quantity) as total_on_hand,
    SUM(iq.on_hand_quantity * v.price_local) as inventory_value,
    
    -- Stock status summary
    COUNT(CASE WHEN iq.on_hand_quantity > 0 THEN iq.variant_id END) as variants_in_stock,
    COUNT(CASE WHEN iq.on_hand_quantity = 0 THEN iq.variant_id END) as variants_out_of_stock
    
  FROM `shopify-dw.logistics.inventory_quantities` iq
  INNER JOIN `shopify-dw.merchandising.variants` v ON iq.variant_id = v.variant_id
  WHERE iq.valid_to IS NULL  -- Current inventory only
    AND iq.shop_id = SHOP_ID_HERE
    AND NOT v.is_deleted
  GROUP BY v.product_id
),

-- Collections Traffic (30-day analysis)
collections_traffic AS (
  SELECT DISTINCT
    collection_id,
    collection_title,
    COUNT(*) as collection_page_views,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1) as traffic_percentage
  FROM `shopify-dw.buyer_activity.storefront_collection_page_viewed_v1`
  WHERE shop_id = SHOP_ID_HERE
    AND event_at >= TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 30 DAY)
  GROUP BY collection_id, collection_title
  ORDER BY collection_page_views DESC
)

-- Final Results
SELECT 
  -- Product Information
  pva.product_id,
  pva.product_title,
  pva.product_type,
  pva.vendor,
  pva.category,
  pva.full_category,
  pva.status,
  pva.product_created_at,
  pva.is_gift_card,
  pva.is_duplicate,
  pva.product_description,
  pva.product_handle,
  
  -- Variant Structure
  pva.total_variants,
  pva.active_variants,
  pva.option_1_count,
  pva.option_2_count,
  pva.option_3_count,
  pva.option_1_values,
  pva.option_2_values,
  pva.option_3_values,
  
  -- Pricing Analysis
  pva.min_price,
  pva.max_price,
  ROUND(pva.avg_price, 2) as avg_price,
  pva.variants_on_sale,
  ROUND((pva.variants_on_sale * 100.0 / NULLIF(pva.active_variants, 0)), 1) as sale_percentage,
  
  -- Inventory Status
  COALESCE(inv.inventory_locations, 0) as inventory_locations,
  COALESCE(inv.total_available, 0) as total_available,
  COALESCE(inv.total_on_hand, 0) as total_on_hand,
  ROUND(COALESCE(inv.inventory_value, 0), 2) as inventory_value,
  COALESCE(inv.variants_in_stock, 0) as variants_in_stock,
  COALESCE(inv.variants_out_of_stock, 0) as variants_out_of_stock,
  
  -- Stock Status
  CASE 
    WHEN COALESCE(inv.total_on_hand, 0) > 0 THEN 'In Stock'
    WHEN COALESCE(inv.total_on_hand, 0) = 0 THEN 'Out of Stock'
    ELSE 'No Inventory Data'
  END as inventory_status

FROM product_variant_analysis pva
LEFT JOIN inventory_summary inv ON pva.product_id = inv.product_id
WHERE pva.status = 'active'  -- Focus on active products
ORDER BY 
  COALESCE(inv.inventory_value, 0) DESC,
  pva.product_created_at DESC
LIMIT 100;

-- Collections Summary (separate query result)
-- This provides the collections traffic analysis
SELECT 
  'COLLECTIONS_SUMMARY' as section_header,
  collection_id,
  collection_title,
  collection_page_views,
  traffic_percentage
FROM collections_traffic
LIMIT 20;
