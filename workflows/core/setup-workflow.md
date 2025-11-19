# SE Assistant Setup & Migration Workflow

**Version:** 1.0  
**Last Updated:** November 17, 2025  
**Purpose:** Automated setup and migration for SE Assistant v8.3.1 (handles new users and all previous versions)

---

## 🚀 Quick Start

**Copy-paste this prompt into Cursor:**

```
Read the setup workflow from https://github.com/shopify-playground/se-assistant/blob/main/workflows/core/setup-workflow.md and execute the setup/migration workflow as instructed. Detect if I'm a new user or existing user, then follow the appropriate path.
```

That's it! The workflow below will guide the rest.

---

## Workflow Overview

This workflow handles:
- ✅ **New installations** - Fresh setup from scratch
- ✅ **Version updates** - Upgrade any old version to v8.3.1
- ✅ **Folder migration** - Convert old structure to new v8.3.1 structure
- ✅ **Zero data loss** - All files preserved during migration
- ✅ **MCP validation** - Test all connections and report status

---

## Phase 1: Detection & Assessment

### 1.1 Check for Existing Installation

**Search for:**
- `se-assistant.mdc` (check `.cursor/rules/` and workspace root)
- `personal-config.md` (workspace root)
- Agent files: `account-manager.mdc`, `se-coach.mdc`, `solutions-architect.mdc`, `setup-handler.mdc`, `editor-shoppy.mdc`

**Determine:**
- **New user**: No `se-assistant.mdc` found anywhere
- **Existing user**: `se-assistant.mdc` found (extract version from file if possible)

**Report to user:**
```
Detected: [New Installation / Existing Installation v?.?.?]
```

---

### 1.2 Assess Merchant Folder Structure

**If `merchants/` folder exists:**

For each merchant folder, check structure:

**✅ New v8.3.1 structure (CORRECT):**
```
merchants/[merchant]/
├── briefing-document.md          # ROOT level
├── discovery-assessment.md       # ROOT level
├── technical-assessment.md       # ROOT level (if exists)
└── raw-files/
```

**❌ Old structure (NEEDS MIGRATION):**
```
merchants/[merchant]/
├── pre-sales/
│   ├── briefing-document.md
│   └── discovery-assessment.md
├── post-sales/
└── raw-files/
```

**Report to user:**
```
Merchant Folders Found: [N]
- Already on v8.3.1: [N] merchants
- Need migration: [N] merchants
```

---

## Phase 2: Installation/Update Path

### Path A: NEW INSTALLATION

**If no existing SE Assistant found:**

#### 2A.1 Install Repository Structure

**Required directories:**
```
[workspace]/
├── .cursor/
│   └── rules/
│       ├── se-assistant.mdc
│       └── agents/
│           ├── account-manager.mdc
│           ├── se-coach.mdc
│           ├── solutions-architect.mdc
│           ├── setup-handler.mdc
│           └── editor-shoppy.mdc
├── merchants/
├── templates/
│   ├── briefing-document-template.md
│   ├── technical-assessment-template.md
│   ├── launch-plan-template.md
│   └── personal-config-template.md
├── workflows/
│   ├── core/
│   └── reference/
├── personal-config.md
├── README.md
├── CHANGELOG.md
└── V8-RELEASE-SUMMARY.md
```

**Instructions:**
1. Pull latest SE Assistant rules from GitHub main branch
2. Create directory structure as shown above
3. Copy all agent files to `.cursor/rules/`
4. Copy all templates to `templates/`
5. Copy all workflow files to `workflows/`
6. Copy documentation files to workspace root

**Report progress:**
```
✅ Installed se-assistant.mdc (v8.3.1)
✅ Installed 5 agent files
✅ Created merchants/ directory
✅ Installed 4 templates
✅ Installed workflow files
```

---

#### 2A.2 Run Interactive Setup

**Load setup-handler.mdc agent:**

The setup-handler will:
1. Welcome user and explain process
2. Auto-fetch Salesforce UserId via revenue-mcp
3. Auto-detect current quarter dates
4. Ask conversational questions:
   - Your role (SE/AE/other)
   - AE partner names
   - Timezone
   - Google Drive folder ID
