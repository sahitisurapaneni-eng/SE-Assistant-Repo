# Merchant Sync - Quick Reference Card

**Version:** 1.1  
**Last Updated:** January 12, 2026

---

## 🎯 ONE-LINE SUMMARY

User says "run the sync" → Scan timestamps → Calculate lookback → Execute batch sync → Update files → Report summary

---

## ⚡ TRIGGER PHRASES (Execute Immediately)

```
"run the sync"
"run sync"
"sync merchants"
"update merchant context"
```

**Action:** NO questions, execute immediately

---

## 🔧 CORRECT MCP TOOL NAMES

```javascript
// Gmail
mcp_gworkspace_read_mail

// Slack  
mcp_slack-mcp_get_messages   // action: "search"

// Drive
mcp_gworkspace_search_drive
```

**Common Mistakes:**
- ❌ `mcp_gworkspace-mcp_read_mail`
- ❌ `mcp_playground-slack-mcp_slack_search`
- ❌ `mcp_slack-mcp_slack_search`

---

## 📅 LOOKBACK CALCULATION

```bash
# Get most recent file timestamp
cd merchants/
find . -type f \( -name "slack.md" -o -path "*/emails/*" \) -exec ls -lt {} + | head -1

# Extract date → Calculate days since last sync → Use as lookback
# Example: Last file = Nov 14 → Today = Nov 17 → Use after:2025-11-14
```

**Rules:**
- 0-3 days: Use exact last file date
- 4-7 days: Use exact last file date
- 8-14 days: Use exact last file date
- 14+ days: ASK user for lookback period

---

## 🚀 EXECUTION STEPS (5-Minute Flow)

**Step 1:** Preflight lookback (prefer `raw-files/sync-history.md`) + normalize if needed (30 sec)  
**Step 2:** Execute batched Gmail + Slack queries (2-3 min)  
**Step 3:** Save new artifacts (dedupe by Message ID) (30 sec)  
**Step 4:** Drive (incremental = folder-scoped only; skip if unscoped) (0-60 sec)  
**Step 5:** Update sync metadata + summary (30 sec)

**Total:** 5 minutes for 27 merchants

---

## 📊 BATCH PROCESSING

```javascript
// Process 3-4 merchants at a time (6-8 parallel tool calls)
Batch 1: Arsenal, Riverford, Fred Perry
Batch 2: Essentiel, Vivobarefoot, Wourth
Batch 3: Pentland, Indeks, Moda
... continue ...
```

---

## ✅ AUTO-UPDATE CHECKLIST

**For Each Merchant with Activity:**
- [ ] Save key emails to `raw-files/emails/`
- [ ] Update `raw-files/slack.md` (prepend new content)
- [ ] Update briefing "Last Updated" date
- [ ] Add timeline entries
- [ ] Add new stakeholders
- [ ] Mark completed action items
- [ ] Add upcoming meetings

---

## 🐛 ERROR RECOVERY

**Wrong Tool Name Error:**
→ Check merchant-sync-protocol.md Section 3 for correct names

**No Results:**
→ Normal, log as "No activity", continue to next merchant

**Drive returns thousands of results:**
→ You used an unscoped `fullText contains` query. In v8.18, incremental sync defaults to folder-scoped Drive only.

**Auth Error:**
→ See `troubleshooting.mdc` for diagnostics

**Rate Limit:**
→ Reduce batch size, add 5-second delays

---

## 📖 FULL DOCUMENTATION

**Setup/Migration:** `/workflows/core/setup-workflow.md`  
**Complete Protocol:** `/workflows/core/merchant-sync-protocol.md`  
**Troubleshooting:** `troubleshooting.mdc`  
**Agent Rules:** `.cursor/rules/account-manager.mdc` Section 11

---

**Print This:** Keep as reference when executing syncs

