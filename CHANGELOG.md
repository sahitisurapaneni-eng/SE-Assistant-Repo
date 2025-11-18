# SE Assistant - Changelog

## v8.3.2 - November 17, 2025

### Automated Setup & Migration Workflow

**Summary:** Created unified setup and migration workflow that handles both new installations and upgrades from any previous version. Provides one-click setup experience with zero data loss migration.

**Changes:**

#### New Setup Workflow
1. **`workflows/core/setup-workflow.md`**
   - Comprehensive automated setup and migration workflow
   - Handles new users (fresh installation) and existing users (version upgrades)
   - Four-phase workflow: Detection, Installation/Update, Migration, Validation
   - Zero data loss migration strategy (moves old files to archives, never deletes)
   - Automatic structure detection (old vs v8.3.1)
   - MCP connection validation with detailed reporting
   - Setup completion report with next steps
   
**Key Features:**

**Phase 1: Detection & Assessment**
- Checks for existing `se-assistant.mdc` installation
- Assesses current merchant folder structure (old vs new)
- Determines user type (new/existing) and version

**Phase 2: Installation/Update Path**
- **New users:** Install repository structure, create folders, run setup-handler for personal-config.md
- **Existing users:** Update all agent files to latest, backup and restore personal-config.md, move merchants folder to workspace root if needed

**Phase 3: Merchant Folder Migration**
- Detects old structure (`pre-sales/briefing-document.md`) vs new (`briefing-document.md` at root)
- **Zero data loss:** Moves old files to `raw-files/documents/[filename]-old.md` and archives folders
- Triggers full merchant sync to create NEW v8.3.1 structure files with fresh MCP data
- Cleans up empty folders only (never deletes data)
- Reports migration status per merchant

**Phase 4: Validation & Completion**
- Verifies all agent files present
- Validates personal-config.md structure
- Tests MCP connections (revenue-mcp, gworkspace-mcp, playground-slack-mcp)
- Generates comprehensive setup report
- Suggests next actions for user

**User Experience:**
- **One-line prompt:** Copy-paste single prompt referencing GitHub URL (works before local files exist)
- **Smart routing:** Automatically detects user type and follows appropriate path
- **Progress reporting:** Clear status updates throughout process
- **Comprehensive validation:** Tests everything, reports status, catches issues early
- **Next steps guidance:** Suggests specific commands to try after setup

**Setup Prompt:**
```
Read the setup workflow from https://github.com/shopify-playground/se-assistant/blob/main/workflows/core/setup-workflow.md and execute the setup/migration workflow as instructed. Detect if I'm a new user or existing user, then follow the appropriate path.
```

**Documentation Updates:**
1. **`README.md`**
   - Updated "Quick Setup" section with GitHub URL prompt
   - Added setup benefits list (detection, migration, validation)
   - Updated folder structure diagram with v8.3.1 pattern
   - Added migration note referencing setup-workflow.md
   - Updated agent architecture count (5 agents including Editor Shoppy)

2. **`workflows/core/SYNC-QUICK-REFERENCE.md`**
   - Added setup-workflow.md reference to "Full Documentation" section

**Troubleshooting Coverage:**
- MCP connection failures → Reference mcp-troubleshooting.md
- Merchant migration errors → Recovery steps (all data preserved in archives)
- Missing personal-config.md → Run setup-handler workflow
- Version detection failures → Safe fallback to full update

**Technical Implementation:**
- Uses GitHub URL for prompt (works for new users without local files)
- Integrates with existing setup-handler.mdc for personal-config.md generation
- Leverages merchant-sync-protocol.md for full context refresh
- Respects Core Principle 1 (File Creation Discipline) throughout
- Batch file operations for efficiency
- Comprehensive error handling with recovery instructions

**Benefits:**
- ✅ **One-click experience**: Single prompt works for everyone (new or existing)
- ✅ **Zero data loss**: All files preserved during migration (moved to archives, never deleted)
- ✅ **Smart detection**: Automatically routes to correct workflow based on current state
- ✅ **Safe migration**: Old structure → new v8.3.1 structure with validation
- ✅ **Comprehensive validation**: Tests MCPs, verifies structure, reports status
- ✅ **Clear documentation**: Single source of truth in workflows/core/
- ✅ **GitHub integration**: Prompt uses GitHub URL (works before local clone)
- ✅ **Minimal user input**: Setup-handler auto-fetches Salesforce UserId, quarter dates

