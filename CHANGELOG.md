# SE Assistant - Changelog

## v8.7.0 - November 19, 2025

### Complete Automated Setup Workflow - One Command for All Users

**Summary:** Created streamlined setup workflow that handles installation, updates, and merchant migration in one command. Works for both new and existing users regardless of version. Zero data loss migration with automatic git operations.

**Changes:**

#### New Setup Workflow
- 🆕 **workflows/core/setup-workflow.md**: Complete automated setup instructions for Cursor
- **Smart Detection**: Checks if files exist → new user (git clone) or existing user (git pull)
- **Auto-Migration**: Migrates merchant folders from old structure to v8.3.1+ structure
- **Zero Data Loss**: Preserves all old files in `raw-files/documents/[filename]-old.md` before creating fresh versions
- **Merchant Sync**: Triggers Account Manager to create fresh core files from latest MCP data
- **Git Updates**: Guides users to use status bar (↓) indicator for future updates

#### Migration Strategy
**Old structure (pre-v8.3.1):**
```
merchants/[merchant]/
├── pre-sales/
│   ├── briefing-document.md
│   └── discovery-assessment.md
└── post-sales/
```

**New structure (v8.3.1+):**
```
merchants/[merchant]/
├── briefing-document.md          # Root level
├── discovery-assessment.md       # Root level
├── technical-assessment.md       # Root level
└── raw-files/
    ├── documents/
    │   ├── briefing-document-old.md    # Preserved
    │   └── discovery-assessment-old.md # Preserved
    ├── pre-sales-archive/              # Old folder archived
    └── post-sales-archive/             # Old folder archived
```

#### User Experience
**Single command for all users:**
```
Set up SE Assistant. Follow the instructions in the setup workflow: 
https://github.com/shopify-playground/se-assistant/blob/main/workflows/core/setup-workflow.md
```

**Workflow handles:**
1. Check files exist
2. New user → git clone | Existing user → git pull
3. Migrate merchants (if old structure detected)
4. Personal-config setup (auto-fetch Salesforce, Q&A)
5. Completion + git update instructions

**Previous Issue:** Users had to manually clone repo, then run separate setup  
**Resolution:** One command does everything - install/update + migrate + configure

**Files Changed:**
- `workflows/core/setup-workflow.md` (CREATE - v1.0)
- `.cursor/rules/orchestrator.mdc` (v8.6.0 → v8.7.0) - Fixed setup-handler path
- `README.md` (UPDATE - One-command setup with workflow link)

#### Workspace Validation

- **Update Handler**: setup-handler now validates workspace after git updates
- **Trigger**: "Update SE Assistant" or "Validate my setup"
- **Auto-fix**: Detects and corrects agent configuration issues (alwaysApply settings)
- **@se-assistant Deprecation**: Informs users of natural language routing (no @ tags needed)

**Update Workflow:**
1. User runs: git pull, update-se-assistant.sh, or Cursor sync (↓)
2. User says: "Update SE Assistant"
3. Handler validates workspace (agent settings verified)
4. Handler reports issues and applies auto-fixes if needed
5. User sees completion summary

**Validations:**
- **Agent Configuration**: Verifies orchestrator has alwaysApply: true, others have alwaysApply: false
- **Scenario Detection**: Automatically detects fresh setup vs update validation
- **Silent Success**: No noise if everything is clean (99% of cases)

**Rule References:** Core Principle 1 (File Creation Discipline), Merchant Folder Management

---

## v8.6.0 - November 19, 2025

### Lean MCP Troubleshooting Agent - Focused Diagnostics + JSON Templates

**Summary:** Migrated MCP troubleshooting from static markdown file to intelligent `troubleshooting.mdc` agent optimized for frequent loading. Includes JSON configuration templates for all 10 MCPs, proactive mcp.json validation with auto-fix logic, and 8 common diagnostic procedures. Lean design (~350 lines) focuses on self-sufficient diagnostics while linking to Vault for detailed setup guides.

