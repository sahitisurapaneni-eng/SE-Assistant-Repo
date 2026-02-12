# Contributing to SE Assistant

## Product Owners

Only the following maintainers can merge into `main`:

- **Ben Homer** ([BenHomerShopify](https://github.com/BenHomerShopify))
- **William Bedard** ([WilliamBedard](https://github.com/WilliamBedard))

All other contributors should follow the branch and PR workflow below.

---

## Branch Naming Convention

Use one of these patterns:

| Pattern | When to Use | Example |
|---------|------------|---------|
| `feature/[feature-name]` | New capabilities | `feature/merchant-archiving` |
| `fix/[fix-name]` | Bug fixes | `fix/sync-timestamp-parsing` |
| `[version]-[feature-name]` | Version iterations | `v10.1-improved-sync` |

**Rules:**
- Use kebab-case for all branch names
- Keep names descriptive but concise
- Feature branches should describe what they add, not how

---

## PR Workflow

```
1. Branch from staging
   └── git checkout staging && git pull origin staging
   └── git checkout -b feature/your-feature-name

2. Develop your feature
   └── Test locally in your Cursor instance
   └── Follow the architecture conventions below

3. Create PR to staging
   └── gh pr create --base staging
   └── Request review from BenHomerShopify or WilliamBedard

4. Review and merge to staging
   └── Reviewed by a product owner
   └── Merged into staging for integration testing

5. Release to main (product owners only)
   └── Tested features merged from staging → main
   └── Users update via: git pull origin main
```

---

## SE-NTRAL Impact Check (CRITICAL)

Any PR that changes the following MUST be coordinated with the SE-NTRAL team **before merging**:

### High-Impact Changes (require SE-NTRAL team review)

- [ ] Changes to `merchants/` folder structure (file names, nesting, new file types)
- [ ] Changes to `tasks/` folder structure or `tasks/schema.json`
- [ ] Changes to `.cursor/skills/se-ntral-ops/` (SE-NTRAL integration skill)
- [ ] Changes to sync metadata format in `raw-files/config.md` or `sync-history.md`
- [ ] New fields or format changes in `briefing-document.md` or `technical-assessment.md`

### SE-NTRAL Team Contacts

- **Stephen Brook** ([ste-brook](https://github.com/ste-brook)) — SE-NTRAL codebase owner and deployment manager
- **Ben Homer** ([BenHomerShopify](https://github.com/BenHomerShopify)) — SE Assistant / SE-NTRAL integration

### Why This Matters

SE-NTRAL parses and indexes files synced from Cursor. Changes to file structure, naming, or content format can break the sync process and affect all SE-NTRAL users globally. Always coordinate first.

---

## Architecture Conventions

When building new features, follow the composable architecture:

### Rules (`.cursor/rules/`)
- **Purpose:** Identity, routing, always-on context
- **Format:** `.mdc` files with YAML frontmatter (`alwaysApply`, `description`, or `globs`)
- **Keep lean** — rules load into context, so brevity matters
- **Don't duplicate** skill or subagent content in rules

### Subagents (`.cursor/agents/`)
- **Purpose:** Focused, parallelisable execution with model selection
- **Format:** `.md` files with `name`, `description`, `model`, `readonly` frontmatter
- **Use `model: fast`** for simple research/lookup tasks
- **Use `model: inherit`** for complex work requiring the main model

### Skills (`.cursor/skills/`)
- **Purpose:** Progressive-loading workflows with reference material
- **Structure:** `SKILL.md` (entry point) + `references/` (loaded on demand)
- **YAML frontmatter required:** `name` and `description` fields
- **Own your templates** — skills should contain their own reference docs in `references/`

### Reference (`reference/`)
- **Purpose:** Shared docs not owned by any single skill
- **Templates, playbooks, ecosystem documentation**

---

## Pre-PR Validation

Before creating a PR, run the workspace validator:

```bash
python3 tests/validate-workspace.py
```

This checks:
- **YAML frontmatter** — all skills, agents, and rules have required fields
- **Reference integrity** — all file paths in skills/agents point to existing files
- **Version hygiene** — no hardcoded version strings (only `VERSION` file)
- **Routing conflicts** — flags overlapping descriptions across agents/skills/rules
- **SE-NTRAL compatibility** — critical files and guardrails are in place
- **Essential files** — core infrastructure files exist

The validator also runs as a VS Code task: `Validate Workspace` (Cmd+Shift+P → Tasks: Run Task).

PRs with validation failures will not be merged.

---

## Code Review Focus Areas

When reviewing PRs, check for:

1. **Rule conflicts** — Do any agent descriptions overlap? Could multiple agents trigger on the same query?
2. **Skill duplication** — Is capability already covered by an existing skill or subagent?
3. **MCP compatibility** — Do new MCP calls use correct tool names and parameters?
4. **Anti-hallucination compliance** — Does the feature follow uncertainty language standards?
5. **SE-NTRAL impact** — Does this change affect sync, folder structure, or task format?
6. **Version references** — Don't hardcode version numbers. The `VERSION` file is the single source of truth.
7. **Formatting standards** — Follow `reference/response-formatting.md` for output consistency.

---

## Getting Help

- **SE Assistant questions:** Ask in the SE Assistant Slack channel or reach out to the product owners
- **SE-NTRAL questions:** Contact Stephen Brook ([ste-brook](https://github.com/ste-brook))
- **MCP issues:** Run the troubleshooting skill in Cursor ("troubleshoot MCP connections")
