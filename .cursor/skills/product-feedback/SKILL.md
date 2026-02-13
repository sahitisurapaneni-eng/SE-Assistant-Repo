---
name: product-feedback
description: "Draft Shopify product feedback for Salesforce when limitations or feature gaps identified. De-duplication check via SE-NTRAL, copy-paste-ready format. Use when a limitation, gap, or missing feature is identified."
---

# Product Feedback

Draft product feedback for Salesforce when Shopify limitations or feature gaps are identified.

## When to Use

- A platform limitation is discovered during research or solutioning
- A feature gap blocks a merchant requirement
- User explicitly says "draft product feedback"
- The core rule's "Product feedback reflex" triggers

## Workflow

1. **Identify gap:** Limitation, missing feature, or capability gap
2. **Check for duplicates:** Search SE-NTRAL for similar feedback already submitted
3. **Draft feedback:** Copy-paste-ready format for Salesforce
4. **Business impact:** Articulate merchant impact, not just feature request

## Output Format

Provide in a code block for easy copy:

```
Title: [Feature] - [Brief description]
Description: [Context + Limitation + Merchant Impact + Workaround (if any)]
Merchant: [Merchant name] ([Plan tier])
Source: [Internal source - discovery call, demo, assessment]
```

## Guidelines

- Frame as merchant need, not feature request
- Include specific merchant context and impact
- Note any existing workarounds (native, app, or custom)
- Reference SE-NTRAL de-duplication results
- Mark all internal sources as `[INTERNAL-ONLY]`

## Agent Prefix

Always identify as: `[Product Feedback]`