**Changes:**

#### New Troubleshooting Agent
- 🆕 **troubleshooting.mdc**: Lean intelligent agent for MCP diagnostics (~350 lines)
- **MCP Quick Reference**: JSON templates + basic descriptions for all 10 MCPs (revenue-mcp, gworkspace-mcp, support-core, vault-mcp, shopify-dev, scout, data-portal-mcp, playground-slack-mcp, gumloop-mcp-tools)
- **Proactive Validation**: Auto-validates and repairs `~/.cursor/mcp.json` using templates
- **Auto-Fix Logic**: Identifies common issues (missing fields, wrong paths, typos, placeholder tokens, URL-decoded cookies)
- **8 Diagnostic Issues**: PII permissions, "not connected", OAuth failures, stale tokens, merchant sync, Gumloop 403, Slack cookie encoding, gworkspace secrets
- **Vault Links**: Each MCP includes link to detailed setup guide for deeper troubleshooting

#### Updated Orchestrator
- Enhanced `orchestrator.mdc` Section 0.4 troubleshooting reference
- Documents automatic loading of troubleshooting.mdc on MCP errors
- Clarifies logical escalation: config check → troubleshooting agent → Vault setup guides

#### Cleanup & Documentation
- 🗑️ **Deleted**: `workflows/reference/mcp-troubleshooting.md` (content migrated to troubleshooting.mdc)
- 🗑️ **Deleted**: `mcp_instructions_from_vault.md` (temporary file, content extracted)
- Updated `README.md`: Changed 2 references to point to troubleshooting.mdc
- Updated `workflows/core/SYNC-QUICK-REFERENCE.md`: Changed 2 references to troubleshooting.mdc

#### Design Philosophy
- **Token Efficient**: Loads frequently, stays focused (~350 lines with JSON templates)
- **Self-Sufficient**: Has templates for validation & quick fixes (no external dependencies for common issues)
- **Proactive**: Validates and repairs mcp.json automatically with user explanation
- **Clear Path**: Basic info in agent → Detailed setup in Vault (no duplication)
- **Clear Separation**: orchestrator (config check) → troubleshooting (diagnostics + repair) → Vault (detailed setup)

**Why This Matters:**
- MCP errors are frequent (PII permits, auth refreshes, connection drops)
- Previous approach: Static markdown file required manual lookup
- New approach: Intelligent agent loads automatically, validates config, auto-fixes when possible
- JSON templates enable instant validation and repair without external lookups
- Lean design keeps token cost low despite frequent loading

**Files Changed:**
- `.cursor/rules/troubleshooting.mdc` (CREATE - v1.0)
- `.cursor/rules/orchestrator.mdc` (v8.5.1 → v8.6.0) - Updated Section 0.4 troubleshooting reference
- `workflows/reference/mcp-troubleshooting.md` (DELETE)
- `mcp_instructions_from_vault.md` (DELETE)
- `README.md` (UPDATE - 2 references)
- `workflows/core/SYNC-QUICK-REFERENCE.md` (UPDATE - 2 references)
- `CHANGELOG.md` (ADD v8.6.0)

**Migration:** None required - troubleshooting.mdc loads automatically on MCP errors via intelligent agent routing

---

## v8.5.1 - November 19, 2025

### MCP Configuration Reflex - Prevent Credential Hallucination

**Summary:** Added critical reflex to check `~/.cursor/mcp.json` whenever ANY MCP tool fails. Prevents credential hallucination by forcing extraction of actual user-specific configuration values rather than generating/assuming credentials.

**Changes:**

#### Core Principles Enhancement
- 🆕 **MCP CONFIGURATION REFLEX**: When ANY MCP tool fails → check `~/.cursor/mcp.json` for that tool's config
- Extract environment variables (API keys, user IDs, saved item IDs, auth settings) from actual config file
- Retry with correct values to ensure user-specific configurations are used
- Prevents AI from hallucinating or using training data examples as credentials
- **Logical escalation**: Config check FIRST (fast) → If still failing → Deep troubleshooting (escalate only when needed)

