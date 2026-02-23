# Setup Workflow - Detailed Procedures

**Purpose:** Step-by-step implementation guide for SE Assistant setup. Complete procedures for all 10 steps with exact prompts, code, and error handling.

---

## Prerequisites Bootstrap Script

**Before starting setup, run this script to verify/install prerequisites:**

```bash
#!/bin/bash

# Prerequisites Bootstrap for SE Assistant Setup

echo "🔧 Checking prerequisites..."

# Homebrew
if ! command -v brew &> /dev/null; then
    echo "❌ Homebrew not found. Install from https://brew.sh"
    exit 1
fi
echo "✅ Homebrew installed"

# uv/uvx (Python package manager)
if ! command -v uv &> /dev/null; then
    echo "📦 Installing uv..."
    brew install uv
fi
echo "✅ uv installed"

# Node/npx
if ! command -v node &> /dev/null; then
    echo "📦 Installing Node.js..."
    brew install node
fi
echo "✅ Node.js installed"

# gcloud CLI
if ! command -v gcloud &> /dev/null; then
    echo "📦 Installing Google Cloud SDK..."
    brew install --cask google-cloud-sdk
fi
echo "✅ gcloud CLI installed"

# Quick CLI
if ! command -v quick &> /dev/null; then
    echo "📦 Installing Quick CLI..."
    npm install -g @shopify/quick-cli
fi
echo "✅ Quick CLI installed"

# uv.toml fix
if [ ! -f "uv.toml" ]; then
    echo "📝 Creating uv.toml..."
    cat > uv.toml << EOF
[tool.uv]
version = "0.1.0"
EOF
fi
echo "✅ uv.toml exists"

echo ""
echo "✅ All prerequisites installed!"
```

---

## Step 1: Welcome & Explain

**Prompt to User:**
```
Welcome to SE Assistant setup! 🎉

SE Assistant is an AI-powered Solutions Engineering assistant for Shopify Large/Enterprise merchants. It helps you:
- Manage merchant context and sync from Gmail, Slack, Drive, and Salesforce
- Generate daily briefings with calendar and task priorities
- Draft technical assessments and briefing documents
- Prepare for calls with merchant context
- Track opportunities and launch cases

This setup will configure:
- 12 MCP (Model Context Protocol) connections
- Your personal configuration (Salesforce ID, quarter dates, preferences)
- Email style profile learning
- Calendar rules and work hours
- Optional Gumloop flows for Salesforce updates

Estimated time: 15-20 minutes

Let's begin!
```

---

## Step 1.5: MCP Setup & Repair

### Backup Existing Config

```bash
# Backup existing mcp.json
if [ -f ~/.cursor/mcp.json ]; then
    cp ~/.cursor/mcp.json ~/.cursor/mcp.json.backup
    echo "✅ Backed up existing mcp.json"
fi
```

### MCP JSON Templates

**Reference:** See troubleshooting skill for complete JSON templates for all 12 MCPs.

**Key MCPs to validate:**

1. **gworkspace-mcp** - Google Workspace (Gmail, Calendar, Drive)
2. **revenue-mcp** - Salesforce/Salesloft
3. **playground-slack-mcp** - Slack
4. **se-ntral** - Cross-SE intelligence
5. **gumloop-mcp-tools** - Salesforce writes
6. **support-core** - Help docs
7. **vault-mcp** - Internal KB
8. **data-portal-mcp** - Analytics
9. **scout** - Merchant feedback
10. **dev-mcp** - shopify.dev
11. **vault-set-search** - Vault search
12. **vault-mcp** - Vault resources

**Validation Logic:**
```javascript
// For each MCP in mcp.json:
1. Check if entry exists
2. Validate required fields (varies by MCP)
3. Check for placeholder tokens (e.g., "YOUR_API_KEY")
4. Validate file paths exist (for client_secrets.json, etc.)
5. Check for URL-decoded cookies (Slack)
6. Repair missing fields using templates
```

**Repair Actions:**
- Add missing required fields
- Fix typos in field names
- Replace placeholder tokens with prompts
- Validate file paths
- Fix URL-encoded cookies

---

## Step 2: VPN/Network Preflight

**Cloudflare WARP Check:**
```bash
# Check if Cloudflare WARP is running
if pgrep -x "CloudflareWARP" > /dev/null; then
    echo "✅ Cloudflare WARP connected"
else
    echo "⚠️ Cloudflare WARP not detected. Please connect VPN."
    echo "   MCP connections may fail without VPN."
fi
```

