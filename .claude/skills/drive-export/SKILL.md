---
name: drive-export
description: Export technical assessments or Vetted Technical Plans (VTPs) to Google Drive as Google Docs. On-demand sync maintaining local markdown as source of truth. Triggered by "export [merchant] to Drive", "create Drive doc for [merchant]", "sync [merchant] assessment to Google Drive", "export VTP for [merchant]", "export VTP to Drive", "sync VTP to Drive".
---

# Drive Export Skill

Export technical assessments and Vetted Technical Plans (VTPs) to Google Drive as formatted Google Docs.

**Required MCP:** `gworkspace-mcp`

**Supported documents:**

| Document | Local file | Drive file name |
|---|---|---|
| Technical Assessment | `technical-assessment.md` | `Technical Assessment` |
| Vetted Technical Plan | `vetted-technical-plan.md` | `Vetted Technical Plan` |

**Document type detection:**
- "export VTP", "export vetted technical plan" → VTP
- "export assessment", "export technical assessment" → Technical Assessment
- Ambiguous → ask: `[Drive Export] Which document? (A)ssessment or (V)TP?`

---

## Execution Flow

1. **Detect document type:** Determine whether to export Technical Assessment or VTP (see detection above)
2. **Validate:** Check that the target markdown file exists for the merchant
3. **Personal Context:** Read personal-config.md → extract Drive folder ID (from `folder_id` field)
4. **Check Existing:** Search Drive for existing doc in `[Merchant Name]/` subfolder
5. **User Confirmation:** MANDATORY warning before rip-and-replace
6. **Convert:** Markdown → HTML (preserve all sections, tables, formatting)
7. **Upload:** Create/replace Google Doc via gworkspace-mcp
8. **Permissions:** Set Shopify-wide view access
9. **Return URL:** Report Drive document URL to user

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
    ├── Technical Assessment.gdoc      # Technical assessment export
    └── Vetted Technical Plan.gdoc     # VTP export
```

**Folder resolution:**
1. Read personal-config.md → extract `folder_id` (format: alphanumeric string)
2. Search Drive for merchant-specific subfolder (exact match to merchant folder name)
3. If merchant subfolder doesn't exist → create `[Merchant Name]/` subfolder
4. Place doc in that subfolder

**File naming:** Document type provides the file name; folder provides merchant context
- Technical Assessment → `Technical Assessment`
- Vetted Technical Plan → `Vetted Technical Plan`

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
[Drive Export] [Technical Assessment / Vetted Technical Plan] Exported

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