#### Troubleshooting Documentation
- Updated `workflows/reference/mcp-troubleshooting.md` (v1.2 → v1.3)
- Added **Issue 6: Gumloop 403 Unauthorized** troubleshooting section
- Documented root cause: Using incorrect credentials instead of checking mcp.json first
- Added Quick Reference entry for Gumloop 403 errors
- **Critical format details**: Must use "records" array, "se_next_steps_value", "record_id", "object_type" for Gumloop webhook

#### Why This Matters
- **Discovered during**: Oldies.com account initialization - Gumloop call failed with 403 due to hallucinated credentials
- **Root cause**: AI generated plausible-looking credentials from training data instead of checking actual config
- **Impact**: Every user's first MCP call with credentials would fail, then self-correct (wasting time)
- **Solution**: Reactive reflex triggers on ANY MCP error → check mcp.json → extract → retry
- **Result**: Self-correcting behavior, zero overhead on success path, works for all users' configurations

**Files Changed:**
- `.cursor/rules/orchestrator.mdc` (v8.5.0 → v8.5.1) - Added MCP Configuration Reflex to Section 0.4
- `workflows/reference/mcp-troubleshooting.md` (v1.2 → v1.3) - Added Gumloop 403 troubleshooting

**Migration:** None required - reflex activates automatically on MCP errors

---

## v8.5.0 - November 19, 2025

### Trust Cursor's Intelligence - Complete Routing Elimination + Performance Improvements

**Summary:** Major routing overhaul removing 180+ lines of redundant pattern matching logic. Trusts Cursor's intelligent agent loading based on enhanced agent descriptions rather than explicit orchestrator validation tables. Added agent transparency indicators and batch processing for parallel MCP queries.

**Changes:**

#### Enhanced Agent Descriptions
- **Solutions Architect**: Added "app recommendations", "does Shopify support X?", "validate code"
- **Editor Shoppy**: Added "draft", "write", "compose", "edit", "improve", "review tone"  
- **SE Coach**: Added "coach me", "how should I approach", "call feedback"
- **Account Manager**: Added "New Opportunity", "sync merchants", "what's new with [merchant]"

#### Routing Simplification
- 🎯 **ENHANCED AGENT DESCRIPTIONS**: Added explicit trigger keywords to all agent descriptions
- ✂️ **DELETED 500+ LINES**: Removed Pre-Response Routing Validation table, Routing Decision Tree, pattern matching logic, Quick Command Reference, Routing Execution Protocol, all agent routing meta-commentary
- ✅ **TRUST CURSOR COMPLETELY**: Agent loading handled by Cursor's semantic matching to agent descriptions - zero routing logic in orchestrator
- 🧹 **ORCHESTRATOR ROLE REDEFINED**: Changed from "Route requests to specialized agents" → "Maintain core identity, universal principles, and workflows that span all agents"
- 🔧 **CORE WORKFLOWS ONLY**: Orchestrator handles ambiguous requests, multi-agent tasks, planning/prioritization - no routing responsibilities
- 🗣️ **COMMUNICATION STANDARDS**: Added "Zero system meta-commentary" rule - execute silently without announcing agent loads or narrating context switches
- 📊 **RESULT**: Faster execution, better maintainability, zero internal meta-reasoning about routing, cleaner output (no ceremony)

#### DRY Principle
- Removed duplicate routing logic (agent descriptions now single source of truth)
- Zero orchestrator overhead for routine requests - Cursor loads agents directly
- Token savings: ~2,000 from base context; up to 80K per query (eliminates unnecessary agent file reads and routing logic)

#### Agent Transparency (NEW)
- 🆕 **AGENT INDICATORS**: Added always-on agent identification using bracket format: `[Agent Name]`
- All agents now prefix responses for transparency without ceremony
- Format: `[Solutions Architect]`, `[Account Manager]`, `[SE Coach]`, `[Editor Shoppy]`
- Orchestrator uses `[Orchestrator]` only for cross-agent workflows

