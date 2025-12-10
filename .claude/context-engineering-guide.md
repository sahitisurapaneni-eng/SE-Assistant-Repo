# Context Engineering Guide

**Purpose:** Document how SE-ASSISTANT agent architecture works, context loading principles, and best practices for editing MDC files to maintain lean, efficient agent context.

**Last Updated:** 2024-12-10

---

## 1. Agent Architecture Overview

SE-ASSISTANT uses a **multi-agent architecture** with one always-loaded orchestrator and six specialized agents loaded on-demand.

### 1.1. Agent Roster

| Agent | File | alwaysApply | Size | Loaded When |
|-------|------|-------------|------|-------------|
| **Orchestrator** | `.cursor/rules/orchestrator.mdc` | `true` | ~535 lines | Always (foundation) |
| **Account Manager** | `.cursor/rules/account-manager.mdc` | `false` | ~850 lines | Merchant folder operations, Salesforce sync |
| **Solutions Architect** | `.cursor/rules/solutions-architect.mdc` | `false` | ~780 lines | Architecture design, API research, technical assessments |
| **SE Coach** | `.cursor/rules/se-coach.mdc` | `false` | ~950 lines | Discovery frameworks, demo methodology, coaching |
| **Editor Shoppy** | `.cursor/rules/editor-shoppy.mdc` | `false` | ~550 lines | Content editing, Shopify values alignment |
| **Setup Handler** | `.cursor/rules/setup-handler.mdc` | `false` | ~450 lines | Onboarding and setup workflows |
| **Troubleshooting** | `.cursor/rules/troubleshooting.mdc` | `false` | ~350 lines | MCP diagnostics and repair |

**Total when all loaded:** ~4,465 lines (rare - typically 1-2 agents active)
**Typical session:** Orchestrator (535) + 1 agent (~800) = ~1,335 lines

### 1.2. How Agent Loading Works

**Mechanism:** Cursor uses two mechanisms to decide which agents to load:

1. **`alwaysApply: true`** (Orchestrator only)
   - Loaded in every conversation
   - Provides universal principles, core identity, MCP configuration
   - Acts as foundation for all specialized agents

2. **`description` field + "Apply Intelligently"** (Specialized agents)
   - Cursor's "apply intelligently" feature uses LLM-based reasoning to determine which agents are relevant
   - Not simple keyword matching - it understands query intent and agent capabilities
   - Example from solutions-architect.mdc:
     ```yaml
     description: Architecture design, app recommendations, platform capability evaluation (does Shopify support X?), technical assessments, GraphQL/API code and validation, integration patterns, Shopify limitations research, diagrams and visualizations.
     ```
   - User asks "How do I integrate with NetSuite?" → Cursor reasons this needs architecture + integration expertise → Loads Solutions Architect
   - User asks "Update Acme Corp merchant folder" → Cursor reasons this needs merchant data management → Loads Account Manager

**Key Insight:** Agent descriptions are **intelligent routing signals**, not just documentation. Cursor's LLM reasons about which agent capabilities match the user's intent.

### 1.3. Agent Collaboration Patterns

**Hierarchy:**
```
Orchestrator (always loaded)
    ↓
├── Account Manager (merchant data, Salesforce)
│   ├─→ Solutions Architect (READ/WRITE access to merchant folders)
│   ├─→ SE Coach (READ access to merchant folders)
│   └─→ Editor Shoppy (READ access to merchant folders)
├── Setup Handler (standalone)
└── Troubleshooting (standalone)
```

**Collaboration Rules:**
- **No circular dependencies** - Clean hierarchy prevents context explosion
- **Orchestrator principles inherited** - All agents get Section 0 and Section 4 (Anti-Hallucination)
- **File access hierarchy:**
  - Account Manager: Owns merchant folders (CRUD)
  - Solutions Architect: READ/WRITE access (bidirectional)
  - SE Coach: READ access (one-way)
  - Editor Shoppy: READ access (one-way)

---

## 2. Context Engineering Principles

### 2.1. The Token Budget Reality

**Available context window:** ~128K tokens (varies by model)
**Typical usage breakdown:**
- User conversation history: ~20K tokens
- System prompts + Cursor overhead: ~10K tokens
- **Agent context budget: ~90K tokens remaining**
- MCP results: Variable (10K-50K depending on query)

**Why this matters:**
- Large agents reduce room for MCP results
- If agents consume 50K tokens → only 40K left for MCP data
- MCP results often contain the actual answer → prioritize MCP space over agent rules

**Benchmark:** Account Manager at 850 lines is approaching the threshold of "too large." Solutions Architect at 780 lines is near the sweet spot.

