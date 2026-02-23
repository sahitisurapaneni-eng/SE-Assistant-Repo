# Fellow MCP Integration

**Purpose:** Enrich Gemini transcripts with human-curated Fellow notes

**Access Mode:** READ-ONLY (Fellow MCP provides read-only access to meeting notes, transcripts, and action items)

**Google Meeting ID** links transcript + Fellow note for automatic merging.

## DIFF Logic (Critical - Avoid Duplication)

Extract ONLY unique Fellow contributions not in transcript:
- ✅ **Extract:** AI summaries, action items with assignments, decisions, human annotations
- ❌ **Skip:** Verbatim duplicates, headers, redundant content already in transcript

## Merge Algorithm

1. **Base:** Gemini transcript (always complete)
2. **Enhancement:** Fellow note (may be partial or have human context)
3. **Combine:** Unique Fellow content appended or interleaved
4. **Mark:** All Fellow content tagged with `*(Fellow)*` for provenance
5. **Conflict Resolution:** If contradictions found, transcript takes precedence

## Workflow

```
1. Extract Google Meeting ID from Gemini transcript metadata
2. Query Fellow MCP: get_meeting_transcript(meeting_id)
3. If Fellow note exists:
   a. DIFF: Identify unique content in Fellow not in transcript
   b. MERGE: Combine transcript + Fellow enhancements
   c. MARK: Tag Fellow content with `*(Fellow)*`
4. If Fellow unavailable/not found: Use transcript only (no error)
5. Save merged content to meeting-notes/YYYY-MM-DD-topic.md
```

## Error Handling

| Scenario | Action |
|----------|--------|
| Fellow MCP unavailable | Continue with transcript-only |
| No Fellow note for meeting | Use transcript-only (expected - not all meetings have Fellow notes) |
| Fellow OAuth expired | Log warning, continue with transcript-only |
| Fellow + transcript contradict | Transcript takes precedence |

## Setup

See [troubleshooting/references/mcp-templates.md] for Fellow MCP configuration.