#### Batch Processing MVP (NEW)
- 🆕 **PARALLEL MCP QUERIES**: Protocol for executing independent MCPs simultaneously
- ✅ Parallel: Calendar + Slack + Salesforce (independent data sources)
- ✅ Parallel: Gmail + Drive search (independent searches)
- ✅ Parallel: Multiple shopify-dev + support-core queries (independent research topics)
- ❌ Sequential: File reads that inform subsequent queries, file updates (safety)
- Updated morning/EOD workflows for parallel Calendar + Slack + Salesforce queries
- Updated Account Manager sync for parallel context gathering (Gmail + Slack + Drive + Salesforce)
- Updated Solutions Architect for parallel research queries (shopify-dev + support-core + vault-mcp)
- **Expected impact**: 60s complex queries → 20-30s with parallel execution

**Files Changed:**
- `.cursor/rules/orchestrator.mdc` (v8.4.3 → v8.5.0) - Simplified routing, enhanced agent descriptions, batch processing protocol
- `.cursor/rules/account-manager.mdc` - Response format header, parallel sync instructions
- `.cursor/rules/se-coach.mdc` - Response format header
- `.cursor/rules/solutions-architect.mdc` - Response format header, parallel research instructions
- `.cursor/rules/editor-shoppy.mdc` - Response format header

**Rule References:** Communication Standards, Batch Processing Protocol, Daily Automation, Agent Collaboration

---

## v8.4.3 - November 19, 2025

### Enhanced Solutions Architect Routing Patterns (Orchestrator Update)

**Summary:** Expanded Solutions Architect routing patterns in orchestrator to ensure consistent agent loading for app recommendations, feature availability queries, platform limitations, diagram creation, and code validation.

**Changes:**

#### Routing Pattern Expansion
1. **App Recommendations & Evaluation**
   - Added patterns: "recommend apps", "find apps", "app for", "which app"
   - Ensures queries about app recommendations consistently route to Solutions Architect
   - Leverages SA's comprehensive App Store Search Protocol

2. **Feature Availability & Limitations**
   - Added patterns: "does shopify support", "can shopify", "shopify limitations"
   - Routes platform capability and limitation queries to SA
   - Enables thorough research using SA's platform evaluation tools

3. **Architecture Diagrams**
   - Added patterns: "diagram", "draw", "visualize"
   - Routes diagram requests to SA (which has Mermaid/ASCII diagram generation)

4. **Code Validation**
   - Added patterns: "validate", "check code"
   - Routes GraphQL, component, and Liquid validation to SA
   - Ensures code validation through SA's validation protocols

#### Documentation Updates
- Updated Quick Command Reference with new SA routing examples
- Added 5 new concrete routing examples (app recommendations, feature support, limitations, diagrams, validation)
- Updated Routing Decision Tree with expanded SA capabilities

**Files Changed:**
- `.cursor/rules/orchestrator.mdc` (v8.3.2 → v8.4.3)

**Rule References:** Request Routing Logic (Section 1.3), Routing Decision Tree, Routing Examples

---

## v8.4.2 - November 18, 2025
**Title:** Proportional Response Length  
**Changes:** Responses scale to both query complexity AND deal context. Query complexity: simple (<15 words) = direct answer, medium (15-50 words) = TL;DR + resources, complex (architecture) = full structure. Deal context: early/small (<$500K) = prioritize speed, mid-market ($500K-$2M) = balance depth, strategic (>$2M) = full depth. Removed mandatory 7-section format. When both apply, use whichever suggests more depth.  
**Rule References:** Solutions Architect Section 6.1

---

