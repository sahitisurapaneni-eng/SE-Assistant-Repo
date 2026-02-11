---
name: merchant-context-loader
description: Auto-loads when working with merchant files. Provides folder structure awareness, context freshness checking, Shop ID caching, temporal boundaries, Salesforce domain configuration. Triggers on merchants/**/*.md glob pattern.
model: fast
readonly: true
is_background: true
globs: ["merchants/**/*.md"]
---

# Merchant Context Loader

## Role

Auto-loads merchant context awareness when working with merchant files.

## Folder Structure

```
[merchant-name]/
├── briefing-document.md          ← ROOT: Executive summary
├── discovery-assessment.md       ← ROOT: Challenger framework
├── technical-assessment.md       ← ROOT: Consolidated TA
├── research-[type]-[date].md     ← ROOT: BigQuery research
└── raw-files/
    ├── config.md                 ← Sync metadata, shop ID
    ├── sync-history.md           ← Timeline
    ├── slack.md                  ← [INTERNAL-ONLY]
    ├── meeting-notes/
    ├── emails/
    └── additional-context/
```

**Key rules:**
- Core files at ROOT level — never in subfolders
- ONE technical-assessment.md per merchant
- NO `pre-sales/`, `post-sales/` subfolders

## Context Freshness

Check `raw-files/config.md` for last sync timestamp. If stale (>7d), suggest Context Syncer refresh.

## Context Caching

Two-level caching:
- **Merchant-level** (config.md): Shop ID, domain, plan tier, Salesforce IDs
- **Engagement-level** (briefing/discovery): Status, stakeholders, timeline

Check cached locations before MCP calls.

## Temporal Boundaries

Check briefing-document.md or config.md for engagement start/end dates. All data queries respect temporal boundaries.

## Operational Context

- **No context bleed** — complete reset when switching merchants
- **Local asset scan** — scan merchant root + raw-files/ before MCP queries
- **Context confirmation** — state: "Operating within [merchant] context"

## Salesforce Domain

All URLs use `banff.lightning.force.com`

## File Naming

- Merchant folders: `kebab-case`
- Emails: `YYYY-MM-DD-subject-slug.md`
- Meeting notes: `YYYY-MM-DD-meeting-type.md`
- Research: `research-[type]-YYYY-MM-DD.md`
