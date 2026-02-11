-- Content Audit: Theme Architecture and Template Analysis
-- Purpose: Analyze theme template structure and content modularity capabilities
-- Use Case: Content diagnostic to assess available vs utilized content architecture
-- Expected Results: 100-1000+ template files with folder breakdown and update patterns
-- Methodology: Map theme capabilities against actual content utilization
-- Validation: Successful with Details by Tati (shop_id: 73030467733) - revealed 790 templates vs minimal utilization

SELECT 
  tt.theme_instance_id,
  tt.filename,
  tt.folder,
  COUNT(*) as template_count,
  MAX(tt.updated_at) as last_updated,
  tp.is_published
FROM `shopify-dw.merchandising.theme_templates_v1` tt
LEFT JOIN `shopify-dw.merchandising.theme_publications_v1` tp 
  ON tt.theme_instance_id = tp.theme_instance_id
WHERE tt.shop_id = [SHOP_ID] -- Replace with actual shop_id
  AND tt.is_deleted = FALSE
GROUP BY 1, 2, 3, 6
ORDER BY tp.is_published DESC, tt.folder, tt.filename;

-- Analysis Framework:
-- 1. Count templates by folder type (sections, snippets, blocks, templates, locales)
-- 2. Assess content modularity and personalization capabilities
-- 3. Identify recent updates and active development patterns
-- 4. Correlate theme complexity with content strategy limitations

-- Key Insights from Details by Tati:
-- - 790 total templates (221 sections, 155 snippets, 34 blocks, 120 templates)
-- - 239 localization files (52+ language support ready)
-- - Extensive content modularity available but not utilized for traffic segmentation
-- - Theme architecture supports content personalization opportunities
