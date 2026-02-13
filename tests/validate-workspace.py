#!/usr/bin/env python3
"""
SE Assistant Workspace Validator

Comprehensive validation of the SE Assistant workspace structure, ensuring:
- YAML frontmatter integrity across skills, agents, and rules
- Reference file integrity (no broken paths)
- Version hygiene (single source of truth)
- Routing conflict detection (overlapping agent/skill descriptions)
- SE-NTRAL compatibility (folder structure compliance)

Run before creating PRs: python3 tests/validate-workspace.py
"""

import os
import re
import sys
from pathlib import Path
from collections import defaultdict

# Resolve workspace root (one level up from tests/)
WORKSPACE = Path(__file__).resolve().parent.parent

# Colors for terminal output
class C:
    OK = "\033[92m"
    WARN = "\033[93m"
    FAIL = "\033[91m"
    BOLD = "\033[1m"
    END = "\033[0m"

passed = 0
warned = 0
failed = 0

def ok(msg):
    global passed
    passed += 1
    print(f"  {C.OK}PASS{C.END}  {msg}")

def warn(msg):
    global warned
    warned += 1
    print(f"  {C.WARN}WARN{C.END}  {msg}")

def fail(msg):
    global failed
    failed += 1
    print(f"  {C.FAIL}FAIL{C.END}  {msg}")

def read_file(path):
    """Read file contents, return empty string if not found."""
    try:
        return Path(path).read_text(encoding="utf-8")
    except (FileNotFoundError, IsADirectoryError):
        return ""

def extract_frontmatter(content):
    """Extract YAML frontmatter from markdown content."""
    match = re.match(r"^---\s*\n(.*?)\n---", content, re.DOTALL)
    if match:
        fm = {}
        for line in match.group(1).split("\n"):
            if ":" in line:
                key, _, value = line.partition(":")
                fm[key.strip()] = value.strip().strip('"').strip("'")
        return fm
    return None

def extract_file_references(content):
    """Extract file path references from markdown content."""
    refs = []
    # Match backtick-wrapped paths (single line only, max 120 chars)
    for line in content.split("\n"):
        refs += re.findall(r'`([^`\n]{1,120}(?:\.md|\.mdc|\.sql|\.py|\.sh|\.json))`', line)
        refs += re.findall(r'`(references?/[^`\n]{1,100})`', line)
    # Match markdown link paths
    refs += re.findall(r'\]\(([^)\n]{1,200}(?:\.md|\.mdc|\.sql|\.py|\.sh|\.json))\)', content)
    return refs


# ============================================================
# CHECK 1: YAML Frontmatter Validation
# ============================================================
def check_frontmatter():
    print(f"\n{C.BOLD}1. YAML Frontmatter Validation{C.END}")

    # Skills: require name + description
    skills_dir = WORKSPACE / ".cursor" / "skills"
    if skills_dir.exists():
        for skill_md in sorted(skills_dir.rglob("SKILL.md")):
            rel = skill_md.relative_to(WORKSPACE)
            content = read_file(skill_md)
            fm = extract_frontmatter(content)
            if fm is None:
                fail(f"{rel} — missing YAML frontmatter")
            elif "name" not in fm:
                fail(f"{rel} — frontmatter missing 'name' field")
            elif "description" not in fm:
                fail(f"{rel} — frontmatter missing 'description' field")
            else:
                ok(f"{rel} — name: {fm['name']}")
    else:
        fail("Skills directory (.cursor/skills/) not found")

    # Agents: require name + description + model
    agents_dir = WORKSPACE / ".cursor" / "agents"
    if agents_dir.exists():
        for agent_md in sorted(agents_dir.glob("*.md")):
            rel = agent_md.relative_to(WORKSPACE)
            content = read_file(agent_md)
            fm = extract_frontmatter(content)
            if fm is None:
                fail(f"{rel} — missing YAML frontmatter")
            else:
                missing = [f for f in ["name", "description", "model"] if f not in fm]
                if missing:
                    fail(f"{rel} — frontmatter missing: {', '.join(missing)}")
                else:
                    ok(f"{rel} — name: {fm['name']}, model: {fm['model']}")
    else:
        warn("Agents directory (.cursor/agents/) not found")

    # Rules: require valid frontmatter (alwaysApply, description, or globs)
    rules_dir = WORKSPACE / ".cursor" / "rules"
    if rules_dir.exists():
        for rule_file in sorted(rules_dir.glob("*.mdc")):
            rel = rule_file.relative_to(WORKSPACE)
            content = read_file(rule_file)
            fm = extract_frontmatter(content)
            if fm is None:
                fail(f"{rel} — missing YAML frontmatter")
            elif not any(k in fm for k in ["alwaysApply", "description", "globs"]):
                fail(f"{rel} — frontmatter has none of: alwaysApply, description, globs")
            else:
                trigger = "alwaysApply" if "alwaysApply" in fm else ("globs" if "globs" in fm else "description")
                ok(f"{rel} — trigger: {trigger}")
    else:
        fail("Rules directory (.cursor/rules/) not found")


