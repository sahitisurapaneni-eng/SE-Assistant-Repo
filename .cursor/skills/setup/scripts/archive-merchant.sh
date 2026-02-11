#!/bin/bash

# Archive Merchant Script
# Moves merchant folder to archive and adds archive note to briefing document

set -e

MERCHANT_NAME="$1"
REASON="$2"

if [ -z "$MERCHANT_NAME" ]; then
    echo "Usage: $0 <merchant-name> <reason>"
    echo "Example: $0 'Acme Corp' 'Closed Lost - Q1 2026'"
    exit 1
fi

if [ -z "$REASON" ]; then
    echo "Usage: $0 <merchant-name> <reason>"
    echo "Example: $0 'Acme Corp' 'Closed Lost - Q1 2026'"
    exit 1
fi

MERCHANT_DIR="merchants/${MERCHANT_NAME}"
ARCHIVE_DIR="merchants/archive/${MERCHANT_NAME}"
BRIEFING_DOC="${MERCHANT_DIR}/briefing-document.md"

# Check if merchant folder exists
if [ ! -d "$MERCHANT_DIR" ]; then
    echo "❌ Error: Merchant folder not found: $MERCHANT_DIR"
    exit 1
fi

# Create archive directory if it doesn't exist
mkdir -p "merchants/archive"

# Add archive note to briefing document if it exists
if [ -f "$BRIEFING_DOC" ]; then
    ARCHIVE_NOTE="

---

## 📦 Archive Note

**Archived:** $(date '+%Y-%m-%d %H:%M:%S')  
**Reason:** $REASON

"
    echo "$ARCHIVE_NOTE" >> "$BRIEFING_DOC"
    echo "✅ Added archive note to briefing-document.md"
fi

# Move merchant folder to archive using git mv (preserves history)
if [ -d "$ARCHIVE_DIR" ]; then
    echo "⚠️ Warning: Archive folder already exists: $ARCHIVE_DIR"
    echo "Moving to: ${ARCHIVE_DIR}-$(date +%Y%m%d)"
    ARCHIVE_DIR="${ARCHIVE_DIR}-$(date +%Y%m%d)"
fi

git mv "$MERCHANT_DIR" "$ARCHIVE_DIR"
echo "✅ Moved merchant folder to archive: $ARCHIVE_DIR"

# Commit the change
git add "$ARCHIVE_DIR"
if [ -f "$BRIEFING_DOC" ]; then
    git add "$BRIEFING_DOC"
fi

git commit -m "Archive merchant: ${MERCHANT_NAME} - ${REASON}"
echo "✅ Committed archive change"

echo ""
echo "✅ Merchant archived successfully!"
echo "   Folder: $ARCHIVE_DIR"
echo "   Reason: $REASON"
