-- CRO Signals: Orders Trend (Monthly Sessions vs Orders)
-- Source: Shopify CRO Signals Looker Studio Report (Fabian's canonical query)
-- Purpose: Monthly trend comparing sessions to orders for conversion context
-- Usage: Replace 'SHOP_ID_HERE' with target shop ID
-- Returns: Monthly sessions and orders for last 2 years

WITH
  session_query AS (
  SELECT
    DATE_TRUNC(DATE(_first_event_timestamp), MONTH) AS datemonth,
    COUNT(DISTINCT(session_id)) AS sessions
  FROM
    `shopify-dw.intermediate.online_store_sessions_summary_v1`
  WHERE
    CAST(_first_event_timestamp AS DATE) >= DATE_SUB(CURRENT_DATE(), INTERVAL 730 day)
    AND CAST(shop_id AS STRING) = 'SHOP_ID_HERE'
  GROUP BY
    1),

  orders_query as (
  SELECT
    DATE_TRUNC(DATE(created_at), MONTH) AS datemonth,
    COUNT(order_id) as orders
  FROM
    `shopify-dw.merchant_sales.orders`
  WHERE
    CAST(shop_id AS STRING) = 'SHOP_ID_HERE'
    AND CAST(created_at AS DATE) >= DATE_SUB(CURRENT_DATE(), INTERVAL 730 day)
  GROUP BY
    1
  )

SELECT
  session_query.datemonth,
  IFNULL(sessions, 0) AS sessions,
  IFNULL(orders, 0) AS orders
FROM
  session_query
  LEFT JOIN orders_query USING(datemonth)
ORDER BY datemonth
;