# ============================================================
# CHECK 2: Reference File Integrity
# ============================================================
def check_references():
    print(f"\n{C.BOLD}2. Reference File Integrity{C.END}")

    # For each skill SKILL.md, check that referenced files exist
    skills_dir = WORKSPACE / ".cursor" / "skills"
    if not skills_dir.exists():
        fail("Skills directory not found")
        return

    for skill_md in sorted(skills_dir.rglob("SKILL.md")):
        content = read_file(skill_md)
        skill_dir = skill_md.parent
        rel_skill = skill_md.relative_to(WORKSPACE)
        refs = extract_file_references(content)

        for ref in refs:
            # Skip URLs, MCP references, and code examples
            if ref.startswith("http") or ref.startswith("mcp_") or "SHOP_ID" in ref:
                continue
            # Skip query examples and backtick-code patterns
            if ref.startswith("queries/") and "SHOP_ID_HERE" in ref:
                continue

            # Try relative to skill directory first, then workspace root
            resolved = None
            candidates = [
                skill_dir / ref,
                WORKSPACE / ref,
                WORKSPACE / ".cursor" / "skills" / ref,
            ]
            for candidate in candidates:
                if candidate.exists():
                    resolved = candidate
                    break

            if resolved:
                ok(f"{rel_skill} → {ref}")
            else:
                # Only fail on references/ paths that should definitely exist
                if ref.startswith("references/") or ref.startswith("reference/"):
                    fail(f"{rel_skill} → {ref} (file not found)")
                else:
                    # Other paths might be runtime-created (merchants/, tasks/)
                    pass

    # Check agent file references
    agents_dir = WORKSPACE / ".cursor" / "agents"
    if agents_dir.exists():
        for agent_md in sorted(agents_dir.glob("*.md")):
            content = read_file(agent_md)
            rel_agent = agent_md.relative_to(WORKSPACE)
            refs = extract_file_references(content)

            for ref in refs:
                if ref.startswith("http"):
                    continue
                # Agents reference skills paths relative to .cursor/
                candidates = [
                    WORKSPACE / ".cursor" / ref,
                    WORKSPACE / ref,
                ]
                found = any(c.exists() for c in candidates)
                if found:
                    ok(f"{rel_agent} → {ref}")
                elif "references/" in ref or "reference/" in ref:
                    fail(f"{rel_agent} → {ref} (file not found)")


# ============================================================
# CHECK 3: Version Hygiene
# ============================================================
def check_version():
    print(f"\n{C.BOLD}3. Version Hygiene{C.END}")

    version_file = WORKSPACE / "VERSION"
    if not version_file.exists():
        fail("VERSION file not found at workspace root")
        return

    version = read_file(version_file).strip()
    if re.match(r"^\d+\.\d+\.\d+$", version):
        ok(f"VERSION file contains valid semver: {version}")
    else:
        fail(f"VERSION file contains invalid version: '{version}'")

    # Check for hardcoded version strings in rules/skills/agents
    version_pattern = re.compile(r'\bv\d+\.\d+\.\d+\b')
    dirs_to_check = [
        WORKSPACE / ".cursor" / "rules",
        WORKSPACE / ".cursor" / "agents",
    ]

    for check_dir in dirs_to_check:
        if not check_dir.exists():
            continue
        for f in sorted(check_dir.rglob("*")):
            if f.is_file() and f.suffix in (".md", ".mdc"):
                content = read_file(f)
                matches = version_pattern.findall(content)
                rel = f.relative_to(WORKSPACE)
                if matches:
                    # Allow "See VERSION" references
                    for m in matches:
                        fail(f"{rel} — hardcoded version '{m}' found (should reference VERSION file)")
                else:
                    ok(f"{rel} — no hardcoded versions")

    # Check README.md
    readme = read_file(WORKSPACE / "README.md")
    readme_versions = version_pattern.findall(readme)
    if readme_versions:
        fail(f"README.md — hardcoded version(s): {', '.join(readme_versions)}")
    else:
        ok("README.md — no hardcoded versions")