**Network Test:**
```bash
# Test MCP connectivity (quick test)
# Attempt simple MCP call (e.g., get_identity_tool)
# If fails → Prompt user to connect VPN
```

**Error Handling:**
- If MCPs fail → Prompt: "Please connect Cloudflare WARP VPN and retry"
- Continue setup but flag MCP validation as pending

---

## Step 3: Auto-Fetch Salesforce ID

**Use revenue-mcp:**
```javascript
// Call get_identity_tool
mcp_revenue-mcp_get_identity_tool({
    _user_context: "Setup workflow - fetching Salesforce UserId"
})

// Extract from response:
// - Salesforce UserId (Id field)
// - Email
// - Role
```

**Fallback to Manual Entry:**
```
If auto-fetch fails, please provide:
1. Your Salesforce UserId (starts with 005...)
2. Your email address
3. Your role (default: Solutions Engineer)

You can find your UserId by running this SOQL query in Salesforce:
SELECT Id, Email FROM User WHERE Email = 'your.email@shopify.com'
```

**Store in config:**
```yaml
salesforce_user_id: 005...
email: your.email@shopify.com
role: Solutions Engineer
```

---

## Step 4: Auto-Detect Quarter Dates

**Quarter Calculation Logic:**
```javascript
const today = new Date();
const month = today.getMonth() + 1; // 1-12
const year = today.getFullYear();

let quarter, startDate, endDate;

if (month >= 1 && month <= 3) {
    quarter = `Q1 ${year}`;
    startDate = `${year}-01-01`;
    endDate = `${year}-03-31`;
} else if (month >= 4 && month <= 6) {
    quarter = `Q2 ${year}`;
    startDate = `${year}-04-01`;
    endDate = `${year}-06-30`;
} else if (month >= 7 && month <= 9) {
    quarter = `Q3 ${year}`;
    startDate = `${year}-07-01`;
    endDate = `${year}-09-30`;
} else {
    quarter = `Q4 ${year}`;
    startDate = `${year}-10-01`;
    endDate = `${year}-12-31`;
}
```

**Shopify Fiscal Quarters:**
- Q1: Jan 1 - Mar 31
- Q2: Apr 1 - Jun 30
- Q3: Jul 1 - Sep 30
- Q4: Oct 1 - Dec 31

**Store in config:**
```yaml
quarter: Q1 2026
start_date: 2026-01-01
end_date: 2026-03-31
```

---

## Step 4.5: Learn Email Style Profile

**Query Gmail for Sent Emails:**
```javascript
// Fetch 20-25 sent emails
mcp_gworkspace_read_mail({
    query: "from:your.email@shopify.com",
    max_results: 25,
    include_body: true
})
```

**Analyze Patterns:**
```javascript
// Analyze:
// 1. Greeting patterns (Hi, Hello, Hey, [Name],)
// 2. Closing patterns (Best, Thanks, Cheers, [Name])
// 3. Formality level (formal, casual, professional)
// 4. Signature style (name only, name + title, full signature)
// 5. Tone indicators (emojis, exclamation marks, length)
```

**Write to Config:**
```yaml
email_style_profile:
  greeting: "Hi [Name],"
  closing: "Best,"
  formality: "professional"
  signature: "[Name]"
  tone: "friendly but professional"
  examples:
    - "Hi John, Thanks for the update..."
    - "Best, [Name]"
```

**Optional Skip:**
```
Would you like me to analyze your email style from sent emails?
This helps SE Assistant match your writing style when drafting content.

[Yes] - Analyze 20-25 sent emails
[No] - Skip (you can add this manually later)
```

---

## Step 5: Collect Preferences

**Region:**
```
What region do you work in?
[AMER] Americas (US, Canada, Latin America)
[EMEA] Europe, Middle East, Africa
[APAC] Asia Pacific (Australia, Japan, Singapore, etc.)

Region: [AMER]
```

**Segment:**
```
What merchant segment do you primarily work with?
[enterprise] $10M+ deals, complex integrations
[mid-market] $1M-10M deals, moderate complexity
[smb] <$1M deals, simpler deployments
[retail] Physical retail focus (POS, omnichannel)

Segment: [mid-market]
```

**Role:**
```
What's your role? (default: Solutions Engineer)
[Solutions Engineer] [Other: _______]
```