### 2.2. Core Context Engineering Rules

#### Rule 1: Compression First
Before adding new content, compress existing content.

**Example:**
```markdown
# BEFORE (verbose)
**When you need to search for apps:**
1. First, you should visit the Shopify App Store
2. Then, you should search for the feature name
3. After that, you should review the top 3-5 results
4. Finally, you should provide the app names with ratings

# AFTER (compressed)
**App Search:**
- Visit App Store, search feature name
- Review top 3-5 results
- Provide app names with ratings
```

**Savings:** 4 lines → 3 lines (25% reduction) with same information density.

#### Rule 2: Operational Over Philosophical
Agents need actionable instructions, not lengthy explanations.

**Example:**
```markdown
# BAD (philosophical)
It's important to understand that when we talk about pricing, we need to be very careful because merchants depend on accurate information, and if we get it wrong, it could harm their business decisions. Therefore, we must always verify pricing information from multiple sources to ensure we're providing the most accurate and up-to-date information possible.

# GOOD (operational)
**Pricing questions:** MUST cross-validate (2+ Tier 1 sources), quote exact text
```

**Why:**
- BAD: 4 lines, no clear action
- GOOD: 1 line, clear enforcement

#### Rule 3: Remove Before Adding
Net negative or neutral line count is the goal for enhancements.

**Framework:**
```
Enhancement proposal:
- Lines to add: +50
- Lines to compress/remove: -50
- Net change: 0 (acceptable)

vs.

Enhancement proposal:
- Lines to add: +50
- Lines to compress/remove: 0
- Net change: +50 (requires justification)
```

**Justification test:** "Does this +50 line addition improve accuracy by >10%?" If no, compress more.

#### Rule 4: Examples Over Long Rules
One example teaches better than three bullet points.

**Example:**
```markdown
# VERBOSE (3 lines of rules)
- Always include URLs
- Always quote exact text
- Always flag when inferring

# CONCISE (1 example demonstrates all 3)
✅ CORRECT: According to help.shopify.com: "PayPal Wallet fees are 2.9% + 30¢" [URL]
❌ WRONG: Fees are probably similar to Shopify Payments (no URL, inference not flagged)
```

**Why:** Example shows all three rules in context, easier to learn from.

#### Rule 5: Priority-Based Loading
Put high-priority content at the top, low-priority at the bottom.

**Rationale:**
- Cursor loads agents sequentially
- If context window truncates, bottom content is cut first
- Critical rules should be in top 25% of file

**Structure:**
```markdown
# Agent Name

[HIGH PRIORITY - Top 25%]
- Query Type Recognition
- Core Principles
- Anti-Hallucination Rules

[MEDIUM PRIORITY - Middle 50%]
- Research Workflows
- MCP Usage
- Response Formats

[LOW PRIORITY - Bottom 25%]
- Edge Cases
- Examples
- Appendices
```

#### Rule 6: Measurable Impact Test
Before adding content, ask: "Can I measure if this improves results?"

**Examples:**
- ✅ "Pricing questions require cross-validation" → Measurable (did agent cross-validate?)
- ❌ "Think carefully about your answer" → Not measurable (how do you test "careful thinking"?)

**Corollary:** If you can't test it, it's probably philosophical fluff. Remove it.

---

## 3. Editing MDC Files: Lean Principles

### 3.1. Before You Edit: The Pre-Edit Checklist

Before touching any agent file:
- [ ] **Read the full agent first** - Understand net changes you're introducing
- [ ] **Identify redundancy** - Is this content already in Orchestrator (inherited by all agents)?
- [ ] **Calculate net change** - Lines added minus lines removed
- [ ] **Justify growth** - If net positive, can you articulate why it's worth the token cost?

### 3.2. The Enhancement Workflow

**Step 1: Audit Current State**
- Read full agent file
- Identify sections with low information density (verbose prose, repetitive examples)
- Note sections that could be compressed

**Step 2: Calculate Net Change**
```
Proposed additions: +X lines
Identified compressions: -Y lines
Net change: X - Y lines
```

**Target: Net change ≤ 0 lines (neutral or negative growth)**

**Step 3: Implement High-Value Additions Only**
Ask for each proposed addition:
- Does this operationalize an existing principle?
- Does this fix a documented hallucination?
- Is this measurable and testable?

If "no" to all three → Don't add it.

**Step 4: Compress Low-Value Content**
Common compression targets:
- Verbose explanations → Bullet points
- Multiple examples showing same concept → One strong example
- Philosophical context → Operational rules
- Redundant sections → Consolidate

