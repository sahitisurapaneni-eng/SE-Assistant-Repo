-- Merchant App Ecosystem Analysis - VERIFIED WORKING VERSION
-- Purpose: Get complete app ecosystem data for individual shops
-- Usage: Replace 'SHOP_ID_HERE' with target shop ID
-- Tables: shopify-dw.apps_and_developers.app_active_shop_install_state + apps
-- Note: Schema verified 2025-10-03 - use this version for future app audits

SELECT 
  install.api_client_id,
  apps.app_name,
  apps.distribution_model,
  apps.is_shopify_developed,
  apps.is_published,
  CASE 
    WHEN install.is_active_shop_installed THEN 'Active'
    ELSE 'Inactive'
  END as status,
  apps.created_at as app_created_date,
  -- App categorization
  CASE 
    WHEN apps.is_shopify_developed THEN 'Shopify Built-in'
    WHEN apps.distribution_model = 'public' THEN 'App Store Public'
    WHEN apps.distribution_model = 'merchant_custom' THEN 'Merchant Custom'
    WHEN apps.distribution_model = 'partner_custom' THEN 'Partner Custom'
    ELSE 'Other'
  END as app_category
FROM `shopify-dw.apps_and_developers.app_active_shop_install_state` install
JOIN `shopify-dw.apps_and_developers.apps` apps 
  ON install.api_client_id = apps.api_client_id
WHERE install.shop_id = SHOP_ID_HERE
  AND install.is_active_shop_installed = TRUE
  AND NOT apps.is_deleted
ORDER BY apps.created_at DESC
