-- App Audit - Canonical Query
-- Source: Validated working query (most reliable for app ecosystem analysis)
-- Purpose: Complete app installation audit with usage metrics and billing data
-- Usage: Update DECLARE shop_id_param value at top of query
-- Returns: All installed public apps with permissions, usage, and billing

-- Set shop_id parameter once here
DECLARE shop_id_param INT64 DEFAULT SHOP_ID_HERE;

WITH current_app_installs AS (
  -- Get currently installed apps for the specified shop
  SELECT
    api_client_id,
    shop_id,
    event_timestamp as last_permission_change
  FROM (
    SELECT
      api_client_id,
      shop_id,
      event_timestamp,
      permission_state,
      permission_is_granted,
      ROW_NUMBER() OVER (PARTITION BY api_client_id, shop_id ORDER BY event_timestamp DESC) as rn
    FROM `shopify-dw.intermediate.app_install_permission_state_events_v1`
    WHERE shop_id = shop_id_param
  )
  WHERE rn = 1  -- Get only the most recent event for each app
    AND permission_is_granted = TRUE  -- Only show apps where permissions are currently granted
),

-- Get recent month billing data
recent_billing AS (
  SELECT
    shop_id,
    api_client_id,
    SUM(amount_usd) as recent_month_billing_usd
  FROM `shopify-dw.intermediate.partner_billings`
  WHERE category = 'Application fees'
    AND DATE(billing_created_at) >= DATE_TRUNC(CURRENT_DATE(), MONTH) - INTERVAL 1 MONTH
    AND DATE(billing_created_at) < DATE_TRUNC(CURRENT_DATE(), MONTH)
    AND shop_id = shop_id_param
  GROUP BY 1, 2
),

-- Get lifetime billing data
lifetime_billing AS (
  SELECT
    shop_id,
    api_client_id,
    SUM(amount_usd) as lifetime_billing_usd
  FROM `shopify-dw.intermediate.partner_billings`
  WHERE category = 'Application fees'
    AND shop_id = shop_id_param
  GROUP BY 1, 2
),

-- Get app usage data from the last 28 days
app_usage AS (
  SELECT
    api_client_id,
    shop_id,
    -- Sum up all relevant usage metrics
    SUM(admin_rest_api_requests_count) as api_requests_28d,
    SUM(admin_graphql_requests_count) as graphql_requests_28d,
    SUM(webhook_successful_deliveries_count) as webhook_deliveries_28d,
    SUM(embedded_app_load_count) as app_loads_28d
  FROM `shopify-dw.apps_and_developers.api_client_usage_daily_v1`
  WHERE shop_id = shop_id_param
    AND date >= CURRENT_DATE() - 28
  GROUP BY 1, 2
),

-- Create a CTE with all data and add alphabetical numbering
app_data_with_numbering AS (
  SELECT
    -- Add count column based on alphabetical order of app name
    ROW_NUMBER() OVER (ORDER BY a.app_name ASC) as app_count,

    -- App details
    a.app_name,
    ca.last_permission_change,

    -- App characteristics - only public information
    a.is_embedded,
    a.is_public,
    a.is_sales_channel,
    a.is_shopify_developed,

    -- App usage in last 28 days - only the merchant's own data
    COALESCE(usage.api_requests_28d, 0) as api_requests_28d,
    COALESCE(usage.graphql_requests_28d, 0) as graphql_requests_28d,
    COALESCE(usage.webhook_deliveries_28d, 0) as webhook_deliveries_28d,
    COALESCE(usage.app_loads_28d, 0) as app_loads_28d,

    -- Billing information - only what this merchant has paid
    COALESCE(rb.recent_month_billing_usd, 0) as recent_month_billing_usd,
    COALESCE(lb.lifetime_billing_usd, 0) as lifetime_billing_usd

  FROM current_app_installs ca
  JOIN `shopify-dw.apps_and_developers.apps_v2` a
    ON ca.api_client_id = a.api_client_id
  LEFT JOIN recent_billing rb
    ON ca.api_client_id = rb.api_client_id AND ca.shop_id = rb.shop_id
  LEFT JOIN lifetime_billing lb
    ON ca.api_client_id = lb.api_client_id AND ca.shop_id = lb.shop_id
  LEFT JOIN app_usage usage
    ON ca.api_client_id = usage.api_client_id AND ca.shop_id = usage.shop_id
  WHERE a.is_public = TRUE
    AND a.publication_state != 'draft'
)

-- Sort the final output by lifetime billing
SELECT
  *
FROM app_data_with_numbering
ORDER BY lifetime_billing_usd DESC, app_name ASC
;