**Account Executives:**
```
Who are your primary Account Executives? (1-2 names)
Primary AE 1: [Full Name]
Primary AE 2: [Full Name or leave blank]
```

**Timezone:**
```
What's your timezone? (e.g., EDT, PST, GMT)
Timezone: [EDT]
```

**Google Drive Folder:**
```
Do you have a Google Drive folder for opportunities?
Folder name: [Your Name SE - Opportunities]
Folder ID: [Get from Drive search or leave blank]
```

**Store in config:**
```yaml
region: AMER
segment: mid-market
role: Solutions Engineer
primary_ae_1: John Doe
primary_ae_2: Jane Smith
timezone: EDT
opportunities_folder: "Your Name SE - Opportunities"
folder_id: [optional, fetched from Drive]
```

**Note:** Region and segment are used for technical assessment template selection:
- Enterprise + $10M+ → Global ENT template
- EMEA region → EMEA template
- Otherwise → AMER/APAC template

---

## Step 5.5: Work Hours & Calendar Rules

### Default Values

```yaml
work_hours:
  start: "09:00"
  end: "17:00"
  timezone: "EDT"

morning_prep_block:
  enabled: true
  start: "09:00"
  end: "10:00"
  days: ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday"]

lunch_hour:
  start: "12:00"
  end: "13:00"

meeting_thresholds:
  continuous_meetings: 120  # minutes
  max_daily_hours: 6
  heavy_meeting_day: 4  # merchant meetings

protected_blocks:
  - title_contains: ["Focus time", "demo prep", "Block", "Planning"]
  - day: "Friday"
    time: "14:00-16:00"
    name: "L&D Time"
  - day: "Friday"
    time: "16:00-17:00"
    name: "Planning"
```

### Customization Flow

```
Would you like to customize your calendar rules?
[Yes] - Customize work hours, prep blocks, thresholds
[No] - Use defaults (9am-5pm, 9-10am prep block, 12-1pm lunch)
```

**If Yes, ask:**
```
Work hours:
Start: [09:00]
End: [17:00]

Morning prep block (9-10am):
Enabled? [Yes/No]

Lunch hour:
Start: [12:00]
End: [13:00]

Meeting thresholds:
Continuous meetings warning: [120] minutes
Max daily meeting hours: [6] hours
Heavy meeting day threshold: [4] merchant meetings

Protected time blocks:
- Focus time blocks? [Yes/No]
- Friday L&D Time (2-4pm)? [Yes/No]
- Friday Planning (4-5pm)? [Yes/No]
```

**Store in config:** See `skills/setup/references/personal-config-template.md` for complete calendar rules structure.

---

## Step 6: Generate personal-config.md

**Template:** Use `skills/setup/references/personal-config-template.md`

**Populate Sections:**
1. **Identity & Context:**
   - Salesforce UserId (from Step 3)
   - Email (from Step 3)
   - Role (from Step 5)
   - Current Quarter (from Step 4)
   - Account Executives (from Step 5)
   - Timezone (from Step 5)
   - Google Drive folder (from Step 5)

2. **Calendar Management Rules:**
   - Work hours (from Step 5.5)
   - Hard boundaries (HB-1 through HB-4)
   - Strong preferences (SP-1 through SP-5)
   - Nice-to-have (NH-1 through NH-4)

3. **Email Style Profile:**
   - Greeting, closing, formality (from Step 4.5)

4. **Salesforce Field Formatting:**
   - SE Next Steps format (default HTML)
   - Launch Case Notes format (default HTML)

5. **Gumloop Configuration:**
   - API key, User ID, saved item IDs (from Step 9)

**Generation:**
```javascript
// Read template
const template = readFile('skills/setup/references/personal-config-template.md');

// Replace placeholders:
template.replace('[YOUR_USER_ID]', salesforceUserId);
template.replace('[YOUR_EMAIL]', email);
template.replace('[Q# YYYY]', quarter);
// ... etc

// Write to personal-config.md
writeFile('personal-config.md', populatedTemplate);
```

**Validation:**
- Check all required fields populated
- Verify date formats (YYYY-MM-DD)
- Check timezone format
- Validate Salesforce UserId format (starts with 005)

---

## Step 7: Optional MCP Alias Installation

**Shell Detection:**
```bash
# Detect shell
if [ -n "$ZSH_VERSION" ]; then
    SHELL_CONFIG="$HOME/.zshrc"
elif [ -n "$BASH_VERSION" ]; then
    SHELL_CONFIG="$HOME/.bashrc"
else
    echo "⚠️ Could not detect shell. Skipping alias installation."
    exit 0
fi
```

