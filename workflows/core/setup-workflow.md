# SE Assistant Setup Workflow

**For Cursor AI:** This document contains step-by-step instructions to set up SE Assistant for a user.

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

**Path A: Files don't exist (New User)**

Execute git clone:
```bash
cd [workspace_directory]
git clone https://github.com/shopify-playground/se-assistant.git .
```

**Path B: Files exist (Existing User)**

Execute git pull to get latest:
```bash
cd [workspace_directory]
git pull origin main
```

**After completion, say to user:**

```
✅ SE Assistant files up to date!

📋 To get future updates automatically:
1. Look for the git icon in Cursor's bottom-left status bar
2. Click it → you'll see a (↓) when updates are available
3. Click (↓) to pull latest changes

Now continuing with your personal configuration...
```

**Then immediately proceed to Step 2.5.** Do not stop here.

---

## Step 2.5: Migrate Merchant Folders (Existing Users Only)

**Only run this if merchants/ folder exists.**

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
