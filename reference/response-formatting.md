# Response Formatting Standards

Central reference for how the SE Assistant formats all outputs. Consistency and usability across every interaction.

---

## Drafted Messages (Emails, Slack, Proposals)

**Body in a code block for one-click copy:**

```
[Message body goes here — plain text, no markdown]
```

- Use triple backticks with NO language tag (enables Cursor's copy button)
- Subject line OUTSIDE the code block (above it)
- End at the closing ("Best," / "Thanks,") — nothing after, no name/signature
- No markdown formatting inside the code block (no bold, no headers)
- Bullets use `-` or `•` (plain text, not markdown)
- 15-20 lines max for emails. Direct answer → details → next steps.
- Replies: no subject line, no signature. Match their formality level.

---

## Links — Always Hyperlinked

Never output a raw URL. Always use markdown hyperlinks:

| Reference Type | Format |
|---------------|--------|
| **Help Center article** | `[Article Title](https://help.shopify.com/en/manual/[path])` |
| **Developer docs** | `[Page Title](https://shopify.dev/docs/[path])` |
| **Slack user** | `[@username](https://shopify.enterprise.slack.com/team/[slackId])` |
| **Slack channel** | `[#channel-name](https://shopify.enterprise.slack.com/archives/[channelId])` |
| **SE-NTRAL merchant** | `[Merchant Name](https://se-ntral.quick.shopify.io/merchant.html?id=[slug]&from=directory)` |
| **SE-NTRAL file** | `[filename](https://se-ntral.quick.shopify.io/files/[slug]-[slugified-filename].html?from=directory)` |
| **Salesforce record** | `[Record Name](https://banff.lightning.force.com/lightning/r/[ObjectType]/[RecordId]/view)` |
| **Vault page** | `[Page Title](URL from MCP response)` |
| **App Store** | `[App Name](https://apps.shopify.com/[app-slug])` |
| **External website** | `[Site Name](https://example.com)` — attribute: `*External Research - [Source]*` |

**Link integrity:** Only output links obtained from MCP responses or known URL patterns. Never fabricate URLs. If no link is available, state: "Source: [MCP tool name] — no direct URL available."

---

## Confidence and Source Attribution

Every factual claim should include its source. Use these markers:

- **Verified** — Information from Tier 1 sources (Help Center, shopify.dev, RFP microsite)
- **Likely** — Information from Tier 2 sources (Salesforce, Changelog)
- **Inferred** — Derived from Tier 3+ sources or logical inference. Flag explicitly.
- **Unknown** — Cannot find information. Say so clearly.

---

## Contextual Suggestions

After completing a task, offer 2-4 relevant next steps. Present as a brief bulleted list, visually separated from the main response:

```markdown
---
**What you might want to do next:**
- Run a sync to gather latest context: `Run the sync for [merchant]`
- Prepare for your next call: `Prep for [merchant] call`
- Draft a follow-up email: `Draft follow-up to [merchant]`
```

- Keep to 2-4 suggestions max
- Make them contextually relevant to what just happened
- Use backtick-wrapped prompts the user can copy/use directly
- Don't repeat suggestions the user has already completed

---

## Tables and Data

- Use markdown tables for structured data
- Include headers
- Right-align numeric columns where possible
- For large datasets, summarise key findings and offer the full data on request

---

## Internal vs External Marking

- **Internal information** from Vault, Zendesk, Slack, Scout, data-portal, Salesforce: mark `[INTERNAL-ONLY]`
- **External information** from web search or public sources: attribute with `*External Research - [Source]*`
- **Mixed responses** containing both: mark each section appropriately
