# Technical Assessment - [Merchant Name]

## Opportunity Name
[Opportunity Name from Salesforce]

---

## Opportunity Details

**Solutions Engineer Name:** [SE Name]  
**Account Executive Name:** [AE Name]  
**Partner Attached:** [Yes / No]  
**Partner Name:** [Partner Name if attached]  
**Current Ecommerce Provider:** [Current platform]  
**Current POS Provider:** [Current POS if applicable]

*Sources: Salesforce Opportunity, Discovery notes, merchant website*

---

## Key Metrics

**Total Revenue:** [Currency with symbol and year - e.g., "$50M USD (2024)"]  
**D2C Revenue:** [Currency with symbol and year - e.g., "$35M USD (2024)"]  
**Retail Revenue:** [Currency with symbol and year - e.g., "$15M USD (2024)"]  
**Geographic Presence:** [Comma-separated list - e.g., "UK, EU, NA" or "Global"]  
**Timeline to Launch:** [<30 days / 30-60 days / 60-90 days / 90+ days / TBD]

*Sources: Salesforce Account and Opportunity, Discovery notes*

---

## Opportunity Context

### Compelling Event (50-100 words) ⭐ CRITICAL
[What is driving urgency? Contract renewal, platform EOL, business initiative?]

*Source: Salesforce Opportunity 'Compelling Event' field*

### Business Problem (100-200 words) ⭐ CRITICAL
[What core challenges are they trying to solve with this migration?]

*Source: Salesforce Opportunity 'Business Problem' field, Discovery notes*

---

## Business Overview (200-400 words)

[Provide 2-3 paragraphs covering:
- Company history and background
- Primary products/services
- Market position and competitive landscape
- Unique value proposition
- Brand positioning]

*Sources: Company website, discovery calls, Salesforce account notes*

---

## Business Goals

[List 3-7 key business objectives for this migration. Format as bullet points.]

**Example:**
- Increase conversion rate by 25% through improved checkout experience
- Reduce operational overhead by consolidating tech stack
- Enable international expansion to 5 new markets within 12 months
- Improve time-to-market for new product launches

*Source: Discovery notes, RFP, Salesforce*

---

## Merchant Challenges

[List current pain points and limitations. Format as bullet points with specific details.]

**Example:**
- Manual inventory sync between 50+ retail locations
- Limited B2B ordering capabilities on current platform
- Legacy POS doesn't support modern payment methods (tap-to-pay, digital wallets)
- No unified customer view across channels
- Current platform lacks headless commerce capabilities

*Source: Discovery calls, technical requirements documentation*

---

## Discovery Gaps

[Outline any information gaps that need follow-up. Format as bullet points. Mark priority level: HIGH / MEDIUM / LOW]

**Example:**
- [HIGH] Need clarification on PIM integration requirements
- [MEDIUM] Outstanding questions about loyalty program data migration
- [LOW] Confirm exact number of SKUs to be migrated

*Source: Discovery calls, technical assessment*

---

## Current Tech Stack Summary

[Provide 1-2 paragraph overview of their current technical ecosystem. Highlight key integrations and dependencies.]

*Source: Discovery notes, technical documentation*

---

## Tech Stack Details

**Common system types to document:**
- Ecommerce Platform
- ERP (Enterprise Resource Planning)
- PIM (Product Information Management)
- OMS (Order Management System)
- CRM (Customer Relationship Management)
- Payment Gateway
- Shipping/Fulfillment
- POS (Point of Sale)
- Loyalty Platform
- Marketing Automation
- Analytics
- Search/Merchandising
- DAM (Digital Asset Management)

| System | Current Solution | Future Solution | Notes |
|--------|------------------|-----------------|-------|
| [System Type] | [Current Solution] | [Future Solution] | [Migration notes] |
| [System Type] | [Current Solution] | [Future Solution] | [Migration notes] |
| [System Type] | [Current Solution] | [Future Solution] | [Migration notes] |
| [System Type] | [Current Solution] | [Future Solution] | [Migration notes] |
| [System Type] | [Current Solution] | [Future Solution] | [Migration notes] |

*Add additional rows as needed*

---

## Architecture Challenges to Focus On

[Highlight specific technical challenges that need deep focus. Format as bullet points with context.]

**Example:**
- Complex B2B pricing matrix with customer-specific discounts
- Real-time inventory sync across 100+ locations
- Multi-currency support with dynamic pricing
- Headless architecture for mobile app integration

*Source: Discovery calls, technical requirements*

---

## International Architecture

*Include this section ONLY if: Geographic Presence includes multiple regions*

[Document international expansion strategy and requirements]

**Topics to cover:**
- Market expansion strategy
- Localization requirements (language, currency, payment methods)
- Global inventory management approach
- Cross-border shipping considerations
- Regional compliance requirements (GDPR, local regulations)

*Source: Discovery notes, business requirements*

---

## Hardware

[Highlight hardware context and challenges. Format as bullet points with context.]

**Topics to cover:**
- List of current hardware
- Hardware requirements:
  - How many till points
  - Receipt printer
  - Cash drawer
  - Payment terminal
  - Mobile POS
  - Tap to pay
  - Barcode label printer
  - Barcode scanner
  - Tablet stand
  - USB hubs
- Potential challenges:
  - RFID
  - Self-service checkout
  - Fiscal hardware
  - Certified POS
  - Desktop solution

*Source: Discovery calls, technical requirements*

---

## Shopify Fit Assessment

**Evaluation Guide:**
- ✅ Native Fit: Shopify handles this out-of-the-box
- 🔄 Apps/Custom Required: Needs apps or custom development  
- ❌ Gap/Challenge: Significant challenge or not possible