**Aliases to Add:**
```bash
# SE Assistant MCP Aliases
alias mcp-refresh='pkill -9 node; pkill -9 python; echo "MCP processes killed. Restart Cursor to refresh."'
alias mcp-full='cat ~/.cursor/mcp.json | jq ".mcpServers"'
alias mcp-status='echo "MCP Status: Check Cursor MCP panel (Cmd+Shift+P → MCP)"'
```

**Append to Shell Config:**
```bash
# Check if aliases already exist
if ! grep -q "mcp-refresh" "$SHELL_CONFIG"; then
    echo "" >> "$SHELL_CONFIG"
    echo "# SE Assistant MCP Aliases" >> "$SHELL_CONFIG"
    echo "alias mcp-refresh='pkill -9 node; pkill -9 python; echo \"MCP processes killed. Restart Cursor to refresh.\"'" >> "$SHELL_CONFIG"
    echo "alias mcp-full='cat ~/.cursor/mcp.json | jq \".mcpServers\"'" >> "$SHELL_CONFIG"
    echo "alias mcp-status='echo \"MCP Status: Check Cursor MCP panel (Cmd+Shift+P → MCP)\"'" >> "$SHELL_CONFIG"
    echo "✅ MCP aliases installed. Run: source $SHELL_CONFIG"
else
    echo "✅ MCP aliases already exist"
fi
```

**Error Handling:**
- If shell detection fails → Skip with note
- If write fails → Provide manual instructions

---

## Step 8: Validate Setup

**Test Salesforce Query:**
```soql
SELECT Id, Name, StageName, CloseDate 
FROM Opportunity 
WHERE Id IN (
    SELECT OpportunityId 
    FROM OpportunityTeamMember 
    WHERE UserId = '[YOUR_USER_ID]'
) 
LIMIT 5
```

**Test Calendar:**
```javascript
mcp_gworkspace_calendar_events({
    calendar_id: "primary",
    time_min: "2026-02-09T00:00:00Z",
    time_max: "2026-02-09T23:59:59Z",
    max_results: 5
})
```

**Test Drive:**
```javascript
mcp_gworkspace_search_drive({
    query: "name contains 'Opportunities'",
    exclude_images: true
})
```

**Report Results:**
```
[Setup] Validation Results:

✅ Salesforce: Connected (found 5 opportunities)
✅ Calendar: Connected (found 3 events today)
✅ Drive: Connected (found opportunities folder)
⚠️ Slack: Not tested (optional)
```

---

## Step 9: Optional Gumloop Flow Setup

**Copy Templates:**
- SE Next Steps flow template
- Launch Case Notes flow template

**Extract Credentials from mcp.json:**
```bash
# Extract Gumloop config
cat ~/.cursor/mcp.json | jq '.mcpServers["gumloop-mcp-tools"]'
```

**Required Fields:**
- `apiKey` - Gumloop API key
- `userId` - Gumloop User ID
- `savedItemIds` - Array of flow IDs (2 flows: SE Next Steps, Launch Case Notes)
- `useWebhookAuth` - true/false

**Update mcp.json:**
```json
{
  "mcpServers": {
    "gumloop-mcp-tools": {
      "apiKey": "your-api-key",
      "userId": "your-user-id",
      "savedItemIds": [
        "6XyrReHhKyXrvLDaaTPNcF",  // SE Next Steps (index 0)
        "new-flow-id"                // Launch Case Notes (index 1)
      ],
      "useWebhookAuth": true
    }
  }
}
```

**Test Flows:**
```javascript
// Test SE Next Steps flow
mcp_gumloop-mcp-tools_start_flow({
    flowId: "6XyrReHhKyXrvLDaaTPNcF",
    inputs: {
        record_id: "test-opportunity-id",
        se_next_steps_value: "<p><strong>Next Steps:</strong> Test update</p>"
    }
})
```

**Formatting Preferences:**
Document HTML formatting rules in personal-config.md (see template for SE Next Steps and Launch Case Notes formats).

**Skip Option:**
```
Would you like to set up Gumloop flows for Salesforce updates?
This enables SE Assistant to update SE Next Steps and Launch Case Notes fields.

[Yes] - Set up flows (requires Gumloop account)
[No] - Skip (you can set up later)
```

