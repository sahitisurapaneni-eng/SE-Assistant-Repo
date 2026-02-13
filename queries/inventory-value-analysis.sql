-- Inventory Value Analysis
-- Purpose: Comprehensive inventory analysis with financial impact
-- Usage: Replace SHOP_ID_HERE with target shop ID

SELECT 
  iq.variant_id,
  v.title as variant_title,
  v.price_local,
  v.option_1_value,
  v.option_2_value,
  v.option_3_value,
  p.title as product_title,
  p.category,
  
  -- Inventory quantities
  COUNT(DISTINCT iq.inventory_group_id) as locations_count,
  SUM(iq.available_quantity) as total_available,
  SUM(iq.reserved_quantity) as total_reserved,
  SUM(iq.committed_quantity) as total_committed,
  SUM(iq.on_hand_quantity) as total_on_hand,
  
  -- Financial analysis
  SUM(iq.on_hand_quantity) * v.price_local as inventory_value_on_hand,
  SUM(iq.available_quantity) * v.price_local as inventory_value_available,
  
  -- Stock efficiency metrics
  CASE 
    WHEN SUM(iq.on_hand_quantity) > 0 THEN 'In Stock'
    WHEN SUM(iq.on_hand_quantity) = 0 THEN 'Out of Stock'
    ELSE 'No Inventory Data'
  END as inventory_status,
  
  -- Inventory distribution
  MAX(iq.available_quantity) as max_location_stock,
  MIN(iq.available_quantity) as min_location_stock,
  AVG(iq.available_quantity) as avg_location_stock

FROM `shopify-dw.logistics.inventory_quantities` iq
INNER JOIN `shopify-dw.merchandising.variants` v 
  ON iq.variant_id = v.variant_id
INNER JOIN `shopify-dw.merchandising.products` p
  ON v.product_id = p.product_id
WHERE iq.valid_to IS NULL  -- Current inventory only
  AND iq.shop_id = SHOP_ID_HERE
  AND NOT v.is_deleted
  AND NOT p.is_deleted
GROUP BY 
  iq.variant_id, v.title, v.price_local, 
  v.option_1_value, v.option_2_value, v.option_3_value,
  p.title, p.category
ORDER BY inventory_value_on_hand DESC
