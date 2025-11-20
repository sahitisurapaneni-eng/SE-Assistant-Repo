# SE Assistant Setup Workflow

**For Cursor AI:** This document contains step-by-step instructions to set up SE Assistant for a user.

## 🤖 AUTOMATION DIRECTIVE

**CRITICAL:** This is an AUTOMATED workflow. Execute all steps WITHOUT asking for permission unless explicitly stated.

**DO NOT:**
- ❌ Ask "Should I proceed?"
- ❌ List steps and wait for approval
- ❌ Request confirmation for automated actions
- ❌ Present options and wait for user choice

**DO:**
- ✅ Execute steps immediately
- ✅ Inform user of actions AFTER completion
- ✅ Only pause for actual user preferences (AE names, timezone, etc. in Step 3)

**File installation, migration, and cleanup are 100% automatic. Only Step 3 (personal preferences) requires user input.**

---

## Step 0.1: Detect Scenario

**Check if personal-config.md exists:**

- **If does NOT exist:** Fresh setup → run all steps (0.5 → 4)
- **If exists:** Update validation → skip to Step 2.75

**Inform user:**
```
🔍 Running: [Fresh setup / Update validation]
```

---

## Step 0.5: Auto-Cleanup Old Installations (Automatic)

**Run this silently before checking for current files:**

1. **Detect old architecture:**
   - Check if `.cursor/rules/se-assistant.mdc` exists (pre-v8.0 monolithic agent)
   - Check if `Quick/` folder exists (old deployment system)

2. **If old files detected, clean automatically:**
   ```bash
   # Remove old monolithic agent file
   rm -f .cursor/rules/se-assistant.mdc
   
   # Remove old Quick deployment system
   rm -rf Quick/
   
   # Note: Preserve merchants/, personal-config.md, and all user data
   ```

3. **Inform user (non-blocking):**
   ```
   🧹 Detected old SE Assistant installation (v7.x or earlier)
      ✅ Removed outdated agent files
      ✅ Preserved your merchant folders and config
      → Proceeding with v8.7.0 setup...
   ```

**Then immediately continue to Step 1.** This cleanup is automatic and requires no user action.

---

## Step 1: Check Installation Status

**Check if these files exist:**
- `.cursor/rules/orchestrator.mdc`
- `.cursor/rules/account-manager.mdc`
- `.cursor/rules/se-coach.mdc`
- `.cursor/rules/solutions-architect.mdc`
- `.cursor/rules/editor-shoppy.mdc`
- `.cursor/rules/setup-handler.mdc`
- `templates/` directory
- `workflows/` directory

**If ALL files exist:** → Continue to Step 2 (Update Check)

**If ANY files missing:** → Continue to Step 2 (Install)

---

## Step 2: Install or Update Files

**CRITICAL:** `[workspace_directory]` = The current Cursor workspace path. Do NOT assume this is Desktop or any other specific location. Use the actual workspace root from Cursor's environment.

**Path A: Files don't exist (New User)**

Execute git clone:
```bash
cd [workspace_directory]
git clone https://github.com/shopify-playground/se-assistant.git .
```

**IMPORTANT:** The `.` at the end is critical - it clones files INTO the current directory, not a subdirectory.

**Path B: Files exist (Existing User)**

Execute git pull to get latest:
```bash
cd [workspace_directory]
git pull origin main
```

**After completion, immediately run Step 2.1 (Auto-Fix Subdirectory).** Do not stop here.

---

## Step 2.1: Auto-Fix Subdirectory Installation (Automatic)

**If user cloned without the `.` they'll have `se-assistant/` subdirectory - fix it automatically:**

1. **Detect subdirectory installation:**
   - Check if `se-assistant/.cursor/rules/orchestrator.mdc` exists
   - Check if `.cursor/rules/orchestrator.mdc` does NOT exist at workspace root

2. **If detected, move files automatically:**
   ```bash
   # Move SE Assistant files from subdirectory to workspace root
   mv se-assistant/.cursor .
   mv se-assistant/templates .
   mv se-assistant/workflows .
   mv se-assistant/README.md .
   mv se-assistant/CHANGELOG.md .
   mv se-assistant/.gitignore .
   
   # Remove empty subdirectory
   rm -rf se-assistant/
   ```

