-- Shop Identification by Domain
-- Purpose: Find shop_id and basic shop information using domain name
-- Usage: Replace 'DOMAIN_HERE' with target domain (e.g. 'detailsbytati.com')

SELECT 
  shop_id,
  name as shop_name,
  domain,
  permanent_domain,
  country_code,
  shop_currency,
  created_at as shop_created_at,
  company_name
FROM `shopify-dw.accounts_and_administration.shop_profile_current`
WHERE domain = 'DOMAIN_HERE'
  OR permanent_domain LIKE '%DOMAIN_HERE%'
  OR name LIKE '%DOMAIN_NAME%'
LIMIT 5