# ============================================================
# CHECK 4: Routing Conflict Detection
# ============================================================
def check_routing():
    print(f"\n{C.BOLD}4. Routing Conflict Detection{C.END}")

    descriptions = {}

    # Collect descriptions from rules
    rules_dir = WORKSPACE / ".cursor" / "rules"
    if rules_dir.exists():
        for rule_file in sorted(rules_dir.glob("*.mdc")):
            content = read_file(rule_file)
            fm = extract_frontmatter(content)
            if fm and "description" in fm:
                name = rule_file.stem
                descriptions[f"rule:{name}"] = fm["description"].lower()

    # Collect descriptions from agents
    agents_dir = WORKSPACE / ".cursor" / "agents"
    if agents_dir.exists():
        for agent_file in sorted(agents_dir.glob("*.md")):
            content = read_file(agent_file)
            fm = extract_frontmatter(content)
            if fm and "description" in fm:
                name = fm.get("name", agent_file.stem)
                descriptions[f"agent:{name}"] = fm["description"].lower()

    # Collect descriptions from skills
    skills_dir = WORKSPACE / ".cursor" / "skills"
    if skills_dir.exists():
        for skill_md in sorted(skills_dir.rglob("SKILL.md")):
            content = read_file(skill_md)
            fm = extract_frontmatter(content)
            if fm and "description" in fm:
                name = fm.get("name", skill_md.parent.name)
                descriptions[f"skill:{name}"] = fm["description"].lower()

    # Extract keywords (words 4+ chars, excluding common words)
    stop_words = {
        "this", "that", "with", "from", "when", "what", "where", "which", "have",
        "been", "will", "would", "could", "should", "about", "into", "also",
        "their", "they", "them", "than", "then", "each", "both", "more", "most",
        "some", "such", "only", "other", "your", "like", "just", "over", "very",
        "shopify", "merchant", "use", "used", "using", "tool", "help",
    }

    keyword_map = defaultdict(list)
    for source, desc in descriptions.items():
        words = set(re.findall(r'\b[a-z]{4,}\b', desc)) - stop_words
        for word in words:
            keyword_map[word].append(source)

    # Find keywords shared across different types (rule + agent, rule + skill, etc)
    conflicts_found = False
    for keyword, sources in sorted(keyword_map.items()):
        if len(sources) < 2:
            continue
        types = set(s.split(":")[0] for s in sources)
        if len(types) > 1:
            # This is expected for complementary rule+skill+agent combinations
            # Only warn if the SAME concept appears in unrelated agents
            names = [s.split(":")[1] for s in sources]
            # Filter to genuinely concerning overlaps (different base concepts)
            base_concepts = set()
            for name in names:
                # Normalize names to detect related components
                normalized = name.replace("-", "").replace("_", "")
                base_concepts.add(normalized)

            if len(base_concepts) > 1 and keyword in [
                "pricing", "competitive", "coaching", "discovery", "demo",
                "draft", "email", "architecture", "feedback"
            ]:
                warn(f"Keyword '{keyword}' shared across different domains: {', '.join(sources)}")
                conflicts_found = True

    if not conflicts_found:
        ok("No significant routing conflicts detected")

    # Report total routing endpoints
    ok(f"Total routing endpoints: {len(descriptions)} (rules + agents + skills)")