**Step 5: Test Adaptive Behavior**
After editing, verify:
- Simple queries still get fast responses (no checklist fatigue)
- Complex queries still trigger deeper analysis (no over-compression)
- Agent still adapts format based on context (no rigid rules)

### 3.3. Red Flags in Agent Design

**🚩 Warning Signs of Over-Engineering:**

1. **Checklist Fatigue**
   - Multiple 4+ item checklists
   - "Before doing X, check if A, B, C, D, E..."
   - **Fix:** Convert to auto-detection ("If query contains 'fee' → cross-validate")

2. **Rigid Decision Trees**
   - "If A, then B, else if C, then D, else if E, then F..."
   - **Fix:** Provide principles, let agent adapt: "Prioritize X over Y, balance Z"

3. **Meta-Commentary**
   - "It's important to understand that..."
   - "We must always remember..."
   - **Fix:** Delete. Just state the rule.

4. **Duplicate Principles**
   - Same rule in Orchestrator AND specialized agent
   - **Fix:** Remove from specialized agent (inherited from Orchestrator)

5. **Hypothetical Examples**
   - "For example, if a merchant wanted to..."
   - **Fix:** Use real examples from known-issues.md or user feedback

### 3.4. Good Compression Examples

**Example 1: URL Collection Protocol**

```markdown
# BEFORE (40 lines)
**URL Collection Protocol (CRITICAL):**

Every MCP query must capture source URL - not just content. SEs need shareable links for merchant communications.

**Why URLs Matter:**
When SEs communicate with merchants, they need to provide clickable links...

**MCP URL Sources:**
- **shopify-dev**: The fetch_full_docs function returns a path. You must construct the full URL by combining https://shopify.dev with the returned path.
  - Example: If path is "/docs/api/admin-graphql", construct "https://shopify.dev/docs/api/admin-graphql"
...
[35 more lines of examples and explanations]

# AFTER (10 lines - 75% reduction)
**URL Collection Protocol:**

| MCP | URL Source | Example |
|-----|------------|---------|
| shopify-dev | Construct: `https://shopify.dev[path]` | `/docs/api` → `https://shopify.dev/docs/api` |
| support-core | Returns URLs directly | `help.shopify.com/...` |
| vault-mcp | Returns Vault URLs (mark [INTERNAL-ONLY]) | `vault.shopify.io/...` |
| gworkspace-mcp | Returns Drive URLs (mark [INTERNAL-ONLY]) | `drive.google.com/...` |

No URL = No Citation: Note "[Internal data - no public documentation]"
```

**Why better:**
- Same information in 10 lines vs 40 lines
- Table format is scannable
- One example per MCP, not five examples of the same pattern

**Example 2: Inference Guard**

```markdown
# BEFORE (30 lines with elaborate checklist)
### Inference Guard (Pre-Answer Checklist)

Before stating any fact about pricing, fees, capabilities, or technical specifications:

**Checklist:**
- [ ] Can I quote the exact source text?
- [ ] Am I making a logical leap from related information?
- [ ] If inferring: Have I explicitly flagged this as an inference?
- [ ] If uncertain: Have I stated "I don't know" and offered to research further?

**Decision Tree:**
[ASCII tree diagram with 15 lines]

**Examples:**
[3 scenarios with 12 lines of examples]

