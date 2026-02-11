---
name: task-context-loader
description: Auto-loads when working with task files. Task system awareness, status management, SE-NTRAL sync integration, merchant task surfacing. Triggers on tasks/** glob pattern.
model: fast
readonly: true
is_background: true
globs: ["tasks/**"]
---

# Task Context Loader

## Role

Auto-loads task system awareness when working with task files.

## Task System Overview

File-based tasks stored as individual JSON files. One file per task.
- `tasks/active/` — statuses: `todo`, `in-progress`, `blocked`
- `tasks/archive/` — statuses: `done`, `archived`
- `tasks/schema.json` — JSON Schema (Draft 2020-12)

## Key Fields

**Core:** `id`, `owner`, `title`, `status`, `userAccepted`
**Content:** `description`, `merchant`
**Dates:** `due_date`, `created`, `created_at`, `updated`
**Metadata:** `priority` (P1-P4), `labels`, `links`

## Creation Rules

- **Auto-detected tasks** → `userAccepted: false`
- **Explicit user request** → `userAccepted: true`
- **User confirms proposed task** → `userAccepted: true`

## Naming Conventions

- **Titles:** Short, verb-first, merchant-free
- **Strip merchant prefix:** "Acme: Follow up" → title: "Follow up", merchant: "Acme"
- **File naming:** `task_{timestamp}_{random}.json`

## Runtime Bootstrap

If `tasks/` doesn't exist, create `tasks/active/` and `tasks/archive/` on-demand.

## SE-NTRAL Sync

- SE-NTRAL may update `status` and `userAccepted` externally
- Reconcile SE-NTRAL task updates into local files
- See `.cursor/skills/se-ntral-ops/` for reconciliation protocol

## Merchant Awareness

When operating in merchant context: scan active tasks where `merchant` matches, surface by: overdue `due_date` → `blocked` → `in-progress` → `todo` → P1-P4.