---

## Step 10: Setup Complete

**Summary:**
```
[Setup] ✅ Setup Complete!

Configured:
- ✅ 12 MCPs validated and repaired
- ✅ Salesforce UserId: 005...
- ✅ Current Quarter: Q1 2026 (2026-01-01 to 2026-03-31)
- ✅ Email style profile learned
- ✅ personal-config.md generated
- ✅ Calendar rules configured
- ✅ MCP aliases installed (run: source ~/.zshrc)
- ✅ Gumloop flows configured (optional)

Files Created:
- personal-config.md (your personal configuration)
- ~/.cursor/mcp.json.backup (backup of original config)
```

**Next Steps:**
```
Next Steps:

1. Create merchant folders?
   I can query Salesforce for your active opportunities and create folders.
   [Yes] - Create folders for active opportunities
   [No] - Skip (create manually later)

2. Run first merchant sync
   Once folders are created, run: "run the sync"

3. Test daily briefing
   Try: "start my day" to see your morning briefing

4. Test call prep
   Try: "prep me for [merchant name]" before a call
```

**Merchant Folder Creation:**
```soql
-- Query for Primary SE Opportunities
SELECT Id, Name, Account.Name, StageName, CloseDate
FROM Opportunity
WHERE Id IN (
    SELECT OpportunityId
    FROM OpportunityTeamMember
    WHERE UserId = '[YOUR_USER_ID]'
    AND TeamMemberRole = 'Solutions Engineer'
)
AND IsClosed = false
ORDER BY CloseDate ASC

-- Query for Owned Launch Cases
SELECT Id, CaseNumber, Subject, Account.Name, Status, Health__c
FROM Case
WHERE OwnerId = '[YOUR_USER_ID]'
AND RecordType.Name = 'Launch'
AND IsClosed = false
ORDER BY 
    CASE Health__c 
        WHEN 'Red' THEN 1 
        WHEN 'Yellow' THEN 2 
        WHEN 'Green' THEN 3 
        ELSE 4 
    END,
    CreatedDate DESC
```

**Create Folders:**
For each opportunity/case:
1. Create folder: `merchants/[Account Name]/`
2. Initialize briefing-document.md from template
3. Populate with Salesforce data
4. Create raw-files/config.md with Salesforce links

---

## Error Handling Scenarios

### MCP Not Connected
**Symptom:** MCP tool calls fail with "not connected"  
**Action:** 
1. Check `~/.cursor/mcp.json` configuration
2. Verify MCP server is running in Cursor
3. Reference troubleshooting skill for repair

### CloudDo Permit Required
**Symptom:** PII fields return permission errors  
**Action:** 
1. Prompt user to request `sdp-pii` CloudDo permit
2. Reference Vault MCP setup guides
3. Continue setup without PII fields (flag as pending)

### MCPs Red (Validation Failures)
**Symptom:** Multiple MCPs fail validation  
**Action:**
1. Run MCP repair (Step 1.5) with templates
2. Reference troubleshooting skill for JSON templates
3. Validate each MCP individually

### Shell Alias Installation Fails
**Symptom:** Cannot detect shell or write to config  
**Action:**
1. Skip with note
2. Provide manual instructions:
   ```bash
   # Add to ~/.zshrc or ~/.bashrc:
   alias mcp-refresh='pkill -9 node; pkill -9 python'
   alias mcp-full='cat ~/.cursor/mcp.json | jq ".mcpServers"'
   alias mcp-status='echo "Check Cursor MCP panel"'
   ```

### GitHub Error 128
**Symptom:** "Not a git repository"  
**Action:**
1. Prompt user to initialize git: `git init`
2. Or provide workflow manually via web search
3. Fallback to local template if available

---

## Maintenance/Update Flow

**When user says "Update my personal config":**

1. Read existing `personal-config.md`
2. Validate all fields
3. Test MCPs (quick validation)
4. Ask only about missing/invalid fields
5. Update config with new values
6. Regenerate personal-config.md

**When user says "Validate my setup":**

1. Read `personal-config.md`
2. Test all MCPs (Salesforce, Calendar, Drive)
3. Validate MCP configuration in `~/.cursor/mcp.json`
4. Report status:
   - ✅ All MCPs connected
   - ⚠️ Issues found (list)
   - ❌ Critical issues (prompt repair)

---

**Version:** 1.0.0 — Extracted from setup-handler.mdc v10.0