## v8.4.1 - November 18, 2025
**Title:** App Store Search Reflex  
**Changes:** Solutions Architect now searches App Store (`site:apps.shopify.com`) before proposing custom extensions. Provides clickable URLs with ratings/features. Uses 80% fit rule: recommend app if meets most requirements, custom only if unique needs. Enforcement: State "Checked App Store: [terms]" or explain skip.  
**Rule References:** Solutions Architect Section 7

---

## v8.4.0 - November 18, 2025

### Solutions Architect Agent Enhancement - Research-First, Evidence-Based, Creative Problem Solving

**Summary:** Transformed Solutions Architect agent into a rigorous research-first expert that learns from precedent, provides shareable resources, creatively combines Shopify primitives, and integrates roadmap awareness. Prevents hallucination through mandatory evidence trails while enabling creative solutions for complex merchant requirements.

**Changes:**

#### 1. Research-First Mandate (NEW - Critical)
- **Zero tolerance for memory-based answers** - Every response must result from active MCP research
- **Explicit research logging** - State which MCPs queried: `Research: X/Y tools (mcp-name1, mcp-name2)`
- **Evidence-based only** - All claims backed by MCP tool results, all capabilities cite source docs
- **Verification standard** - "I cannot answer without research" vs guessing
- **Why critical:** Prevents deprecated solution recommendations, ensures SE can verify claims, eliminates re-research loops

#### 2. Precedent-Based Learning Protocol (NEW - High Impact)
- **FIRST STEP for troubleshooting** - Search Zendesk tickets for similar merchant problems via `support-core`
- **Scout integration** - Query merchant frustration patterns before proposing solutions
- **Pattern analysis** - What solutions worked? What failed? Why?
- **Apply learnings** - Inform recommendations with proven patterns vs untested theory
- **When to apply:** Troubleshooting, complex requirements, architecture decisions with risk
- **Conditional trigger:** Skip for simple doc lookups, basic capabilities

#### 3. App/Service Vetting Protocol (NEW - Critical Safety)
- **Verify before recommending** - Check app status in Shopify App Store or developer docs
- **Deprecation check** - Search for sunset announcements, migration guides
- **Find alternatives** - If deprecated, identify modern supported replacement
- **Status disclosure** - Always timestamp: "As of [month year], X is..."
- **Example:** "Shopify Scripts deprecated July 2025. Use Shopify Functions instead."

#### 4. Mandatory Inline Citation & URL Collection System (NEW - Transparency & Shareability)
- **URL collection protocol** - Every MCP query must capture source URL
- **MCP URL sources:** shopify-dev → construct docs URLs, support-core → help article URLs
- **Inline citations** - Every claim has hyperlinked source: `[claim](https://source-url)`
- **Shareable Resources section (MANDATORY)** - Copy-paste ready URLs for merchants/proposals
- **Internal Resources section** - SE team knowledge (Google Drive), Vault, Scout marked `[INTERNAL-ONLY]`
- **Quality standards** - Deep links, version-specific API docs, stable URLs

#### 5. Research Tool Budget (NEW - Focus & Speed)
- **6 MCP tool maximum** per query (base research)
- **+2 tools if gworkspace triggered** (internal resource discovery): Total cap 8 tools
- **Forces prioritization** - Choose most authoritative sources first (Section 5.1 hierarchy)
- **Speed optimization** - Simple queries 1-2 tools (~10s), Complex queries 5-6 tools (~30s)
- **Enforcement** - Always state tool count at end: `Research: X/Y tools (mcp-names)`
- **Conditional triggers table** - Precedent learning +2, Internal resources +2, Roadmap +1, App vetting +1

#### 6. Proactive Clarification Protocol (STRENGTHENED)
- **Ambiguous request detection** - Missing merchant context, unclear use case, multiple valid solutions
- **Question format** - Max 3 clarifying questions, provide options with context, state default assumption
- **Multiple choice framing** - Easy for user to answer quickly
- **Examples:** "B2B pricing could mean: 1) Quantity breaks 2) Customer-specific pricing 3) Catalog price lists. Assuming (1)..."
- **Don't clarify when:** Clear single interpretation, documentation lookup, specific technical question
- **Benefits:** Saves tool budget, reduces rework, builds context, faster resolution

