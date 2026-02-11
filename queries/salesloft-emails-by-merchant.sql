-- Salesloft Emails by Merchant
-- Purpose: Retrieve team-wide email correspondence for a merchant via Salesforce Account linkage
-- Usage: Replace [ACCOUNT_ID], [DOMAIN], [MERCHANT_NAME] with merchant context
-- Tables: shopify-dw.intermediate.salesforce_activities_v2
-- Date Range: Replace [START_DATE] and [END_DATE] with case temporal boundaries
--
-- Note: Captures all emails from team members with Salesloft Gmail integration enabled
-- Coverage: Automatic sync of merchant emails (internal shopify.com excluded by team settings)
-- Body Content: Full email bodies (up to ~7KB) with complete thread history in description field
--
-- CRITICAL: Uses OR pattern to catch both properly-linked emails (account_id populated)
-- AND unlinked emails (account_id NULL) via domain/subject matching
-- Why: Some merchant emails have NULL account_id due to Salesloft sync timing/configuration

SELECT
  activity_id,
  activity_date,
  created_date,
  subject,
  description AS email_body,  -- Full content with thread history (15-17KB typical)
  salesloft_type,  -- Email, Reply, Sent Email
  account_id,
  opportunity_id,
  contact_id,
  lead_id,
  owner_id,  -- Salesforce user who owns the activity
  creator_id,  -- Salesforce user who created the activity
  salesloft_cadence_name,  -- If part of automated sequence
  status
FROM `shopify-dw.intermediate.salesforce_activities_v2`
WHERE 1=1
  -- Merchant linkage: Catches BOTH properly-linked AND unlinked emails
  AND (
    account_id = '[ACCOUNT_ID]'  -- Properly linked emails (account_id populated)
    OR (
      activity_type = 'Email'
      AND (
        LOWER(description) LIKE '%[DOMAIN]%'  -- Email to/from merchant domain
        OR LOWER(subject) LIKE '%[MERCHANT_NAME]%'  -- Subject mentions merchant
      )
    )
  )
  
  -- Email activities only (exclude calls, meetings, tasks)
  AND activity_type = 'Email'
  
  -- Case temporal boundaries (from case README)
  AND DATE(activity_date) >= '[START_DATE]'  -- Case start date
  AND DATE(activity_date) <= COALESCE(DATE('[END_DATE]'), CURRENT_DATE())  -- Case end date or present
  
  -- Exclude deleted activities
  AND COALESCE(status, 'active') != 'deleted'

ORDER BY activity_date DESC