# ============================================================
# CHECK 5: SE-NTRAL Compatibility
# ============================================================
def check_sentral():
    print(f"\n{C.BOLD}5. SE-NTRAL Compatibility{C.END}")

    # Check merchant folder structure expectations match merchant-context.mdc
    merchant_context = WORKSPACE / ".cursor" / "rules" / "merchant-context.mdc"
    if merchant_context.exists():
        ok("merchant-context.mdc exists")
    else:
        fail("merchant-context.mdc not found — SE-NTRAL sync depends on this")

    # Check task schema exists
    task_schema = WORKSPACE / "tasks" / "schema.json"
    if task_schema.exists():
        ok("tasks/schema.json exists")
    else:
        fail("tasks/schema.json not found — SE-NTRAL task sync depends on this")

    # Check task-context.mdc exists
    task_context = WORKSPACE / ".cursor" / "rules" / "task-context.mdc"
    if task_context.exists():
        ok("task-context.mdc exists")
    else:
        fail("task-context.mdc not found — task routing depends on this")

    # Check SE-NTRAL ops skill exists
    sentral_skill = WORKSPACE / ".cursor" / "skills" / "se-ntral-ops" / "SKILL.md"
    if sentral_skill.exists():
        ok("se-ntral-ops/SKILL.md exists")
        # Verify it references search_site not search_global
        content = read_file(sentral_skill)
        if "search_global" in content and "NEVER" not in content.split("search_global")[0][-100:]:
            warn("se-ntral-ops/SKILL.md may reference search_global without restriction")
        else:
            ok("se-ntral-ops/SKILL.md properly restricts to search_site")
    else:
        fail("se-ntral-ops/SKILL.md not found")

    # Check SE-NTRAL reference exists
    sentral_ref = WORKSPACE / ".cursor" / "skills" / "se-ntral-ops" / "references" / "se-ntral-reference.md"
    if sentral_ref.exists():
        ok("se-ntral-reference.md exists")
    else:
        fail("se-ntral-reference.md not found")

    # Check CONTRIBUTING.md mentions SE-NTRAL impact
    contributing = read_file(WORKSPACE / "CONTRIBUTING.md")
    if "SE-NTRAL" in contributing and "impact" in contributing.lower():
        ok("CONTRIBUTING.md includes SE-NTRAL impact guidelines")
    else:
        warn("CONTRIBUTING.md should document SE-NTRAL impact requirements")

    # Check core rule references SE-NTRAL guardrails
    core = read_file(WORKSPACE / ".cursor" / "rules" / "core.mdc")
    if "se-ntral-ops" in core.lower() or "search_site" in core:
        ok("core.mdc references SE-NTRAL guardrails")
    else:
        warn("core.mdc should reference SE-NTRAL search scope guardrails")


# ============================================================
# CHECK 6: Essential Files
# ============================================================
def check_essential_files():
    print(f"\n{C.BOLD}6. Essential Files{C.END}")

    essential = [
        (".cursor/rules/core.mdc", "Core rule (alwaysApply)"),
        (".cursor/rules/merchant-context.mdc", "Merchant glob rule"),
        (".cursor/rules/task-context.mdc", "Task glob rule"),
        ("README.md", "Repository documentation"),
        ("CHANGELOG.md", "Version history"),
        ("CONTRIBUTING.md", "Contribution guidelines"),
        ("VERSION", "Version source of truth"),
        (".gitignore", "Git ignore rules"),
        (".cursorignore", "Cursor indexing rules"),
        ("reference/response-formatting.md", "Response formatting standards"),
        ("reference/se-assistant-ecosystem.md", "Ecosystem documentation"),
        ("queries/README.md", "Query library documentation"),
    ]

    for filepath, description in essential:
        full_path = WORKSPACE / filepath
        if full_path.exists():
            ok(f"{filepath} — {description}")
        else:
            fail(f"{filepath} — {description} (MISSING)")


# ============================================================
# Run all checks
# ============================================================
if __name__ == "__main__":
    print(f"\n{C.BOLD}SE Assistant Workspace Validator{C.END}")
    print(f"Workspace: {WORKSPACE}\n")

    check_frontmatter()
    check_references()
    check_version()
    check_routing()
    check_sentral()
    check_essential_files()

    # Summary
    print(f"\n{C.BOLD}{'=' * 50}{C.END}")
    total = passed + warned + failed
    print(f"{C.BOLD}Results:{C.END} {total} checks — ", end="")
    print(f"{C.OK}{passed} passed{C.END}, ", end="")
    print(f"{C.WARN}{warned} warnings{C.END}, ", end="")
    print(f"{C.FAIL}{failed} failed{C.END}")

    if failed > 0:
        print(f"\n{C.FAIL}Validation FAILED — fix {failed} issue(s) before creating a PR.{C.END}")
        sys.exit(1)
    elif warned > 0:
        print(f"\n{C.WARN}Validation PASSED with {warned} warning(s) — review before merging.{C.END}")
        sys.exit(0)
    else:
        print(f"\n{C.OK}Validation PASSED — all checks clean.{C.END}")
        sys.exit(0)