**Common features to assess:**
- Multi-currency & multi-language
- B2B functionality
- POS integration
- Complex product variants
- Subscription/recurring payments
- Wholesale portal
- Custom pricing rules
- Advanced inventory management
- Headless commerce
- Retail hardware integration
- Fiscal compliance for retail stores
- Inventory management
- ERP integration
- Marketplace functionality

| Product Feature | Fit | Why It's Needed | Shopify Solution |
|----------------|-----|-----------------|------------------|
| [Feature Name] | [✅/🔄/❌] | [Business reason] | [Native feature / App / Custom] |
| [Feature Name] | [✅/🔄/❌] | [Business reason] | [Native feature / App / Custom] |
| [Feature Name] | [✅/🔄/❌] | [Business reason] | [Native feature / App / Custom] |
| [Feature Name] | [✅/🔄/❌] | [Business reason] | [Native feature / App / Custom] |
| [Feature Name] | [✅/🔄/❌] | [Business reason] | [Native feature / App / Custom] |

*Add additional rows as needed. Include links to relevant documentation where applicable.*

---

## Migration Considerations

[Document key migration planning items. Format as structured sections.]

### Data Migration
- Customer data (accounts, order history)
- Product catalog (SKUs, variants, images)
- Content (pages, blog posts)
- SEO considerations (URL redirects)

### Integration Planning
- Critical integrations needed for launch
- Nice-to-have integrations (post-launch)
- Custom development requirements

### Risk Factors
- Technical risks
- Timeline risks
- Resource constraints

### Testing Strategy
- UAT approach
- Performance testing
- Integration testing

*Source: Technical assessment, discovery notes*

---

## Immediate Actions (Next 2 Weeks)

[List concrete next steps with owners. Format: Action item | Owner | Due Date]

**Example:**
1. Schedule technical deep-dive on PIM integration | SE Name | Jan 15
2. Provide Shopify B2B demo | SE Name | Jan 18  
3. Merchant to share current API documentation | Merchant Tech Lead | Jan 20
4. Partner to submit SOW for custom development | Partner PM | Jan 22

*Source: Meeting notes, identified gaps*

---

## Strategic Recommendations

[Provide strategic guidance based on assessment. Format as numbered recommendations with rationale.]

**Example:**

1. **Phase the migration by geographic region (UK first, then EU, then NA)**  
   *Rationale: Reduces risk and allows for learnings between phases*

2. **Implement headless architecture from day one**  
   *Rationale: Enables future mobile app without re-platforming*

3. **Partner with [Partner Name] for custom B2B development**  
   *Rationale: Specialized expertise in complex B2B requirements*

*Source: Technical assessment, industry best practices*

---

## Key Resources

**Meeting Recordings:** [Link to recordings]  
**Google Drive:** [Link to folder with call transcripts and demo notes]  
**Slack Channel:** [#channel-name]  
**Technical Docs:** [Link to Salesforce files or Google Drive]  
**Business Docs:** [Link to RFP, requirements docs, etc.]  
**Salesforce Opportunity:** [Direct link to SFDC opportunity record]

*Sources: Google Drive, Zoom, Gong, Slack, Salesforce*

---

## Team Contacts

### Shopify Team
**Solutions Engineer:** [SE Name] ([SE Email])  
**Account Executive:** [AE Name] ([AE Email])  
**Other:** [Additional Shopify contacts if applicable]

### Merchant Contacts
[Format: Name | Role | Email | Notes]

**Example:**
- John Smith | CTO | john.smith@merchant.com | Technical decision maker
- Jane Doe | Head of Ecommerce | jane.doe@merchant.com | Business stakeholder

### Partner Contacts
*Include only if Partner Attached = Yes*

[Format: Name | Company | Role | Email]

---

## Assumptions Made

[List any assumptions made while completing this document. This helps identify areas that need validation.]

**Example:**
- Assumed current platform is Magento 2.x (needs confirmation)
- Assumed all product data is maintained in PIM system
- Estimated 50K SKUs based on website observation

---

## Outstanding Questions

[List gaps in information that need follow-up. Mark priority: HIGH / MEDIUM / LOW]

**Example:**
- [HIGH] What is the exact data structure for customer tier pricing?
- [MEDIUM] Who will own ongoing Shopify admin after launch?
- [LOW] Preferred staging environment approach?

---

## Conclusion

### Migration Intent Rating ⭐ CRITICAL
[High / Medium / Low]

*Valid options: High | Medium | Low*  
*Source: Overall assessment based on engagement, budget, timeline, fit*

### Overall Assessment

[Provide 2-3 paragraph summary covering:
- Overall fit for Shopify
- Key opportunities
- Main challenges
- Recommended approach
- Confidence level in successful migration]

---

## Validation Checklist

Before finalizing this document:
- [ ] All critical fields (marked ⭐) are completed
- [ ] Salesforce data cross-referenced and accurate
- [ ] Tech stack details verified with merchant
- [ ] Fit assessment reviewed with product specialists
- [ ] Migration considerations discussed with partner (if applicable)
- [ ] Next steps confirmed with all stakeholders
- [ ] Document shared with Account Executive for review

---

*Last Updated: [Date]*  
*Document Version: [Version number]*  
*Salesforce Opportunity ID: [SFDC Opp ID]*  
*Salesforce Account ID: [SFDC Account ID]*

**CRITICAL REMINDER:** This technical assessment should contain ONLY actual merchant information from discovery sessions, solution design workshops, and stakeholder conversations. Do NOT populate with placeholder text, template artifacts, or generic content. If information is not yet available, leave sections empty or mark as "Pending discovery" rather than including boilerplate content.
