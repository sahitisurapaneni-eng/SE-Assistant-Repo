---
name: drive-export
description: Export technical assessments to Google Drive as Google Docs. On-demand sync maintaining local markdown as source of truth. Triggered by "export [merchant] to Drive", "create Drive doc for [merchant]", "sync [merchant] assessment to Google Drive".
---

# Drive Export Skill

Export technical assessments to Google Drive as formatted Google Docs.

**Required MCP:** `gworkspace-mcp`

---

## Execution Flow

1. **Validate:** Check technical-assessment.md exists for merchant
2. **Personal Context:** Read personal-config.md → extract Drive folder ID (from `folder_id` field)
3. **Check Existing:** Search Drive for existing technical assessment doc in `[Merchant Name]/` subfolder
4. **User Confirmation:** MANDATORY warning before rip-and-replace
5. **Convert:** Markdown → HTML (preserve all sections, tables, formatting)
6. **Upload:** Create/replace Google Doc via gworkspace-mcp
7. **Permissions:** Set Shopify-wide view access
8. **Return URL:** Report Drive document URL to user

---

## Rip-and-Replace Warning (MANDATORY)

Before executing Drive update, display this warning and require user confirmation:

```
[Drive Export] Warning: Rip-and-Replace Operation

This will COMPLETELY REPLACE the existing Google Drive document for [Merchant].

- Local markdown: SOURCE OF TRUTH
- Google Drive: Generated copy for collaboration
- Any edits in Drive will be LOST

Current Drive doc: [URL if exists]
Last modified: [timestamp if exists]

Proceed with export? [Yes] [No]
```

**User must explicitly confirm "Yes" before proceeding.**

---

## Drive Folder Structure

**Location:** Personal Drive folder from personal-config.md

```
[SE Name] SE - Opportunities/          # Root folder (ID from personal-config.md: folder_id)
└── [Merchant Name]/                   # Merchant subfolder (exact match to merchant folder name)
    └── Technical Assessment.gdoc      # Google Doc export
```

**Folder resolution:**
1. Read personal-config.md → extract `folder_id` (format: alphanumeric string)
2. Search Drive for merchant-specific subfolder (exact match to merchant folder name)
3. If merchant subfolder doesn't exist → create `[Merchant Name]/` subfolder
4. Place doc in that subfolder

**File naming:** `Technical Assessment` (folder provides merchant context)

---

## Markdown to HTML Conversion

**Preserve all template structure:**

| Markdown | HTML |
|----------|------|
| `# Header` | `<h1>Header</h1>` |
| `## Header` | `<h2>Header</h2>` |
| `### Header` | `<h3>Header</h3>` |
| `**bold**` | `<strong>bold</strong>` |
| `*italic*` | `<em>italic</em>` |
| Bullet lists | `<ul><li>Item</li></ul>` |
| Numbered lists | `<ol><li>Item</li></ol>` |
| Tables | HTML table format with `<table><tr><th>` structure |
| Links | `<a href="">text</a>` |
| Checkboxes | `- [ ]` → `☐`, `- [x]` → `☑` |

**Critical fields (⭐ markers):** Ensure prominence in HTML rendering by adding `<strong>` tags.

---

## Permissions

**Owner:** SE email from personal-config.md (read from `email` field)
**Viewers:** Domain-wide read access (anyone@shopify.com)

**gworkspace-mcp call:**
```javascript
mcp_gworkspace_share_file({
  file_id: "[doc_id]",
  permission: {
    type: "domain",
    domain: "shopify.com",
    role: "reader"
  }
})
```

---

## Error Handling Principles

- **Drive folder doesn't exist:** Create folder, continue
- **Permissions fail:** Report to user, doc still created
- **HTML conversion fails:** Show error, don't upload
- **Drive API fails:** Retry once after 5 seconds, then report error and continue
- **Markdown parse error:** Identify problematic section (tables most likely), simplify format, retry
- **Never block local workflow on Drive failures** - always report error and allow user to continue with local markdown

---

## Output

After successful export:

```
[Drive Export] Technical Assessment Exported

Merchant: [Name]
Drive URL: [https://docs.google.com/document/d/...]
Permissions: Shopify-wide view access
Last updated: [timestamp]

⚠️ Remember: Local markdown is source of truth.
Drive doc is for stakeholder collaboration only.
```

---

## gworkspace-mcp Tools Reference

**Key tools for this skill:**

- `mcp_gworkspace_search_drive` - Find existing docs by name and folder
- `mcp_gworkspace_create_file` - Create new Google Doc with HTML content
- `mcp_gworkspace_update_file` - Replace existing doc content (rip-and-replace)
- `mcp_gworkspace_write_file` - Write HTML content to doc
- `mcp_gworkspace_share_file` - Set file permissions
- `mcp_gworkspace_list_files` - List files in a specific folder

**Typical workflow:**
1. `search_drive` or `list_files` to check if doc exists
2. If exists: `update_file` to replace content
3. If not exists: `create_file` to create new doc
4. `share_file` to set Shopify-wide permissions
