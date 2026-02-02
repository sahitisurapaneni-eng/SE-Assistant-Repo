# Core Workflow Utilities

This directory contains Python utilities for SE-ASSISTANT workflow automation and data processing.

## Overview

These utilities support merchant data management, sync operations, and document processing. All scripts are designed to be run from the SE-ASSISTANT root directory.

## Utilities

### pdf-to-markdown.py

**Purpose:** Convert PDF files to markdown format for analysis in Cursor Chat with any LLM model.

**Why this exists:** Cursor Chat supports multiple LLM models (GPT-4, Claude, etc.), and not all have native PDF reading capabilities. This utility preprocesses PDFs to markdown, making them readable by any LLM.

**Usage:**
```bash
# Convert single PDF
python3 workflows/core/pdf-to-markdown.py merchants/Acme/raw-files/documents/sow.pdf

# Batch process directory
python3 workflows/core/pdf-to-markdown.py --batch merchants/Acme/raw-files/documents/

# Extract only tables (skip prose)
python3 workflows/core/pdf-to-markdown.py --tables-only merchants/Acme/raw-files/key-resources/pricing.pdf
```

**Features:**
- Text extraction with layout preservation
- Table conversion to markdown format
- Scanned PDF detection (guides users to use Claude's OCR)
- Batch processing for multiple PDFs
- Tables-only mode for focused extraction

**Output:**
- Creates `.md` file alongside original `.pdf`
- Includes metadata (page count, tables found)
- Formatted markdown with headers and sections

**Dependencies:**
- `pdfplumber==0.11.7` (already installed)

**Common Use Cases:**
- SOW analysis (extract phases, costs, deliverables)
- RFP review (requirements, evaluation criteria)
- Proposal analysis (pricing tables, technical specs)
- Meeting notes/presentations

---

### sync-preflight.py

**Purpose:** Analyze merchant sync readiness without making MCP calls.

**Why this exists:** Helps prioritize which merchant folders need syncing by checking staleness of last sync.

**Usage:**
```bash
python3 workflows/core/sync-preflight.py
```

**Features:**
- Parses last sync dates from merchant configs
- Extracts Google Drive folder IDs
- Outputs staleness buckets (0-3d, 4-7d, 8-14d, 14+d)
- No external API calls (fast local analysis)

**Output:**
- CSV-formatted list of merchants with sync status
- Staleness categories for prioritization

---

### normalize-sync-history.py

**Purpose:** Normalize inconsistent Sync History blocks in merchant `config.md` files.

**Why this exists:** Over time, sync history formatting became inconsistent. This utility standardizes the format across all merchant folders.

**Usage:**
```bash
python3 workflows/core/normalize-sync-history.py
```

**Features:**
- Detects malformed headers (e.g., `## Sync History**Last Sync:**`)
- Extracts: Last Sync, Sync Type, Sources, Lookback Period
- Rewrites in consistent format
- Handles edge cases and legacy formats

**Output:**
- Updates merchant config files in place
- Preserves all sync history data
- Standardized YAML-style format

---

### recover-sync-history.py

**Purpose:** Recover `sync-history.md` files from existing config hints and filesystem metadata.

**Why this exists:** Some merchants lost detailed sync history. This utility infers history from available clues.

**Usage:**
```bash
python3 workflows/core/recover-sync-history.py
```

**Features:**
- Infers last sync from config hints
- Parses email/message/document counts
- Uses filesystem `mtime` as fallback
- Handles ISO dates and wordy date formats

**Output:**
- Creates or updates `raw-files/sync-history.md`
- Reconstructs sync timeline
- Preserves recovered metadata

---

## Development Patterns

### Error Handling

All utilities follow a consistent error handling pattern:

```python
try:
    # Main logic
except FileNotFoundError:
    print(f"❌ File not found: {path}", file=sys.stderr)
    sys.exit(1)
except Exception as e:
    print(f"⚠️  Error: {e}", file=sys.stderr)
    sys.exit(1)
```

### File I/O

Safe file reading with encoding:

```python
with open(path, "r", encoding="utf-8", errors="ignore") as f:
    content = f.read()
```

### Output Format

User-friendly console output:
- ✅ Success indicators
- ❌ Error messages
- ⚠️  Warnings
- 📄 File operation indicators

### Testing

Before committing changes:
1. Test with real merchant data
2. Verify output format
3. Check edge cases (empty files, missing data)
4. Validate encoding handling (UTF-8)

## Integration with SE-ASSISTANT

### Account Manager Agent

The PDF utility integrates with Account Manager for automatic PDF conversion during merchant sync:

```markdown
During sync:
1. Detect PDFs in raw-files/documents/ and raw-files/key-resources/
2. Check if .md exists and is current
3. Convert PDFs using pdf-to-markdown.py
4. Update sync history with PDF conversion metadata
```

### Merchant Folder Structure

Utilities expect standard merchant folder structure:

```
merchants/[Company Name]/
├── briefing-document.md
├── discovery-assessment.md
├── technical-assessment.md
└── raw-files/
    ├── config.md              # Used by sync utilities
    ├── sync-history.md        # Used by recover/normalize
    ├── documents/             # PDFs processed here
    └── key-resources/         # PDFs processed here
```

## Dependencies

All utilities use standard library except:

**pdf-to-markdown.py:**
- `pdfplumber==0.11.7` (already installed)

**Other utilities:**
- Python 3.12+ standard library only

## Contributing

When adding new utilities:

1. **Follow naming convention:** `verb-noun.py` (e.g., `validate-config.py`)
2. **Add docstring:** Clear purpose and usage
3. **Include help text:** Use `argparse` with examples
4. **Update this README:** Document purpose, usage, features
5. **Test thoroughly:** Real merchant data, edge cases
6. **Make executable:** `chmod +x workflows/core/your-script.py`

## Troubleshooting

### "Module not found" errors

Ensure you're running from SE-ASSISTANT root:
```bash
cd /path/to/SE-ASSISTANT
python3 workflows/core/script-name.py
```

### "Permission denied" errors

Make scripts executable:
```bash
chmod +x workflows/core/*.py
```

### PDF conversion fails

Check if PDF is scanned:
- Scanned PDFs require OCR
- Recommendation: Upload to Cursor Chat with Claude model
- Future: Add pytesseract OCR support

### Encoding issues

All scripts use UTF-8 with error handling:
```python
encoding="utf-8", errors="ignore"
```

If issues persist, check file encoding:
```bash
file -I path/to/file
```

## Future Enhancements

Potential additions:
- OCR support for scanned PDFs (pytesseract integration)
- Email thread summarization utility
- Slack conversation analysis
- Automated briefing document updates
- Salesforce data validation checks

---

**Last Updated:** 2026-01-29
**Version:** v9.2
**Maintainer:** SE-ASSISTANT Team
