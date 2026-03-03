---
name: demo-followup
description: "Generate a branded HTML follow-up email after a PRE-SALES demo call to a prospect. Reads meeting transcript, answers open questions with researched links, covers key topics (marketing, analytics, apps, Editions), and saves to merchant folder. Triggered by 'demo follow-up for [merchant]', 'write demo follow-up', 'follow-up email after demo'. NOT for post-contract/implementation follow-ups - use editor-shoppy for those."
---

# Demo Follow-up Email

Generate a branded, Gmail copy-paste ready HTML follow-up email after a **pre-sales demo call**.

> **Scope: pre-sales demos only.** This skill generates branded HTML emails for prospect-facing follow-ups where presentation matters (RFP demos, discovery sessions, platform presentations). For post-contract working sessions, implementation calls, or technical follow-ups with active merchants and SIs, use `editor-shoppy` instead — it outputs plain text in a copy-paste code block, which is the right format for operational emails.
>
> **Not an email editor.** For drafting or editing standalone emails, use `editor-shoppy`.

---

## Output Format

**Default: plain text in a code block** (copy-paste ready). This is the standard for all email and communication output.

**HTML is opt-in only.** Before generating a branded HTML email, explicitly ask the user: *"Would you like this as a branded HTML email, or plain text?"* Only generate HTML if the user specifically confirms they want it. Never default to HTML without permission.

Read `personal-config.md` for tone, language, and email preferences. If not found, default to neutral professional tone, British English.

---

## Workflow

### Step 1: Read Transcript

Use `mcp_gworkspace_read_file` with the doc ID from the URL. Extract:
- **Open questions** the SE committed to follow up on
- **Key topics discussed** and what resonated
- **Pain points** raised by the merchant
- **Decisions made** and items shelved
- **Next steps** agreed in the call
- **Attendee names** (who to address the email to)
- **Merchant context** (industry, business model, requirements)

### Step 2: Research Open Questions

For each follow-up commitment from the transcript:
1. `support-core` search (Help Center) for public docs
2. `dev-mcp` for technical details if needed
3. Web search for current capabilities
4. Compile with **shareable links** (Help Center, shopify.dev, App Store)

### Step 3: Identify Relevant Topics

Based on transcript, select from (only include what's relevant):
- **Transactional emails:** Which emails Shopify sends natively (order confirmation, shipping, refunds) and why
- **Marketing automation:** Shopify Email (built-in) + Mailchimp/Klaviyo as third-party
- **Analytics & reporting:** Dashboard, ShopifyQL, Sidekick for analytics, custom reports
- **Bot/fraud protection:** Platform-level (Cloudflare WAF, shared network) + Plus checkout protection
- **International/Markets:** Multi-currency, translations, market-specific content
- **POS/Retail:** Omnichannel capabilities if discussed

### Step 4: Find Relevant Apps

4-6 apps that directly address discussed requirements:
- Search App Store: `site:apps.shopify.com [feature]`
- Include Shopify-native apps where relevant (Flow, Search & Discovery, Checkout Blocks)
- Each app: name, App Store link, one-line why it's relevant to THIS merchant
- Note "Built for Shopify" where applicable, don't oversell it

### Step 5: Shopify Editions

Web search for most recent Editions release. Short paragraph connecting it to the merchant's context (what other merchants look for, where the platform is heading). Link to Editions page.

### Step 6: Compile Next Steps

From transcript, rephrase the agreed actions. Common patterns:
- Partner engagement (migration, integration)
- Free trial store (frame as optional)
- Offer of deeper technical session on specific topics

### Step 7: Generate Email

**Default path (plain text):** Output the email body in a code block (triple backticks, no language tag) for one-click copy. Follow `editor-shoppy` email protocol: subject outside code block, body inside, no markdown formatting inside the block.

**HTML path (only if user confirmed):** Save to `merchants/[Merchant]/email-draft-[merchant-slug]-demo-followup.html` using the template in `.cursor/skills/demo-followup/references/email-template.md`.

HTML sections (in order):
1. Header (dark background, centred, title + subtitle)
2. Greeting + intro
3. Table of contents ("In this email:" with anchor links — visual only, not interactive in Gmail)
4. Open questions (one `<h2>` per topic, `.topic` blocks, "Useful links" per section)
5. Key topics (only those relevant)
6. Apps worth exploring (stacked `.app-card` blocks, single column)
7. Built for Shopify tip (`.note-box`, softened language)
8. Where Shopify Is Heading (Editions)
9. Next steps (bullet list)
10. Sign-off + footer

Gmail copy-paste rules (HTML only):
- No CSS grid or flexbox (Gmail strips them)
- Single-column layout only
- Links use full URLs
- Use `.topic` / `.app-card` blocks with border-left styling
- ToC anchor links are visual only — in-page navigation doesn't work in Gmail

### Step 8: Deliver

**Plain text:** Already in the chat as a code block. Done.

**HTML (if chosen):** Open in browser and remind: `Cmd+A → Cmd+C in the browser, then paste into Gmail.`

---

## Error Handling

- Transcript fails to load → ask SE to paste transcript text directly
- Research step fails (MCP unavailable) → note the gap inline ("Research for this section was unavailable"), proceed with partial content
- `personal-config.md` not found → proceed with neutral professional tone, British English defaults

---

## Collaboration

- **Reads:** `merchants/[Merchant]/briefing-document.md` (if available, for merchant context)
- **Reads:** `personal-config.md` (tone, language, email preferences)
- **Reads:** Meeting transcript via `mcp_gworkspace_read_file`
- **Writes:** `merchants/[Merchant]/email-draft-[merchant-slug]-demo-followup.html`

---

## Quality Checklist

- [ ] All open questions from transcript answered with researched links
- [ ] Every answer has at least one shareable link (Help Center, shopify.dev, App Store)
- [ ] Apps are relevant to THIS merchant (not generic filler)
- [ ] Latest Editions referenced with link
- [ ] Next steps match what was agreed
- [ ] Tone from personal-config.md applied (British English, no marketing fluff)
- [ ] HTML renders correctly in browser
- [ ] Single-column layout (Gmail safe)