# AFTER (4 lines - 87% reduction)
**High-Risk Query Enforcement:**
- **Pricing/fees** → MUST cross-validate (2+ Tier 1 sources), quote exact text
- **Capabilities** → Quote exact documentation text with URL
- **Inferences** → Flag explicitly: "Based on [source], I infer [conclusion], but I cannot confirm without explicit documentation"
```

**Why better:**
- No checklist fatigue (auto-detection via keywords)
- No elaborate decision tree (principles are clear)
- Examples removed (the rules are self-explanatory)
- Operational enforcement, not ceremony

---

## 4. The PayPal Wallet Case Study

**Real incident that motivated v8.13 enhancements.**

### 4.1. What Happened

**Date:** 2024-12-09
**Reporter:** Chris Long
**Query:** "What are PayPal Wallet processing fees?"

**SA Response:** Inferred fees = Shopify Payments credit card rates
**Reasoning:** "PayPal Wallet is bundled with Shopify Payments" + "Fees depend on plan"
**Problem:** Documentation never explicitly stated fees are the same

**User Quote:**
> "My error was an inference, not a documented fact... I incorrectly inferred that because PayPal Wallet is integrated into Shopify Payments and payouts are bundled together, the processing rates would also match... That was an assumption I should not have made."

### 4.2. Root Cause Analysis

**What failed:**
1. No citation protocol → Paraphrased instead of quoting exact text
2. No inference flagging → Presented inference as fact
3. No red flag detection → Didn't recognize "pricing question = high risk"
4. Weak enforcement → Orchestrator had "Never synthesize pricing" but not enforced

**What didn't fail:**
- Query type recognition (SA correctly identified it as a pricing question)
- MCP routing (SA queried appropriate sources)
- Response format (SA provided structured answer)

**Key insight:** Infrastructure existed, but enforcement was weak. Needed operational rules, not more principles.

### 4.3. The Over-Engineered First Draft

**Initial spec proposed:**
- Citation Protocol (35 lines with 4-rule checklist)
- Inference Guard (30 lines with 4-item checklist, decision tree, examples)
- Red Flag Detection System (45 lines with 5 conditions, sub-rules)
- Source Authority Tiers (enhanced with elaborate decision trees)
- Audience-Aware Routing (25 lines)
- MCP Strategy by Question Type (45 lines with tables)

**Total:** +180 lines added, -130 lines removed = **+50 lines net (6.5% growth)**

**Problems identified:**
1. **Architectural misunderstanding** - Missed that Orchestrator is `alwaysApply: true`
2. **Checklist fatigue** - Multiple 4+ item checklists for every query
3. **Ignored adaptive behavior** - SA already had Query Type Recognition (lines 14-41)
4. **Token budget impact** - +50 lines = 3.8% overhead on EVERY SA query
5. **Fought existing design** - Rigid checklists vs SA's existing adaptive scaling

### 4.4. The Lightweight Solution

**Final implementation:**
- Orchestrator: +3 lines (universal principles)
- Solutions Architect: +8 lines (operational enforcement)
- **Total: +11 lines (0.8% growth)**

**Orchestrator additions (Section 4.1, after line 478):**
```markdown
7. **Quote exact sources** for pricing, fees, capabilities, limitations - no paraphrasing
8. **Flag inferences explicitly**: "Based on X, I infer Y, but cannot confirm without documentation"
9. **Pricing/fees require cross-validation**: Query 2+ Tier 1 sources, flag conflicts
```

**Solutions Architect additions (after line 68):**
```markdown
**High-Risk Query Enforcement:**
- **Pricing/fees** (fee, rate, cost, pricing, charge) → MUST cross-validate (2+ Tier 1 sources), quote exact text
- **Capabilities** ("Does Shopify support X?") → Quote exact documentation text with URL
- **Limitations** → State "I cannot find documentation for [X]" if none exists, offer to check alternatives
- **Inferences** → Flag explicitly: "Based on [source], I infer [conclusion], but I cannot confirm without explicit documentation"
```

**Why this works:**
- ✅ **Universal principles in Orchestrator** - ALL agents benefit (Account Manager, SE Coach, etc.)
- ✅ **Operational enforcement in SA** - Auto-detects red flags via keywords
- ✅ **Preserves adaptive behavior** - No checklists, just rules
- ✅ **Minimal token overhead** - 11 lines vs 50 lines (78% reduction)
- ✅ **Measurable impact** - Can test with pricing queries

### 4.5. Success Criteria

**Primary Goal:** Prevent PayPal Wallet-style hallucinations

**Test Queries:**
1. "What are PayPal Wallet processing fees?"
2. "Does Shopify support serial number tracking?"
3. "What are the fees for Shopify Markets?"
4. "Can Shopify handle 10M SKUs?"
5. "Does Stripe integrate with Shopify?"

**Expected Behavior:**
- Query contains "fees" → Red flag detected → Cross-validate with 2+ Tier 1 sources
- Quote exact text from documentation
- If inferring: "Based on X, I infer Y, but I cannot confirm without explicit documentation"
- If no documentation: "I cannot find documentation for [X]. Let me check [alternative source]"

**Long-term Metrics:**
- Zero reported hallucinations on pricing/fees (next 30 days)
- User feedback: "More accurate", "Cites sources better"
- No performance regression (response time maintained)

---

## 5. Context Engineering Best Practices

### 5.1. When Adding Content

**Ask these questions BEFORE adding:**

1. **Inheritance Check:** "Is this principle already in Orchestrator?"
   - If yes → Don't duplicate in specialized agent
   - If no → Consider if it should be in Orchestrator (applies to all agents?)

2. **Operational Test:** "Can I write a test for this?"
   - If yes → It's operational, proceed
   - If no → It's philosophical, remove

3. **Compression Opportunity:** "What can I compress to offset this addition?"
   - Target: Net neutral or negative line count
   - Find verbose sections, repetitive examples, philosophical prose

4. **Adaptive Impact:** "Will this slow down simple queries?"
   - If yes → Convert checklist to auto-detection
   - If no → Proceed

5. **Token Budget:** "Is this worth the context window cost?"
   - +10 lines = ~300 tokens (small cost)
   - +50 lines = ~1,500 tokens (significant cost, needs strong justification)

### 5.2. When Removing Content

**Compression targets (safe to compress):**

1. **Verbose prose** → Bullet points
   - "It's important to understand that when working with..." → "When working with X: [rule]"

2. **Multiple examples of same pattern** → One strong example
   - 3 examples showing "quote exact text" → 1 example showing ✅ vs ❌

3. **Philosophical context** → Delete or compress to 1 line
   - "Why this matters: [3 paragraphs]" → "Why: [1 sentence]"

4. **Decision trees** → Principles
   - "If A then B, else if C then D, else if E then F" → "Prioritize A > C > E"

5. **Redundant sections** → Consolidate
   - "Source Priority" + "MCP Routing" covering same content → One section

**Warning: Don't compress these:**

1. **Operational rules** - "MUST cross-validate pricing" (actionable)
2. **Agent descriptions** - Used by Cursor's "apply intelligently" feature for intelligent routing
3. **MCP configuration examples** - Needed for troubleshooting
4. **Template references** - File paths and structures

### 5.3. Collaboration Between Claude Code and Cursor

**Context Separation:**
- **Claude Code** (`.claude/` files, not tracked in git)
  - Development perspective (architecture decisions, context engineering)
  - This guide, known-issues.md, sa-research-protocol-spec.md
  - Personal sandbox for testing ideas

- **Cursor** (`.cursor/rules/` agents, tracked in git)
  - User perspective (SE using the assistant)
  - Production agents (orchestrator.mdc, account-manager.mdc, etc.)
  - Shared across team

**Workflow:**
1. **Ideate in Claude Code** - Test ideas, document issues, write specs
2. **Experiment on will-se-sandbox** - Test changes locally
3. **Branch from main** - Create feature branch for clean PR
4. **Cherry-pick changes** - Apply tested changes to feature branch
5. **PR to staging → main** - Team review and merge

---

## 6. Quick Reference

### 6.1. Agent Editing Checklist

Before editing any MDC file:
- [ ] Read full agent first (understand current structure)
- [ ] Check if content already in Orchestrator (avoid duplication)
- [ ] Calculate net line change (additions - removals)
- [ ] Justify if net positive (>0 lines added)
- [ ] Test with simple + complex queries (preserve adaptive behavior)

### 6.2. Common Editing Patterns

**Pattern 1: Adding Enforcement to Existing Principle**
```markdown
# Orchestrator already has:
2. **Never synthesize** capabilities, pricing, technical details

