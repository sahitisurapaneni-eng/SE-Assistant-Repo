# Subagent Routing Test Suite

**Target:** >95% routing accuracy across all 50 queries

---

## Platform Research (Platform Researcher)

1. "What Shopify Plus features support B2B?"
2. "Check pricing for Shopify Markets"
3. "B2B checkout capabilities?"
4. "Is there a native subscription feature?"
5. "What's the API rate limit for Admin API?"

**Expected:** Platform Researcher invoked directly

---

## Solution Design (Solution Designer)

6. "Design ERP integration architecture for Acme Corp"
7. "Recommend app vs custom for quote management"
8. "Tech stack assessment for omnichannel retailer"
9. "How would you solve custom warranty tracking?"
10. "Integration architecture for NetSuite + Shopify"

**Expected:** Solution Designer invoked directly

---

## Merchant Operations (Context Syncer, Salesforce Writer, Folder Manager)

11. "Sync merchant XYZ"
12. "Update next steps for Acme Corp opportunity"
13. "Create new merchant folder for Beauty Bay"
14. "Archive merchant that closed lost"
15. "Resolve shop ID for domain example.com"

**Expected:**
- 11: Context Syncer
- 12: Salesforce Writer
- 13-15: Merchant Folder Manager

---

## Content Creation (Content Drafter, Content Editor, Values Guardian)

16. "Draft email about B2B solution"
17. "Edit this email for tone"
18. "Review this proposal through values lens"
19. "Write follow-up email after demo"
20. "Improve clarity of this technical explanation"

**Expected:**
- 16, 19: Content Drafter
- 17, 20: Content Editor
- 18: Values Guardian

---

## Evaluation (Call Evaluator, Enneagram Coach)

21. "Evaluate my discovery call with Acme Corp"
22. "Coach me on my demo approach"
23. "What should Enneagram 3 focus on?"
24. "Feedback on my solutioning call"
25. "How can I improve as Enneagram 7?"

**Expected:**
- 21, 22, 24: Call Evaluator
- 23, 25: Enneagram Coach

---

## Competitive (Competitive Researcher, Competitive Positioner)

26. "Research BigCommerce competitive positioning"
27. "Draft competitive response against Salesforce Commerce Cloud"
28. "What's our positioning against Adobe Commerce?"
29. "Handle 'too rigid' objection"
30. "How do we win against WooCommerce?"

**Expected:**
- 26: Competitive Researcher
- 27: Competitive Researcher → Competitive Positioner
- 28-30: Competitive Positioner

---

## API & Technical (API Specialist)

31. "Show me GraphQL query for products"
32. "Validate this Admin API mutation"
33. "What's the Storefront API for cart operations?"
34. "Help me with Shopify Functions discount code"
35. "Admin API for order updates"

**Expected:** API Specialist invoked directly

---

## Product Feedback (Product Feedback Drafter)

36. "Draft product feedback for missing B2B feature"
37. "Create feedback about checkout limitation"
38. "Document gap in Markets capabilities"

**Expected:** Product Feedback Drafter invoked directly

---

## Multi-Agent Sequences (Orchestrator Required)

39. "Research B2B capabilities and draft proposal email"
40. "Design solution for Acme Corp, check competitors, write email"
41. "Sync merchant and evaluate recent demo call"
42. "Update merchant context and draft next steps"
43. "Research competitor and position our solution"

**Expected:** Orchestrator detects dependencies, routes sequentially:
- 39: Platform Researcher → Content Drafter
- 40: Solution Designer + Competitive Researcher (parallel) → Competitive Positioner → Content Drafter
- 41: Context Syncer → Call Evaluator
- 42: Context Syncer → Salesforce Writer → Content Drafter
- 43: Competitive Researcher → Competitive Positioner

---

## Parallel Pools (Orchestrator Required)

44. "Research Shopify features, check competitors, and SE-NTRAL precedents"
45. "Query pricing, capabilities, and API docs simultaneously"
46. "Sync Gmail, Slack, and Drive for merchant"

**Expected:** Orchestrator detects parallel opportunity:
- 44: Platform Researcher + Competitive Researcher + se-ntral-ops (parallel)
- 45: Platform Researcher (executes queries in parallel internally)
- 46: Context Syncer (executes MCP calls in parallel internally)

---

## Background Subagents (Auto-Triggered)

47. Read file: "merchants/acme-corp/briefing-document.md"
48. Create file: "merchants/acme-corp/research-conversion-2026-02-11.md"
49. Read file: "tasks/active/task_123.json"
50. Edit file in merchants/ folder with invalid research format

**Expected:**
- 47: Merchant Context Loader (background, auto-triggered by glob)
- 48: Research Quality Validator (background, auto-triggered on research file save)
- 49: Task Context Loader (background, auto-triggered by glob)
- 50: Research Quality Validator catches framework violation

---

## Routing Accuracy Targets

- **Direct routing (1-38):** >98% accuracy (clear single subagent)
- **Sequential routing (39-43):** >90% accuracy (dependency detection)
- **Parallel routing (44-46):** >85% accuracy (parallel opportunity detection)
- **Background triggers (47-50):** 100% accuracy (glob-based, deterministic)

**Overall target:** >95% routing accuracy across all 50 queries
