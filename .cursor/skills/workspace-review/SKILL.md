---
name: workspace-review
description: "Systematic two-phase OODA review process. Completes outstanding merchant work, then identifies systemic workspace improvements. Use for 'review workspace', 'what can we improve', session reviews."
---

# Workspace Review Skill

**Purpose:** Systematic two-phase review process inspired by the OODA (Observe-Orient-Decide-Act) loop. Completes outstanding merchant work, then identifies systemic workspace improvements. Builds institutional learning over time.

**Triggers:** "review workspace", "what can we improve", "OODA review", "session review", "end of session review", "what did we learn today"

**Requires:** Access to merchant folders, task files, and recent work context

---

## Workflow

### Phase 1: Complete Merchant Work

Before improving the workspace, finish what's in progress.

#### Step 1: Scan for Incomplete Work
1. Check `tasks/active/` for tasks with `userAccepted: true` that aren't completed
2. Check recently modified merchant files for draft status or incomplete sections
3. Check git status for uncommitted changes

#### Step 2: Summarize Outstanding Items
Present to user:
```markdown
## Outstanding Work
- [ ] [Merchant A]: Draft email response (tasks/active/respond-merchant-a.json)
- [ ] [Merchant B]: Technical assessment incomplete (merchants/merchant-b/technical-assessment.md)
- [ ] Uncommitted changes: 3 files modified
```

#### Step 3: User Decision
Ask: "Want to complete any of these items before we review the workspace? Or should we proceed to the workspace review?"

If user wants to complete items, help with those first. If user wants to proceed, move to Phase 2.

---

### Phase 2: Systemic Improvements

#### Step 4: Observe — What Happened This Session
Review the current session's work:
1. What merchants were worked on?
2. What types of tasks were performed? (research, drafting, sync, calls)
3. What tools/MCPs were used?
4. Were there any errors or friction points?

#### Step 5: Orient — Identify Patterns
Look for:
- **Repeated manual steps** that could be automated or templated
- **Information gaps** that required multiple lookups
- **Process friction** where workflow felt slow or awkward
- **Knowledge captured** that should be documented for future use
- **Merchant patterns** that apply across multiple merchants

#### Step 6: Decide — Propose Improvements
Categorize improvements:

| Category | Examples |
|---|---|
| **Template opportunity** | Repeating the same email structure, similar research formats |
| **Skill enhancement** | A workflow step that could be added to an existing skill |
| **Reference material** | Knowledge worth documenting in `reference/` for future use |
| **Merchant pattern** | Insight that applies across merchants (sync to SE-NTRAL?) |
| **Configuration** | Personal-config or rule adjustment to improve daily workflow |

Present proposed improvements for user approval.

#### Step 7: Act — Implement Approved Changes
For each approved improvement:
1. Make the change (update skill, add reference, modify template)
2. Document the learning in the changelog entry

---

### Phase 3: Document Learning

#### Step 8: Create Changelog Entry
Append to `CHANGELOG.md` with the learning:

```markdown
### [Date] — Session Review
- **Completed**: [Summary of merchant work finished]
- **Learned**: [Key insight or pattern identified]
- **Improved**: [What was changed in the workspace]
- **Impact**: [How this improvement helps future work]
```

#### Step 9: Prompt for SE-NTRAL Sync
If any merchant patterns or technical insights were captured:
"Sync to SE-NTRAL: https://se-ntral.quick.shopify.io/sync.html"

---

## Review Cadence

- **After focused work sessions**: Run to capture learnings while fresh
- **End of day**: Natural complement to daily-briefing EOD workflow
- **End of week**: Broader review of weekly patterns
- **After complex engagements**: Capture engagement-specific learnings

---

## Examples

**"Review workspace"**
→ Phase 1: Check for incomplete tasks, uncommitted changes → Phase 2: Review session patterns → Propose improvements → Document in changelog

**"What did we learn today?"**
→ Skip Phase 1 (no work completion needed) → Phase 2: Review today's work patterns → Identify repeatable insights → Document learnings

**"OODA review after the Seasalt session"**
→ Phase 1: Complete Seasalt work items → Phase 2: What patterns emerged from Seasalt work? → Any reusable templates or reference material? → Document and optionally sync to SE-NTRAL

---

## Error Handling

- **No recent work to review**: "No recent session activity found. Try running this after a focused work session."
- **Empty task queue**: Skip Phase 1, proceed directly to Phase 2
- **No improvements identified**: "This session ran smoothly — no systemic improvements needed. Great workflow!"
