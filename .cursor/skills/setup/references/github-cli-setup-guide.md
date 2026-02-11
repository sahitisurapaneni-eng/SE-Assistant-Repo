# GitHub CLI Setup Guide

## The New Universal Setup Prompt (v8.7.4+)

**Use this prompt for ALL users (fresh, v7, v8+):**

```
Set up SE Assistant using GitHub CLI: gh api repos/shopify-playground/se-assistant/contents/.cursor/skills/setup/references/setup-workflow.md --jq '.content' | base64 -d
```

## How It Works

1. **User provides prompt** → Cursor AI sees GitHub CLI command
2. **AI uses `run_terminal_cmd`** → Executes `gh api` command to fetch workflow
3. **GitHub CLI handles auth** → Uses user's `gh auth` credentials automatically
4. **AI executes workflow** → Follows the fetched setup instructions
5. **Setup completes** → Files installed, config created, MCPs validated

## Why This Solves the Private Repo Issue

**Old approach (v8.7.3):**
- AI tried to use `web_search` to fetch GitHub URL
- `web_search` can't authenticate to private repos
- Failed with "Repository Access" error

**New approach (v8.7.4):**
- Prompt explicitly includes GitHub CLI command
- AI uses terminal with user's credentials
- Works for any user with `gh auth` configured
- Always fetches latest workflow version

## Prerequisites

Users must have:

1. **GitHub CLI installed:**
   ```bash
   # macOS
   brew install gh
   
   # Windows
   winget install --id GitHub.cli
   
   # Linux
   sudo apt install gh  # or equivalent
   ```

2. **GitHub authenticated:**
   ```bash
   gh auth login
   ```

3. **Repository access:**
   - Must have access to `shopify-playground/se-assistant`
   - Verify: `gh repo view shopify-playground/se-assistant`

## Verification Steps

After providing the prompt, the AI should:

1. ✅ Check if `gh` is installed (`command -v gh`)
2. ✅ Fetch workflow using `gh api` command
3. ✅ Parse and execute setup steps from fetched content
4. ✅ Complete setup with file installation and config creation

## Troubleshooting

### Error: "gh: command not found"
**Solution:** User needs to install GitHub CLI (see prerequisites above)

### Error: "HTTP 404: Not Found"
**Solution:** User needs to authenticate: `gh auth login`

### Error: "HTTP 403: Forbidden"
**Solution:** User doesn't have access to repository
- Contact repository admin for access
- Verify with: `gh repo view shopify-playground/se-assistant`

### AI still using web_search
**Solution:** Copy the EXACT prompt above - it explicitly includes the `gh` command
- The command in the prompt guides the AI to use terminal tools
- If AI ignores it, try: "Use terminal and GitHub CLI to fetch the setup workflow"

## Benefits

✅ **Works for private repos** - Uses authenticated GitHub CLI  
✅ **Always latest** - Fetches current workflow from main branch  
✅ **Explicit tool usage** - AI knows to use terminal, not web_search  
✅ **Better error handling** - Clear messages for missing prerequisites  
✅ **Same UX** - Still one command for all users  

## For Existing v8+ Users

No change needed! The setup-handler still reads local workflow files for faster, offline-capable setup.

The GitHub CLI approach only applies to:
- Fresh installations (no files yet)
- v7 migrations (upgrading from old version)
- Users who want to fetch latest workflow explicitly

## Technical Details

### GitHub API Command Breakdown

```bash
gh api repos/shopify-playground/se-assistant/contents/.cursor/skills/setup/references/setup-workflow.md \
  --jq '.content' | base64 -d
```

- `gh api` - GitHub API call via authenticated CLI
- `repos/.../contents/...` - Fetch file contents from repository
- `--jq '.content'` - Extract base64-encoded content from JSON response
- `base64 -d` - Decode base64 to readable markdown

### Why This Works

1. **Authentication handled by OS**: User's `gh auth` credentials stored securely
2. **Same as git clone**: Uses same auth mechanism as git operations
3. **Repository access inherited**: If user can clone repo, they can fetch files
4. **Terminal execution**: Cursor's `run_terminal_cmd` tool has full env access

### Alternative: Local File Approach

For users who prefer offline setup or have GitHub access issues:

1. Clone repository manually:
   ```bash
   git clone git@github.com:shopify-playground/se-assistant.git ~/se-assistant-temp
   ```

2. Use this prompt:
   ```
   Set up SE Assistant. Read the setup workflow from ~/se-assistant-temp/.cursor/skills/setup/references/setup-workflow.md and execute it.
   ```

3. AI reads local file and executes setup steps

---

**Version:** 10.3.0  
**Last Updated:** February 11, 2026  
**Related:** [setup-workflow.md](setup-workflow.md), [CHANGELOG.md](../../../../CHANGELOG.md)