5. Generate `personal-config.md` (gitignored)
6. (Optional) Offer to install MCP troubleshooting aliases

**See:** `.cursor/rules/agents/setup-handler.mdc` for full workflow

**Expected output:**
```
✅ Generated personal-config.md
   - Salesforce UserId: [auto-fetched]
   - Current Quarter: [auto-detected]
   - AE Partners: [user provided]
   - Timezone: [user provided]
```

---

#### 2A.3 Skip to Phase 4 (Validation)

New installations skip Phase 3 (no merchants to migrate).

---

### Path B: EXISTING INSTALLATION

**If existing SE Assistant found:**

#### 2B.1 Backup Current Configuration

**Preserve existing data:**
```bash
# Create backup of personal-config.md
personal-config.md → personal-config.backup.[timestamp].md
```

**Report:**
```
✅ Backed up personal-config.md
```

---

#### 2B.2 Update SE Assistant Files

**Replace with latest versions:**
- `.cursor/rules/se-assistant.mdc` → v8.3.3
- `.cursor/rules/agents/account-manager.mdc` → latest
- `.cursor/rules/agents/se-coach.mdc` → latest
- `.cursor/rules/agents/solutions-architect.mdc` → latest
- `.cursor/rules/agents/setup-handler.mdc` → latest
- `.cursor/rules/agents/editor-shoppy.mdc` → latest (NEW in v8.3.1)

**Update supporting files:**
- `templates/` → All templates updated
- `workflows/` → All workflows updated
- Root documentation (README.md, CHANGELOG.md, V8-RELEASE-SUMMARY.md)

**Report:**
```
✅ Updated se-assistant.mdc to v8.3.1
✅ Updated 5 agent files
✅ Updated templates
✅ Updated workflows
✅ Updated documentation
```

---

#### 2B.3 Restore Personal Configuration

**Restore from backup:**
```bash
personal-config.backup.[timestamp].md → personal-config.md
```

**Validate structure:**
- Check if structure matches current template
- If outdated: Prompt user to run setup-handler for migration

**Report:**
```
✅ Restored personal-config.md from backup
[If outdated: ⚠️ Config structure outdated - recommend running setup-handler]
```

---

#### 2B.4 Check Merchant Folder Location

**Verify merchants folder at workspace root:**

**Correct location:**
```
[workspace]/merchants/
```

**Incorrect location (old versions):**
```
[workspace]/.cursor/merchants/
```

**If incorrect location found:**
1. Move entire `merchants/` directory to workspace root
2. Preserve all contents
3. Report: `✅ Moved merchants/ to workspace root`

---

#### 2B.5 Proceed to Phase 3 (Migration)

Existing installations continue to merchant folder migration.

---

## Phase 3: Merchant Folder Migration

**Only runs for existing installations with merchants**

### 3.1 Migration Strategy

**Core principle:** ZERO DATA LOSS

- ✅ **NEVER delete files** - only move and preserve
- ✅ Old files moved to `raw-files/documents/[filename]-old.md`
- ✅ Old folders archived to `raw-files/[folder]-archive/`
- ✅ New files created from fresh MCP sync data
- ✅ Empty folders removed (only if truly empty)

---

### 3.2 Per-Merchant Migration Workflow

**For each merchant folder:**

#### Step 1: Detect Structure

Check for `briefing-document.md` location:
- **At root level** → Already v8.3.1, skip migration
- **In `pre-sales/`** → Old structure, needs migration

**Report:**
```
Checking [merchant]... [✅ v8.3.1 / ⚠️ Needs migration]
```

---

#### Step 2: Preserve Existing Files

**If migration needed, move old files:**

**Core files:**
```bash
# Move old core files to archives
pre-sales/briefing-document.md → raw-files/documents/briefing-document-old.md
pre-sales/discovery-assessment.md → raw-files/documents/discovery-assessment-old.md
pre-sales/technical-assessment.md → raw-files/documents/technical-assessment-old.md
```

