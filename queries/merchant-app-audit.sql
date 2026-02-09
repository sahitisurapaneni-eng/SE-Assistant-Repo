-- Enhanced Merchant-Facing App Audit Query with Deduplication & Dev/Partner Classification
-- Gets actual merchant-installable apps excluding Shopify internal system services
-- UPDATED: Includes deduplication and dev vs partner app categorization
-- Tested and validated for Details by Tati (shop_id: 73030467733) and Dr. Squatch (shop_id: 27577843817)

WITH current_permissions AS (
  SELECT DISTINCT
    api_client_id,
    shop_id,
    valid_from as installed_at
  FROM `shopify-dw.apps_and_developers.app_permission_state_history_v1`
  WHERE shop_id = @shop_id  -- Replace with target shop ID
    AND is_granted = TRUE
    AND valid_to IS NULL  -- Currently active permissions
),

app_data AS (
  SELECT 
    cp.api_client_id,
    a.app_name,
    a.app_display_name,
    a.app_store_app_name,
    a.distribution_model,
    a.is_shopify_developed,
    a.is_embedded,
    a.is_sales_channel,
    a.is_public,
    a.is_published,
    a.publication_state,
    DATE(cp.installed_at) as installation_date,
    CASE 
      WHEN a.is_sales_channel = TRUE THEN 'Sales Channel'
      WHEN a.is_shopify_developed = FALSE THEN 'Third-Party App'
      WHEN a.is_shopify_developed = TRUE AND a.is_published = TRUE THEN 'Published Shopify App'
      ELSE 'Internal System Service'
    END as app_type_classification,
    -- Extract base app name for deduplication (removes API client ID suffix)
    REGEXP_EXTRACT(a.app_display_name, r'^([^(]+)') as base_app_name,
    -- Merchant-facing categorization (sales channels prioritized)
    CASE 
      WHEN a.is_sales_channel = TRUE THEN 'Sales Channel'
      WHEN a.distribution_model IN ('merchant_custom', 'partner_custom') THEN 'Dev/Engineering App'
      WHEN a.distribution_model = 'public' AND a.is_published = TRUE THEN 'Published Partner App'
      ELSE 'Other'
    END as merchant_facing_category,
    t.category_names,
    t.subcategory_names,
    t.tag_names,
    -- Rank for deduplication on base app name, prefer most recent installation
    ROW_NUMBER() OVER (PARTITION BY REGEXP_EXTRACT(a.app_display_name, r'^([^(]+)') ORDER BY cp.installed_at DESC) as app_rank
  FROM current_permissions cp
  LEFT JOIN `shopify-dw.apps_and_developers.apps_v2` a 
    ON cp.api_client_id = a.api_client_id
  LEFT JOIN `shopify-dw.apps_and_developers.app_taxonomy_classifications_v1` t 
    ON cp.api_client_id = t.api_client_id
  WHERE NOT COALESCE(a.is_deleted, FALSE)
    -- CRITICAL FILTER: Include only merchant-facing apps
    AND (
      a.is_sales_channel = TRUE  -- Sales channels are merchant-facing
      OR a.is_shopify_developed = FALSE  -- Third-party apps are merchant-installed
      OR (a.is_shopify_developed = TRUE AND a.is_published = TRUE)  -- Published Shopify apps are merchant-installable
    )
)

-- Deduplicated results by base app name
SELECT 
  api_client_id,
  app_name,
  app_display_name,
  app_store_app_name,
  distribution_model,
  is_shopify_developed,
  is_embedded,
  is_sales_channel,
  installation_date,
  app_type_classification,
  merchant_facing_category,
  base_app_name,
  category_names,
  subcategory_names,
  tag_names
FROM app_data
WHERE app_rank = 1  -- Only one instance per base app name
ORDER BY merchant_facing_category, base_app_name;

-- USAGE NOTES:
-- 1. Replace @shop_id with actual shop ID
-- 2. Includes deduplication for apps with multiple API client IDs (e.g., Point of Sale, ReCharge)
-- 3. Excludes 37+ Shopify internal system services
-- 4. Categorizes as: Sales Channel, Published Partner App, Dev/Engineering App, Other
-- 5. Returns base_app_name for clean deduplication logic
-- 6. Includes app taxonomy for detailed categorization analysis

-- VALIDATION RESULTS:
-- Details by Tati (shop_id: 73030467733): 17 apps vs 54 with incorrect filter
-- Dr. Squatch (shop_id: 27577843817): 88 apps (50 merchant-facing + 22 dev + 14 sales + 2 other)
-- Deduplication removes logical duplicates (Point of Sale, ReCharge, etc.)

-- MERCHANT-FACING CATEGORIES:
-- Published Partner App: Apps merchants see and manage in admin (~10-50 typical range)
-- Dev/Engineering App: Custom/backend integrations (merchant_custom, partner_custom)
-- Sales Channel: Omnichannel selling platforms
-- Other: Edge cases (delisted apps, draft status, etc.)
