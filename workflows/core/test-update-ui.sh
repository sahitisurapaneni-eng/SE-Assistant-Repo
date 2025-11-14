#!/bin/bash

# SE Assistant Update UI Test Script
# Tests all Cursor UI elements for update notifications

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo ""
echo "🧪 SE Assistant Update UI Test"
echo "=============================="
echo ""

# Get repo root
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
REPO_ROOT="$( cd "$SCRIPT_DIR/../.." && pwd )"
cd "$REPO_ROOT"

# Test 1: Check workspace config
echo -e "${BLUE}Test 1: Workspace Configuration${NC}"
if [ -f ".cursor/workspace/settings.json" ] && [ -f ".cursor/workspace/tasks.json" ]; then
    echo -e "${GREEN}✓ Workspace config files exist${NC}"
    
    if grep -q "git.autofetch" .cursor/workspace/settings.json; then
        echo -e "${GREEN}✓ Auto-fetch enabled${NC}"
    else
        echo -e "${YELLOW}⚠ Auto-fetch not enabled${NC}"
    fi
    
    if grep -q "🔄 Update SE Assistant" .cursor/workspace/tasks.json; then
        echo -e "${GREEN}✓ Update task configured${NC}"
    else
        echo -e "${YELLOW}⚠ Update task missing${NC}"
    fi
else
    echo -e "${YELLOW}⚠ Workspace config incomplete${NC}"
fi
echo ""

# Test 2: Git remote check
echo -e "${BLUE}Test 2: Git Remote Configuration${NC}"
if git remote | grep -q "shopify-playground"; then
    echo -e "${GREEN}✓ shopify-playground remote configured${NC}"
    git remote get-url shopify-playground
else
    echo -e "${YELLOW}⚠ shopify-playground remote not found${NC}"
fi
echo ""

# Test 3: Fetch latest
echo -e "${BLUE}Test 3: Fetch Updates${NC}"
echo "Fetching from shopify-playground/main..."
git fetch shopify-playground main 2>&1 > /dev/null
COMMITS_BEHIND=$(git rev-list --count HEAD..shopify-playground/main 2>/dev/null || echo "0")

if [ "$COMMITS_BEHIND" -eq 0 ]; then
    echo -e "${GREEN}✓ Already up to date (0 commits behind)${NC}"
    echo ""
    echo -e "${YELLOW}To test status bar indicator:${NC}"
    echo "  Run: git reset --hard HEAD~1"
    echo "  Then check Cursor status bar (bottom-left) for ↓ 1"
else
    echo -e "${GREEN}✓ Status testable: $COMMITS_BEHIND commits behind${NC}"
    echo ""
    echo -e "${YELLOW}Check Cursor status bar (bottom-left):${NC}"
    echo "  Should show: ↓ $COMMITS_BEHIND"
fi
echo ""

# Test 4: Update script check
echo -e "${BLUE}Test 4: Update Script${NC}"
if [ -x "workflows/core/update-se-assistant.sh" ] || [ -f "workflows/core/update-se-assistant.sh" ]; then
    echo -e "${GREEN}✓ Update script exists${NC}"
    
    # Test check mode (if implemented)
    if bash workflows/core/update-se-assistant.sh --check 2>&1 | grep -q "Checking for updates"; then
        echo -e "${GREEN}✓ Check mode works${NC}"
    else
        echo -e "${YELLOW}⚠ Check mode not implemented yet${NC}"
    fi
else
    echo -e "${YELLOW}⚠ Update script missing${NC}"
fi
echo ""

# Test 5: Command Palette tasks
echo -e "${BLUE}Test 5: Manual Tests Required${NC}"
echo "Open Cursor and test:"
echo ""
echo "1. Command Palette (Cmd+Shift+P):"
echo "   → Type 'Run Task' → Should see '🔄 Update SE Assistant'"
echo ""
echo "2. Status Bar (bottom-left):"
echo "   → Should show branch name"
echo "   → If behind: Shows ↓ [number]"
echo ""
echo "3. Source Control Panel (Cmd+Shift+G):"
echo "   → Branch dropdown shows current branch"
echo "   → Sync button available in toolbar"
echo ""
echo "4. Auto-fetch (wait 3 minutes):"
echo "   → View → Output → Select 'Git'"
echo "   → Should see periodic fetch logs"
echo ""

echo -e "${GREEN}✅ Automated checks complete!${NC}"
echo ""
echo "Run this to simulate being behind:"
echo -e "${YELLOW}  git reset --hard HEAD~1${NC}"
echo ""
echo "Then test Cursor UI elements and run:"
echo -e "${YELLOW}  git pull shopify-playground main${NC}"
echo "to restore latest."
echo ""