**Folders:**
```bash
# Move old folders to archives
post-sales/ → raw-files/post-sales-archive/
raw-files/case-notes/ → raw-files/documents/case-notes-archive/
raw-files/handoff-docs/ → raw-files/documents/handoff-docs-archive/
```

**Report progress:**
```
📦 Preserving old files for [merchant]:
   - Moved briefing-document.md to raw-files/documents/
   - Moved discovery-assessment.md to raw-files/documents/
   - Archived post-sales/ folder
```

---

#### Step 3: Trigger Full Merchant Sync

**Load account-manager.mdc agent:**

Execute full merchant context sync (see `merchant-sync-protocol.md`):
1. Fetch latest from revenue-mcp (Salesforce opportunity/case data)
2. Fetch latest from gworkspace-mcp (emails, Drive docs)
3. Fetch latest from playground-slack-mcp (Slack conversations)
4. Create NEW files at root level:
   - `briefing-document.md` (root level, fresh data)
   - `discovery-assessment.md` (root level, fresh data)
   - `technical-assessment.md` (root level, if opportunity exists)

**Report progress:**
```
🔄 Syncing [merchant] from MCPs...
   ✅ Fetched Salesforce data
   ✅ Fetched Gmail threads
   ✅ Fetched Slack conversations
   ✅ Fetched Drive documents
   ✅ Created briefing-document.md (root level)
   ✅ Created discovery-assessment.md (root level)
   ✅ Updated raw-files/
```

---

#### Step 4: Clean Up Empty Folders

**Remove empty folders only:**
```bash
# Only if empty after migration
rm -rf pre-sales/ (if empty)
rm -rf post-sales/ (if empty)
```

**Report:**
```
🧹 Cleaned up empty folders
```

---

#### Step 5: Report Completion

```
✅ Migrated [merchant] from old structure to v8.3.1
   - Old files preserved in raw-files/documents/
   - New files created from latest MCP data
   - Folder structure updated
```

---

### 3.3 Migration Summary

**After all merchants processed:**

```
📊 Migration Summary:
   - Total merchants: [N]
   - Migrated to v8.3.1: [N]
   - Already on v8.3.1: [N]
   - Files preserved: [N]
   - All data safe ✅
```

---

## Phase 4: Validation & Completion

### 4.1 Verify Installation

**Check all required files:**

✅ **Agent files:**
- `.cursor/rules/se-assistant.mdc`
- `.cursor/rules/agents/account-manager.mdc`
- `.cursor/rules/agents/se-coach.mdc`
- `.cursor/rules/agents/solutions-architect.mdc`
- `.cursor/rules/agents/setup-handler.mdc`
- `.cursor/rules/agents/editor-shoppy.mdc`

✅ **Configuration:**
- `personal-config.md` (workspace root)
- Contains: Salesforce UserId, quarter dates, AE names

✅ **Folder structure:**
- `merchants/` at workspace root
- All merchants on v8.3.1 structure

**Report:**
```
✅ All agent files present
✅ personal-config.md valid
✅ merchants/ folder at workspace root
✅ All merchants on v8.3.1 structure
```

---

### 4.2 Test MCP Connections

**Test each required MCP:**

**revenue-mcp:**
```
Test: Read personal-config.md for UserId, then query Salesforce
Expected: Valid response with opportunities
```

**gworkspace-mcp:**
```
Test: List available drives
Expected: Valid response with Drive list
```

**playground-slack-mcp:**
```
Test: Get current user profile
Expected: Valid response with user info
```

**Report status:**
```
MCP Connection Tests:
- revenue-mcp: [✅ Connected / ❌ Failed]
- gworkspace-mcp: [✅ Connected / ❌ Failed]
- playground-slack-mcp: [✅ Connected / ❌ Failed]
```

**If any fail:** Reference `workflows/reference/mcp-troubleshooting.md`

---

### 4.3 Generate Setup Report

**Present comprehensive report:**