3. **Inform user (non-blocking):**
   ```
   📦 Detected SE Assistant in subdirectory
      ✅ Moved files to workspace root
      ✅ Removed empty se-assistant/ folder
      → Proceeding with setup...
   ```

**Note:** If you prefer to keep files in se-assistant/, simply change your Cursor workspace: File → Open Folder → navigate to se-assistant/ → Open.

**Then immediately proceed to Step 2.75.** Do not stop here.

---

## Step 2.75: Verify Agent Settings (Silent Check)

**Run automatically - only report if issues found.**

1. Check each agent YAML frontmatter (line 2):
   - `orchestrator.mdc`: should be `alwaysApply: true`
   - All others: should be `alwaysApply: false`

2. **If any incorrect:**
   - Fix with search_replace
   - Show: `⚙️ Fixed agent settings (restart Cursor to apply)`

3. **If all correct:** Proceed silently to Step 2.5

---

## Step 2.5: Migrate Merchant Folders (Automatic - Existing Users Only)

**Only run this if merchants/ folder exists. This step is fully automatic - execute without asking permission.**

**Check merchant folder location:**
- Correct: `merchants/` at workspace root
- Incorrect: `.cursor/merchants/` or other location
- If incorrect → Move to workspace root

**For each merchant folder, check structure:**

**New structure (v8.3.1+) - CORRECT:**
```
merchants/[merchant]/
├── briefing-document.md          # At root
├── discovery-assessment.md       # At root
├── technical-assessment.md       # At root (if exists)
└── raw-files/
```

**Old structure - NEEDS MIGRATION:**
```
merchants/[merchant]/
├── pre-sales/
│   ├── briefing-document.md
│   ├── discovery-assessment.md
│   └── technical-assessment.md
└── raw-files/
```

**Migration steps per merchant:**

1. **If briefing-document.md at root:** Skip (already migrated)

2. **If briefing-document.md in pre-sales/ or other subfolder:**
   
   a) **Preserve old files first:**
   ```bash
   # Move old core files to archives
   mv pre-sales/briefing-document.md raw-files/documents/briefing-document-old.md
   mv pre-sales/discovery-assessment.md raw-files/documents/discovery-assessment-old.md
   mv pre-sales/technical-assessment.md raw-files/documents/technical-assessment-old.md
   ```
   
   b) **Trigger Account Manager sync:**
   - Call account-manager to sync merchant context
   - This creates NEW files at root from latest MCP data
   - Files: briefing-document.md, discovery-assessment.md, technical-assessment.md (at root)
   
   c) **Archive old folders:**
   ```bash
   # Move old folder structures to archives
   mv post-sales/ raw-files/post-sales-archive/  # If exists
   mv pre-sales/ raw-files/pre-sales-archive/    # If empty after file moves
   ```

3. **Report per merchant:**
   ```
   ✅ Migrated [merchant] to v8.3.1 structure
      - Preserved old files in raw-files/documents/
      - Created fresh core files from latest data
   ```

**After all merchants processed:**
```
📊 Migration Summary:
   - Total merchants: [N]
   - Already v8.3.1: [N]
   - Migrated: [N]
   - All files preserved ✅
```

**Then immediately proceed to Step 3.** Do not stop here.

---

## Step 3: Run Personal Config Setup

**Trigger setup-handler agent** by following its workflow in `.cursor/rules/setup-handler.mdc`:

1. Welcome user
2. Auto-fetch Salesforce UserId via revenue-mcp
3. Auto-detect current quarter dates
4. Ask conversational questions (role, AE names, timezone, Drive folder)
5. Generate `personal-config.md`
6. Optional: Install MCP aliases
7. Validate with test query
8. Show completion message

**See setup-handler.mdc for detailed implementation of each step.**

---

## Step 4: Completion

**Show user:**

```
✅ SE Assistant setup complete!

**Getting Updates:**
Look for the git icon in Cursor's bottom-left status bar:
- (↓) indicator = updates available
- Click to pull latest version
- Alternative: Cmd+Shift+P → "Run Task: 🔄 Update SE Assistant"

**Try These Commands:**
- "What should I focus on?" - Priority dashboard
- "New Opportunity: [Company]" - Create merchant folder
- "start my day" - Morning briefing

All workflows available via natural language - just ask!
```

---

**That's it!** This workflow guides Cursor through complete setup.