**Migration Path:**
```
Old Structure:                    New v8.3.1 Structure:
merchants/[name]/                 merchants/[name]/
├── pre-sales/                    ├── briefing-document.md      ← ROOT
│   └── briefing-document.md      ├── discovery-assessment.md   ← ROOT
└── raw-files/                    ├── technical-assessment.md   ← ROOT
                                  └── raw-files/
                                      └── documents/
                                          └── briefing-document-old.md  ← PRESERVED
```

**Files Modified:**
- `README.md` - Updated setup section with GitHub URL prompt
- `workflows/core/SYNC-QUICK-REFERENCE.md` - Added setup-workflow.md reference

**Files Created:**
- `workflows/core/setup-workflow.md` - Complete automated setup and migration workflow (624 lines)

**Files Removed:**
- No files removed (consolidated documentation approach)

---

## v8.3.1 - November 17, 2025

### Template Files & Merchant Folder Structure Simplification

**Summary:** Created comprehensive template files for briefing documents and technical assessments, and simplified merchant folder structure to match Essentiel pattern (core files at root level, no pre-sales/post-sales subfolders).

**Changes:**

#### New Template Files
1. **`templates/briefing-document-template.md`**
   - Comprehensive briefing document structure
   - All major sections: Executive Summary, Merchant Overview, Challenges, Stakeholders, Timelines, Outstanding Actions
   - Proper formatting guidance for Salesforce status tracking
   - Clear attribution guidance for external research (Core Principle 3)
   - Section-by-section notes on when information should be populated
   - Supports both Opportunity and Launch Case tracking in single document

2. **`templates/technical-assessment-template.md`** ⭐ MAJOR UPDATE
   - **Complete structural alignment** with existing Google Doc template (13eQU4w1UTsPaXiuRqgatvLJRrqTBaMvLuri9HFiXXuA)
   - All sections match Google Doc exactly: Opportunity Details, Key Metrics, Opportunity Context, Business Overview, Business Goals, Merchant Challenges, Discovery Gaps, Tech Stack Details, Architecture Challenges, Hardware, Shopify Fit Assessment, Migration Considerations, Immediate Actions, Strategic Recommendations, Key Resources, Team Contacts, Assumptions, Outstanding Questions, Conclusion
   - Markdown format for local merchant folders (replaces Google Doc creation workflows)
   - Includes validation checklist and critical field markers (⭐)
   - Clear guidance on populating only with actual merchant information (Core Principle 1)
   - Warning against template artifacts and placeholder content
   - **Consolidated:** One Technical Assessment (TA) per merchant covering all opportunities (no separate product-specific TAs)

#### Merchant Folder Structure Simplification ⭐ MAJOR UPDATE
**Old Structure (Deprecated):**
```
[merchant]/
├── pre-sales/
│   ├── briefing-document.md
│   ├── discovery-assessment.md
│   └── technical-assessment.md
├── post-sales/
│   ├── launch-plan.md
│   └── launch-readiness-checklist.md
└── raw-files/
    ├── case-notes/
    ├── handoff-docs/
    └── [other subfolders]
```

**New Structure (Essentiel Pattern):**
```
[merchant]/
├── briefing-document.md         ← ROOT LEVEL
├── discovery-assessment.md      ← ROOT LEVEL
├── technical-assessment.md      ← ROOT LEVEL (consolidated)
└── raw-files/
    ├── config.md
    ├── slack.md
    ├── meeting-notes/
    ├── emails/
    ├── key-resources/
    ├── documents/              ← Launch plans, case notes, handoff docs here
    └── additional-context/
```

**Key Changes:**
- ✅ Core files (briefing, discovery, technical) moved to ROOT level
- ✅ Removed `pre-sales/` and `post-sales/` subfolders entirely
- ✅ One technical assessment per merchant (consolidated across all opportunities)
- ✅ Launch plans go in `raw-files/documents/launch-plan.md`
- ✅ Case notes and handoff docs go in `raw-files/documents/`
- ✅ Removed `raw-files/case-notes/` and `raw-files/handoff-docs/` subfolders
- ✅ Cleaner, flatter structure for easier navigation

#### Agent Updates
1. **Orchestrator (se-assistant.mdc) → v8.3.1**
   - Added template file references to header for visibility
   - Added comprehensive changelog entry documenting changes
   - Updated folder structure diagrams (removed pre-sales/post-sales references)
   - Updated Priority Framework (P0-P3) with root-level file paths
   - Updated agent collaboration patterns with new file paths
   - Updated Auto-Load Priority Pattern with root-level paths
   - Updated Degradation Strategy with root-level file references

