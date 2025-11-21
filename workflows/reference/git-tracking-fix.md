# Quick Fix: Enable Cursor Update Notifications

**Issue:** Cursor doesn't show update notifications (↓ indicator) when team pushes updates to main.

**Cause:** Local `main` branch isn't tracking `origin/main`.

**Solution:** Run this one-liner in terminal:

```bash
cd [your-workspace-path] && git branch --set-upstream-to=origin/main main
```

Replace `[your-workspace-path]` with your actual Merchants folder path, e.g., `/Users/yourname/Desktop/Merchants`

---

## Verification

After running the command, check it worked:

```bash
git branch -vv | grep "^\* main"
```

**Expected output:**
```
* main                                    abc1234 [origin/main] Merge pull request...
```

The `[origin/main]` part confirms tracking is enabled.

---

## What This Does

Sets up branch tracking so Git knows to compare your local `main` against the remote `origin/main`. Once configured:

1. Cursor automatically checks for updates
2. Shows (↓) indicator when updates available
3. Click indicator → pulls latest version
4. No manual checking needed

---

## Future Setup Runs

The setup workflow (v8.7.2+) now includes this step automatically:
- **Step 2.2**: Configure Git Tracking

So future users and re-runs will have this configured automatically.

---

## Alternative: Re-run Setup

If you prefer an automated fix (and you're on v8.0+), just run:

```
Set up SE Assistant
```

The setup workflow will:
- Detect you're an existing user
- Run Step 2.2 (Configure Git Tracking)
- Fix the tracking automatically
- Validate everything works

**Note:** This is safe for existing installations - won't modify your personal-config.md or merchant folders.

**Requirement:** You must have v8.0+ installed (orchestrator.mdc exists) for this to work.