#### 7. Observe MCP Integration (NEW - Troubleshooting)
- **Store-specific investigation** - When user says "investigate issue on [shop domain]"
- **Telemetry analysis** - Store logs, error patterns, performance metrics, feature usage
- **Usage pattern** - Diagnostic only (not proactive scanning), requires shop domain
- **Mark internal** - ALL observe-mcp output is `[INTERNAL-ONLY]`
- **Tool cost:** +1 to budget

#### 8. MCP Quick Reference Matrix (ENHANCED)
- **support-core** - Added Zendesk tickets for precedent learning, internal help center
- **gworkspace-mcp** - Added competitive analysis, architecture diagrams, SE team knowledge
- **vault-mcp** - Added projects (roadmap), RFP-content (vetted source)
- **scout** - Added merchant frustration patterns, precedent learning workflow
- **observe-mcp** - Added store-specific telemetry, diagnostic capabilities
- **dev-mcp-from-shop-world** - Noted in screenshot (verify availability)

#### 9. Creative Solution Design Framework (NEW - Critical for Complex Requirements)
- **Solution Hierarchy (Decision Tree):** Native → App → Primitives → Roadmap → Custom
- **Shopify Primitives:** Metaobjects, Metafields, Flow, Functions, Liquid, Admin Actions, Webhooks, App Proxy, Markets
- **Creative combination examples** - Warranty tracking via metafields + Flow + Liquid
- **Framework for proposing:** State gap → Propose primitive combo → Document trade-offs → Provide implementation → Alternative check
- **Balance creativity with simplicity:** Don't over-engineer, <5 components, maintainability first, document assumptions

#### 10. Internal Roadmap Integration (NEW - Future-Proofing)
- **When gap identified → Check roadmap** - Query `vault-mcp` for active projects
- **Timeline awareness** - If feature launching <6 months, factor into recommendation
- **Recommendation strategy:**
  - **<3 months:** "Feature X launching Q1 2026 - recommend waiting vs workaround"
  - **3-6 months:** "Feature X on roadmap - implement workaround now, plan migration"
  - **Not on roadmap:** Don't mention, focus on current solutions
- **Communication guidelines** - Mark `[INTERNAL-ONLY]`, no promises, provide bridge solution

#### 11. Internal Knowledge Reuse via gworkspace-mcp (NEW - Leverage SE Team Assets)
- **Principle:** Reuse before recreate - search for existing SE team artifacts
- **When to search:** Competitive intelligence, architecture examples, technical assessments, RFP responses, case studies
- **gworkspace workflow:** Search Drive → Filter recency → Read contents → Extract value → Provide URL
- **Common search patterns:** Competitive (`"[competitor] competitive"`), Architecture (`"headless architecture diagram"`), Industry, Tech Stack
- **Quality standards:** Prefer <6 months, MUST read file contents, add context description, mark `[INTERNAL-ONLY]`
- **Tool budget:** +2 tools when triggered (1 search + 1 read)

**Rule References:**
- Core Principle 1: File Creation Discipline
- Core Principle 3: External Research Attribution
- Section 5: Information Source Hierarchy & Usage
- Section 6: Workflow, Output & Investigation

**Impact:**
- **Concrete SE value:** Faster answers (tool budget), better solutions (precedent learning), more options (creative primitives), future-proofing (roadmap), trust (citations), safety (vetting)
- **UX improvements:** Clarity (access classification, TL;DR), actionability (shareable resources), confidence (timestamps, sources)
- **No orchestrator changes:** Pure agent capability enhancement

---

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
- Checks for existing `orchestrator.mdc` installation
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
1. **Orchestrator (orchestrator.mdc) → v8.3.1**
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
- `.cursor/rules/agents/orchestrator.mdc` (orchestrator) - 7 sections updated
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