2. **Account Manager Agent** ⭐ MAJOR UPDATES
   - **Section 1.1 (New Opportunity Workflow):**
     - Removed `pre-sales/` subfolder creation step
     - Updated to create core files at root level
     - Simplified folder structure creation (only raw-files/ subfolders)
     - Updated TA handling: consolidate all TAs into single root-level file
   - **Section 1.1 (New Launch Case Workflow):**
     - Removed `post-sales/` subfolder creation step
     - Launch plans now go in `raw-files/documents/launch-plan.md`
     - Case notes and handoff docs go in `raw-files/documents/`
   - **Section 1.1.1 (Folder Structure):**
     - Added "Template Files Reference" section
     - **Complete structure diagram update** - shows Essentiel pattern
     - Updated CRITICAL RULE to reflect root-level core files
     - Removed references to pre-sales/, post-sales/, case-notes/, handoff-docs/ subfolders
     - Updated file descriptions for new structure
   - **Section 2.1 (File Templates):**
     - Updated all template references to root level
     - Removed "when Opportunity exists" conditionals
     - Technical assessment now explicitly consolidated
   - **Section 2.2 (Comprehensive Update Protocol):**
     - Updated core files list to root level
     - Removed pre-sales/post-sales distinction in update workflow
   - **Section 10 (Web Research):**
     - Updated file path references to root level
     - Removed pre-sales/post-sales conditionals
   - **Section 11 (Sync Protocol):**
     - Updated result processing to use root-level files
     - Updated integration references to new structure
   - **Section 15 (SE Next Steps):**
     - Updated storage reference to `briefing-document.md` at root
     - Removed pre-sales/ path reference

3. **Solutions Architect Agent** ⭐ MAJOR UPDATES
   - Added template reference at start of Section 3 (Technical Assessment & Documentation)
   - **Section 3.1 (Technical Assessment Workflow):**
     - **Complete rewrite**: Technical assessments now at ROOT level only
     - Updated location to `technical-assessment.md` at merchant root
     - Changed from "single vs multiple opportunity" logic to "always consolidated"
     - Updated TA update workflow to check root level first
     - Removed references to `pre-sales/` and `raw-files/documents/{product}-*` patterns
     - Updated content sources and integration patterns for new structure
   - Updated file path references throughout

**Rule References:**
- Core Principle 1: File Creation Discipline (only create files when actual information available)
- Core Principle 2: Business Intelligence Limitations (external research boundaries)
- Core Principle 3: External Research Attribution (mark sources)

**Benefits:**
- ✅ **Simpler Navigation**: Core files immediately visible at root level (no subfolder diving)
- ✅ **Consistent Structure**: All merchants follow Essentiel pattern
- ✅ **Consolidated TAs**: One technical assessment per merchant (easier to maintain and reference)
- ✅ **Cleaner Organization**: Fewer subfolders, clearer file organization
- ✅ **Better Templates**: Technical assessment template matches proven Google Doc structure
- ✅ **Easier Onboarding**: New SEs can quickly understand folder structure
- ✅ **Reduced Complexity**: No pre-sales/post-sales distinction needed
- ✅ **Proper Attribution**: Templates include built-in guidance for external research marking
- ✅ **No Boilerplate**: Templates explicitly warn against placeholder content

**Migration Notes for Existing Merchants:**
- Existing merchants with `pre-sales/` and `post-sales/` folders will continue to work
- New merchants will use simplified root-level structure
- Future merchant updates can optionally migrate to new structure
- No breaking changes - both structures supported during transition

**Files Modified:**
- `.cursor/rules/se-assistant.mdc` (orchestrator) - 7 sections updated
- `.cursor/rules/agents/account-manager.mdc` - 6 sections updated (major restructure)
- `.cursor/rules/agents/solutions-architect.mdc` - Section 3.1 complete rewrite

**Files Created:**
- `templates/briefing-document-template.md`
- `templates/technical-assessment-template.md` (aligned with Google Doc 13eQU4w1UTsPaXiuRqgatvLJRrqTBaMvLuri9HFiXXuA)

---

## v8.3.0 - November 2025

**Comprehensive v8.3.0 Release Notes:**

**Major Changes:**
- MCP simplification and consolidation
- Merchant sync protocol enhancements
- SE-NTRAL sync protocol
- Gumloop integration for Salesforce writes
- Personal config improvements
- Documentation restructuring

---

*For detailed change history, see individual agent files and workflow documentation.*