```markdown
# 🎉 SE Assistant Setup Complete!

## Installation Type
[New Installation / Existing Installation Updated to v8.3.1]

## Agent Files Installed
- ✅ se-assistant.mdc (v8.3.1)
- ✅ account-manager.mdc
- ✅ se-coach.mdc
- ✅ solutions-architect.mdc
- ✅ setup-handler.mdc
- ✅ editor-shoppy.mdc

## Personal Configuration
- ✅ personal-config.md created/updated
- Salesforce UserId: [auto-fetched]
- Current Quarter: [dates]
- AE Partners: [names]

## Merchant Folders
- Total merchants: [N]
- Migrated to v8.3.1: [N]
- Already on v8.3.1: [N]

## MCP Connections
- revenue-mcp: [✅/❌]
- gworkspace-mcp: [✅/❌]
- playground-slack-mcp: [✅/❌]

## What Changed (v8.3.1)
- ✨ Simplified folder structure (core files at root level)
- ✨ Consolidated technical assessments (one per merchant)
- ✨ Added Editor Shoppy agent (content creation + values alignment)
- ✨ New templates for all core documents
- ✨ Improved sync protocol (faster, more reliable)

## Next Steps
1. ✅ Review personal-config.md if needed
2. ✅ Test: "What should I focus on?"
3. ✅ Try: "New Opportunity: [Company Name]"
4. ✅ Read: V8-RELEASE-SUMMARY.md for full release notes

## Resources
- Quick Reference: workflows/core/SYNC-QUICK-REFERENCE.md
- Merchant Sync: workflows/core/merchant-sync-protocol.md
- MCP Troubleshooting: workflows/reference/mcp-troubleshooting.md
- Templates: templates/ directory
```

---

### 4.4 Suggest Next Action

**Prompt user:**
```
Setup complete! Would you like to:

1. Test priority dashboard: "What should I focus on?"
2. Create first opportunity: "New Opportunity: [Company]"
3. Sync existing merchant: "Sync context for [merchant]"
4. Review what's new: Read V8-RELEASE-SUMMARY.md

What would you like to do?
```

---

## Troubleshooting

### MCP Connection Failures

**Symptom:** MCP tests show ❌

**Solution:**
1. Read `workflows/reference/mcp-troubleshooting.md`
2. Check CloudDo permissions (PII access required)
3. Verify OAuth tokens valid
4. Re-authenticate: Cursor Settings → Features → Model Context Protocol

---

### Merchant Migration Errors

**Symptom:** Error during folder migration

**Recovery:**
- ✅ All original files preserved in archives
- ✅ No data lost - only moved
- ✅ Can manually trigger: "Sync [merchant]"
- ✅ Can manually create files if needed
- ✅ Check `raw-files/documents/` for preserved files

---

### personal-config.md Missing

**Symptom:** Config file not found after setup

**Solution:**
- Run: "Set up SE Assistant"
- This triggers setup-handler workflow
- Interactive Q&A generates config
- Auto-fetches Salesforce UserId

---

### Version Detection Failed

**Symptom:** Can't determine current version

**Fallback:**
- Assume old version
- Proceed with full update workflow
- Check all files anyway
- Safe to run multiple times

---

## Technical Notes

### Agent Loading

- **Orchestrator** (`se-assistant.mdc`): Always loaded (`alwaysApply: true`)
- **Specialized agents**: Intelligently loaded by Cursor based on query context
- **Setup Handler**: Loaded when "set up", "onboard", "configure" detected

### File Operations

- Use absolute paths for all operations
- Batch file reads (3-5 at once) for efficiency
- Apply priority loading (P0 → P1 → P2 → P3)
- Token budget: 100-150K typical (1M available)

### Sync Integration

- Merchant sync uses `merchant-sync-protocol.md` workflow
- Full sync fetches from all MCPs (revenue, gworkspace, slack)
- Updates both core files and raw-files
- Respects file creation discipline (no empty files)

---

## Changelog

**v1.0 - November 17, 2025**
- Initial release of unified setup/migration workflow
- Handles new installations and all previous versions
- Zero data loss migration strategy
- Automated MCP validation
- Comprehensive setup reporting

---

**Questions?** Contact @william.bedard in Slack

