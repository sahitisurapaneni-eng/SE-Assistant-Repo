-- Performance: Suspicious Traffic Detection
-- Source: Mateusz's Performance Looker Studio Report
-- Purpose: Identify bot traffic, bad connections, and suspicious ASNs impacting performance metrics
-- Usage: Set @shop_id, @DS_START_DATE (YYYYMMDD), @DS_END_DATE (YYYYMMDD) parameters
-- Returns: Event counts by date, device, page type, and bot status classification

WITH rum AS (
  SELECT
    event_date,
    device_type,
    page_type,
    CASE
      WHEN cloudflare_bot_detection_status OR REGEXP_CONTAINS(browser_family, r'(?i)(bot|crawl|headless|curl|wget|python|spider)') THEN 'Known bot'
      WHEN (next_hop_protocol NOT IN ('http/1.1', 'h2', 'h3') AND worker_start IS NULL) THEN 'Bad connection'
      WHEN asn IN ('4694', '7203', '7489', '7979', '8075', '8560', '10297', '12876', '14061', '14618', '15083', '15169', '15395', '16125', '16509', '18450', '19148', '19318', '19437', '19969', '20454', '20473', '23352', '24940', '24971', '27257', '27357', '27411', '29550', '29802', '30083', '30475', '30633', '31034', '32097', '32475', '32613', '32934', '33070', '33387', '36351', '36666', '37153', '44066', '45102', '46475', '47447', '47583', '47869', '49453', '49544', '50673', '51167', '53755', '53850', '54290', '54825', '55081', '55536', '59253', '59504', '60781', '60800', '62282', '63473', '133296', '136258', '200019', '202053', '393886', '394380', '395111', '396982', '397630', '46261', '36352', '18779', '46573', '40021', '62874', '200373', '10557', '16628', '54103', '19084', '203999', '133499', '204287', '207990', '21769', '394089', '53813', '3257', '203020', '64249', '215730') THEN 'Excluded ASN'
      WHEN asn IN ('4837', '7979', '8075', '10557', '12876', '13335', '14061', '14618', '15169', '16276', '16509', '16628', '18779', '19084', '20473', '20940', '24940', '25820', '30148', '31898', '32934', '36352', '45102', '46261', '46475', '49981', '54103', '54113', '62240', '62874', '62966', '63023', '63949', '132203', '136384', '136557', '138699', '197450', '200373', '203020', '203999', '204287', '207990', '211557', '396982', '396986') THEN 'Included suspicious ASN'
      ELSE 'Not suspicious'
    END AS bot_status,
    COUNT(*) AS events_count
  FROM
    `sdp-prd-storefronts.intermediate.perf_kit_on_unload`
  WHERE
    TRUE
    AND event_date >= PARSE_DATE('%Y%m%d', @DS_START_DATE)
    AND event_date <= PARSE_DATE('%Y%m%d', @DS_END_DATE)
    AND shop_id = SAFE_CAST(@shop_id AS INT64)
    AND time_to_first_byte >= 0
    AND paint_timing_hidden = FALSE
    AND device_type IN ('Mobile', 'Desktop')
    AND page_type IN ('product', 'collection', 'index', 'page', 'search', 'cart', 'article', '404', 'customers/login', 'customers/account', 'list-collections', 'password', 'blog', 'customers/order', 'customers/register', 'policy', 'customers/addresses', 'metaobject', 'captcha', 'customers/reset_password', 'gift_card', 'customers/activate_account')
    AND navigation_type IN ('navigate', 'back_forward', 'reload')
    AND NOT CONTAINS_SUBSTR(url, 'oseid=')
    AND NOT CONTAINS_SUBSTR(url, 'preview_theme_id=')
  GROUP BY GROUPING SETS (
    (event_date, device_type, page_type, bot_status),
    (event_date, device_type, bot_status)
  )
)
SELECT
  event_date AS date,
  INITCAP(device_type) AS device_type,
  INITCAP(REGEXP_REPLACE(COALESCE(page_type, 'All'), r'[_-]', ' ')) AS page_type,
  bot_status,
  events_count
FROM rum
ORDER BY date DESC, device_type, page_type
;


