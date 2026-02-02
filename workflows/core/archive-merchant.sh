#!/bin/bash
# Simple script to archive a merchant folder
# Usage: bash workflows/core/archive-merchant.sh "Merchant Name" "Reason"

MERCHANT_NAME="$1"
REASON="$2"

# Validate inputs
if [ -z "$MERCHANT_NAME" ]; then
    echo "Error: Merchant name required"
    echo "Usage: bash workflows/core/archive-merchant.sh \"Merchant Name\" \"Reason\""
    exit 1
fi

if [ -z "$REASON" ]; then
    echo "Error: Archive reason required"
    echo "Usage: bash workflows/core/archive-merchant.sh \"Merchant Name\" \"Reason\""
    exit 1
fi

# Validate merchant exists
if [ ! -d "merchants/$MERCHANT_NAME" ]; then
    echo "Error: Merchant folder not found at merchants/$MERCHANT_NAME"
    exit 1
fi

# Create archive dir if needed
mkdir -p merchants/archive

# Move with git
echo "Moving $MERCHANT_NAME to archive..."
git mv "merchants/$MERCHANT_NAME" "merchants/archive/$MERCHANT_NAME"

if [ $? -ne 0 ]; then
    echo "Error: git mv failed"
    exit 1
fi

# Add archive note to briefing
BRIEFING="merchants/archive/$MERCHANT_NAME/briefing-document.md"
if [ -f "$BRIEFING" ]; then
    ARCHIVE_DATE=$(date +%Y-%m-%d)
    TEMP_FILE=$(mktemp)

    # Prepend archive note to briefing
    echo "⚠️ ARCHIVED: $ARCHIVE_DATE - $REASON" > "$TEMP_FILE"
    echo "Location: merchants/archive/$MERCHANT_NAME/" >> "$TEMP_FILE"
    echo "" >> "$TEMP_FILE"
    cat "$BRIEFING" >> "$TEMP_FILE"
    mv "$TEMP_FILE" "$BRIEFING"

    echo "Added archive note to briefing document"
fi

# Commit
git add "merchants/archive/$MERCHANT_NAME"
git commit -m "Archive $MERCHANT_NAME ($REASON)"

if [ $? -eq 0 ]; then
    echo "✅ Archived $MERCHANT_NAME"
else
    echo "Error: git commit failed"
    exit 1
fi