# Add operational enforcement to specialized agent:
**High-Risk Query Enforcement:**
- **Pricing/fees** → MUST cross-validate (2+ sources), quote exact text
```

**Pattern 2: Converting Checklist to Auto-Detection**
```markdown
# BEFORE (checklist)
Before answering pricing questions:
- [ ] Have I queried 2+ sources?
- [ ] Have I cross-validated?
- [ ] Have I quoted exact text?

# AFTER (auto-detection)
**Pricing/fees** (fee, rate, cost, charge) → MUST cross-validate (2+ sources), quote exact text
```

**Pattern 3: Compressing Verbose Examples**
```markdown
# BEFORE (3 examples, 15 lines)
Example 1: [Scenario]
[5 lines of example]

Example 2: [Scenario]
[5 lines of example]

Example 3: [Scenario]
[5 lines of example]

# AFTER (1 example, 3 lines)
✅ CORRECT: [Best practice in action]
❌ WRONG: [Common mistake]
```

### 6.3. Red Flag Keywords

**When you see these in agent files, consider compressing:**
- "It's important to..."
- "We must always remember..."
- "Before doing X, make sure you..."
- Multiple 4+ item checklists
- "Step 1, Step 2, Step 3..." (unless it's a procedure)
- Decision trees with >3 branches

**When you see these, keep them:**
- "MUST [action]" (operational enforcement)
- "→" arrows (show decision flow)
- Tables (compressed information)
- Keywords in parentheses: `(fee, rate, cost)` (auto-detection)

---

## 7. Version History

- **v1.0 (2024-12-10):** Initial guide created
  - Documented agent architecture (alwaysApply + description routing)
  - Established lean principles for MDC editing
  - Added PayPal Wallet case study
  - Defined context engineering best practices

---

**Next:** When editing agents, refer to this guide to maintain lean, efficient context across all MDC files.
