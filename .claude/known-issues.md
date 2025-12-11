# Known Issues & Gaps

**Purpose:** Track active bugs, regressions, and gaps discovered during development.

---

## 🔴 Active Issues

### Meeting Transcript Classification Gap
**Discovered:** 2024-12-10
**Reported by:** Ben Homer, Stephen Brook
**Impact:** HIGH - Meeting transcripts being saved to `emails/` instead of `meeting-notes/`, losing full transcript content

**Problem:**
- Gemini Notes emails contain summaries only
- Full transcripts are in linked Google Docs
- Gmail MCP results save everything to `raw-files/emails/` without content classification
- No logic to detect "this email is actually a meeting note" and route appropriately

**Status:** 🟡 In Progress (Ben Homer)
**Branch:** `origin/feature/v8.12-content-classification`
**Solution:**
- Content Classification Protocol (Section 11.5.0) - Routes content by type, not source
- Full Transcript Extraction (Section 11.5.0.1) - Fetches from linked Google Docs
- Meeting note patterns: "Gemini Notes", "Transcript", "Call Summary", etc.

**Changes:**
- `.cursor/rules/account-manager.mdc` (+127 lines)
- `.cursor/rules/orchestrator.mdc` (minor)
- `CHANGELOG.md` (+95 lines)

**Next Steps:**
- [ ] Ben completes testing
- [ ] Merge v8.12 → staging → main
- [ ] Validate transcript extraction works end-to-end

---

### Inference/Hallucination: PayPal Wallet Fee Misinformation
**Discovered:** 2024-12-09 (reported Monday)
**Reported by:** Chris Long
**Impact:** CRITICAL - SE Assistant provided incorrect fee information based on faulty inference

**Problem:**
- User asked about PayPal Wallet processing fees
- SE Assistant inferred fees = Shopify Payments credit card rates
- Inference based on: "PayPal Wallet bundled with Shopify Payments" + "Fees depend on your Shopify plan"
- **Documentation never explicitly stated fees are the same**
- SE Assistant filled knowledge gap with assumption instead of stating uncertainty

**Root Cause:**
- "Accuracy Over Speculation" principle exists but isn't enforced strongly enough
- No citation protocol - didn't quote exact text from docs
- No inference flagging - didn't explicitly state "I'm inferring X from Y"
- No uncertainty markers when making logical leaps

**User Quote:**
> "My error was an inference, not a documented fact... I incorrectly inferred that because PayPal Wallet is integrated into Shopify Payments and payouts are bundled together, the processing rates would also match... That was an assumption I should not have made."

**Status:** 🟡 In Progress
**Priority:** CRITICAL (accuracy is core principle)
**Affected Agents:** Solutions Architect (primary), Account Manager (any agent answering merchant questions)
**Branch:** `feature/v8.13-sa-research-protocol`

**Solution Implemented: Lightweight Operational Principles (+11 lines)**

**Changes Made:**
1. **Orchestrator Section 4.1** (+3 lines after line 478):
   - Added citation requirement: Quote exact sources, no paraphrasing
   - Added inference flagging: "Based on X, I infer Y, but cannot confirm without documentation"
   - Added cross-validation requirement: Pricing/fees require 2+ Tier 1 sources

2. **Solutions Architect Section 2** (+8 lines after line 68):
   - Added High-Risk Query Enforcement section
   - Auto-detection keywords: fee, rate, cost, pricing, charge
   - Operational rules for pricing, capabilities, limitations, inferences
   - No checklists - auto-triggers based on query content

**Why Lightweight Approach:**
- Initial spec proposed +50 lines (6.5% growth) with multiple checklists
- Context engineering analysis revealed over-engineering concerns
- Final implementation: +11 lines (0.8% growth) preserves adaptive behavior
- Orchestrator principles inherited by ALL agents (universal benefit)
- See `.claude/context-engineering-guide.md` for full rationale

**Testing:** Test queries pending after merge

---

**Original Proposed Solutions (Not Implemented):**

**Option 1: Citation Protocol (Recommended)**
Add to all agents that query MCPs:
```markdown
### Citation Protocol (MANDATORY)

When answering questions based on MCP queries:

1. **Quote exact text** from documentation:
   ✅ "According to Shopify Help Center: '[exact quote]'"
   ❌ "The documentation says that..." [paraphrased]

2. **Flag inferences explicitly**:
   ✅ "The docs state X. Based on this, I infer Y, but I cannot confirm without explicit documentation."
   ❌ Stating inference as fact

3. **Use uncertainty markers** when info is incomplete:
   ✅ "I don't have documentation confirming the exact fees. Let me search support-core for 'PayPal Wallet processing fees' to get the precise answer."
   ❌ Filling gaps with assumptions

4. **Suggest additional queries** rather than inferring:
   ✅ "The docs don't explicitly state this. Should I check [alternative source]?"
   ❌ "It's probably X because Y"
```

**Option 2: Inference Guard (Additional Layer)**
Add to Orchestrator (applies to all agents):
```markdown
### Inference Guard

Before stating any fact about pricing, fees, capabilities, or technical specifications:
- [ ] Can I quote the exact source text?
- [ ] Am I making a logical leap from related information?
- [ ] If inferring: Have I explicitly flagged this as an inference?
- [ ] If uncertain: Have I stated "I don't know" and offered to research further?

**NEVER:** Present inferences as documented facts
**ALWAYS:** State uncertainty when documentation is incomplete
```

**Option 3: MCP Response Validation**
Add validation layer after MCP queries:
- Parse MCP response for exact match to user question
- If no exact match found, flag as "partial information - inference required"
- Require user confirmation before sharing inferred answers

**Next Steps:**
- [ ] Ben reviews Chris's full thread to identify exact failure point
- [ ] Decide on solution approach (likely Option 1 + Option 2 combined)
- [ ] Implement in affected agents (Solutions Architect, Account Manager primary targets)
- [ ] Add to Orchestrator core principles (applies universally)
- [ ] Test with similar ambiguous queries (fees, pricing, technical specs)

---

## 🟡 Planned Fixes

### Salesforce Field Format Migration
**Priority:** MEDIUM
**Related to:** PR #38 - Formatting changes (plain text → HTML)

**Issue:**
- Existing merchant `personal-config.md` files may have old plain text format
- Account Manager expects HTML format per template
- No migration script to update existing configs

**Potential Impact:**
- Gumloop webhook failures (format mismatch)
- Salesforce writes with wrong formatting

**Suggested Fix:**
- Migration script or validation check in account-manager
- Detect old format, prompt user to update
- Or: Support both formats with auto-detection

---

## 🟢 Recently Resolved

### .gitignore Claude Code Development Context
**Resolved:** 2024-12-10 (commit 27af3e0)
**Issue:** `.claude/` directory being tracked in git
**Fix:** Added `.claude/` to `.gitignore` - keeps development context local

---

## 📝 Enhancement Backlog

### Ideas for Future Improvements
- Auto-detect merchant timezone from calendar/email patterns
- Smart retry logic for MCP failures (exponential backoff)
- Validation layer for all Gumloop writes (pre-flight checks)
- Performance profiling for large merchant syncs

---

**Last Updated:** 2024-12-10 (added PayPal Wallet hallucination issue)