# Call Prep Digest Format Reference

This document defines the detailed output format for call preparation briefings.

---

## Full Prep Card Template

```markdown
## 🔴 [Meeting Title] - Today
**Time:** [Day, Date] at [Time] [Timezone]
**Attendees:**
- [External Attendee Name] ([email]) - [Role/Title]
- [Shopify Attendee] ([email]) - [Role/Title]

### Org Context
[2-3 paragraph summary from:]
- Briefing document (if merchant folder exists)
- Technical assessment highlights
- Recent Drive documents
- Account status/health

**Key Details:**
- Industry: [Industry]
- GMV: [if available]
- Current Status: [Active/Launch/Discovery/etc.]
- Products: [Plus, POS Pro, Markets, etc.]

### Recent Threads
**Last 30 Days:**
- [Date]: [Brief summary of email thread]
  - Key points: [Bullet points]
  - Action items: [If any]
- [Date]: [Another thread summary]

**Open Questions:**
- [Question from recent emails]
- [Follow-up needed]

### Suggested Prep
**Topics to Cover:**
- [Topic 1] - [Why it matters]
- [Topic 2] - [Context]

**Questions to Ask:**
- [Question 1]
- [Question 2]

**Materials to Reference:**
- [Document name/link]
- [Product page/feature]

### Gaps
**Missing Information:**
- [Information needed]
- [Follow-up required]

**Next Steps:**
- [Action item from prep]
```

---

## Slack Channels for Additional Context

When preparing for calls, consider checking these Slack channels for relevant context:

- `#enterprise-solutions-arch` - Technical discussions, platform questions
- `#support-alerts` - Merchant support issues, escalations
- `#sales-ops` - Opportunity updates, deal status
- `#launch-support` - Launch-related discussions
- `#product-updates` - New features, platform changes

**Note:** Use `mcp_slack-mcp_get_messages` to search channels if needed.

---

## Merchant Folder Integration

### Priority Order for Context Gathering

1. **Merchant Folder** (`merchants/[merchant-name]/`)
   - `briefing-document.md` - Primary source for org context
   - `technical-assessment.md` - Technical details and requirements
   - `launch-plan.md` - Launch timeline and milestones
   - Recent notes or updates

2. **Google Drive**
   - Search for organization name or domain
   - Read most recent documents (last 90 days)
   - Focus on: Briefings, assessments, account plans

3. **Email Threads**
   - Search last 30 days with attendee emails
   - Identify: Recent conversations, action items, context

4. **Vault Product Updates** (Optional)
   - Search for relevant product announcements
   - Focus on: Features mentioned in merchant context

---

## Tips for Efficient Prep

### Quick Prep (5 minutes)
- Read merchant folder briefing document
- Check last 3 email threads with attendees
- Review meeting title/description for agenda

### Standard Prep (15 minutes)
- Full merchant folder review
- Drive document search and read
- Email thread analysis (last 30 days)
- Product update check (if relevant)

### Deep Prep (30+ minutes)
- All standard prep items
- Full technical assessment review
- Historical email analysis (90 days)
- Vault search for product/feature context
- Slack channel search for recent discussions

---

## Output Priority

Always prioritize meetings by time:
1. **Today** (🔴) - Full prep required
2. **Tomorrow** (🟡) - Standard prep recommended
3. **Later this week** (🟢) - Quick prep sufficient

---

## Formatting Guidelines

- Use clear section headers
- Bullet points for lists
- Bold for emphasis (key names, dates, action items)
- Links to documents/emails when available
- Keep summaries concise (2-3 paragraphs max per section)
- Highlight external attendees clearly

---

## Example Output

```markdown
## 🔴 Discovery Call - Acme Corp - Today
**Time:** Monday, Feb 9, 2026 at 2:00 PM EST
**Attendees:**
- **Jane Smith** (jane@acmecorp.com) - VP of E-commerce
- Ben Homer (ben.homer@shopify.com) - Solutions Engineer

### Org Context
Acme Corp is a mid-market retailer exploring migration from WooCommerce. 
Current GMV: $8M annually. Primary pain points: checkout customization 
limitations and multi-currency support. Currently evaluating Plus for 
B2B capabilities and Markets expansion.

**Key Details:**
- Industry: Retail
- GMV: $8M annually
- Current Status: Discovery
- Products: Plus (evaluating), Markets (interested)

### Recent Threads
**Last 30 Days:**
- Feb 5: Initial intro call scheduled
  - Key points: Discussed current platform limitations
  - Action items: Share Plus capabilities deck

### Suggested Prep
**Topics to Cover:**
- Plus B2B features - Address multi-currency needs
- Markets expansion - International growth plans

**Questions to Ask:**
- What's driving the platform evaluation?
- Timeline for migration decision?

### Gaps
**Missing Information:**
- Current tech stack details
- Integration requirements

**Next Steps:**
- Share Plus capabilities deck
- Schedule technical deep dive
```
