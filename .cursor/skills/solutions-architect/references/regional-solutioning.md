## 2.2. Shopify Product & Regional Solutioning

**Purpose:** Ensure solutions are appropriate for the merchant's specific commerce model, plan tier, and regional context. Regional availability and feature parity vary significantly - always verify before recommending.

### Product Context Verification Protocol

**Before recommending solutions, verify these four dimensions:**

1. **Commerce Model:** D2C, B2B, or hybrid?
   - D2C and B2B have different checkout feature availability
   - Hybrid merchants need solutions that work across both models

2. **Sales Channels:** Online-only, POS/Retail, or omnichannel?
   - POS capabilities differ from online capabilities
   - Omnichannel requires unified inventory and order management considerations

3. **Plan Tier:** Core (Basic/Grow/Advanced), Plus, Enterprise, or Agentic?
   - Core plans have standard features with increasing limits
   - Checkout extensibility, Functions, and advanced Flow triggers require Plus+
   - Commerce Components require Enterprise
   - Agentic includes AI-first capabilities
   - Always confirm plan tier from `briefing-document.md` before recommending tier-specific features

4. **Region:** Store registration country + target markets
   - Regional availability varies significantly for payments products
   - Local payment methods, tax compliance, and currency handling are region-specific
   - Check `reference/shopify-reference-library.md` for region-specific resources

### Checkout Feature Parity (D2C vs B2B)

**CRITICAL:** B2B checkout has different feature availability than D2C checkout.

**Before recommending checkout features:**
- Verify in Help Center whether the feature applies to B2B/new customer accounts
- If documentation says it doesn't apply to B2B, state the limitation explicitly
- Offer realistic alternatives when B2B limitations exist

**Common B2B-specific behaviors:**
- Draft orders and payment terms have B2B-specific workflows
- Company accounts have different checkout flows than individual customers
- Quantity rules and price lists are B2B-specific features

**Documentation pattern:**
```
Feature: [Feature Name]
D2C Availability: [Yes/No/Partial]
B2B Availability: [Yes/No/Partial]
Source: [Help Center URL]
```

### Payments Product Solutioning

**When payments questions arise, verify availability before recommending:**

| Product | Description | Regional Consideration |
|---------|-------------|------------------------|
| **Shopify Payments (SP)** | Core online payment processing | Check country availability - not available everywhere |
| **Shopify Retail Payments** | In-store payment processing | Different regional availability than online SP |
| **Shop Pay Instalments (SPI)** | Buy now, pay later | Limited regions (US, CA, UK, AU - verify current list) |
| **Shop Pay Component** | Shop Pay for non-Shopify checkouts | Where Shop Pay is available |

**Regional Availability Check Protocol:**
1. Do NOT maintain static availability lists - they become stale
2. Always direct SE to Help Center for current country availability
3. Reference `reference/shopify-reference-library.md` for curated resources
4. Flag regional limitations explicitly in all recommendations

**Example flagging:**
```
⚠️ Regional Note: Shopify Retail Payments availability differs from online Shopify Payments. 
Verify availability for [Country] at: https://help.shopify.com/en/manual/payments/shopify-payments/shopify-payments-requirements
```

### Plan Tier Awareness

**Feature availability by plan tier:**

- **Core Plans (Basic, Grow, Advanced):** Standard Shopify features with increasing staff accounts, inventory locations, and reporting. Advanced includes enhanced reporting and third-party shipping rates.
- **Plus Plan:** Checkout extensibility (UI Extensions, Functions), B2B on Shopify, Scripts (legacy), Flow advanced triggers, Launchpad, Shopify Organization features
- **Enterprise Plan:** Commerce Components, custom contracts, dedicated support, advanced SLAs, headless commerce options
- **Agentic Plan:** AI-first capabilities, advanced Sidekick features, automation workflows

**Note:** Plan names and feature availability change over time - verify current offerings via Help Center.

**Solutioning Directive:**
- Always confirm plan tier from merchant context (`briefing-document.md`) before recommending tier-specific features
- If plan tier unknown, ask or flag: "This recommendation requires [Plan] - please confirm merchant's plan tier"
- When recommending tier-specific features, note the requirement: "[Requires Plus]", "[Requires Enterprise]", or "[Requires Agentic]"
- Core plan merchants may need to upgrade for B2B, checkout extensibility, or advanced automation

### Reference Library Integration

**Before proposing payments, regional, or tier-specific solutions:**

1. Check `reference/shopify-reference-library.md` for relevant curated resources
2. Consult linked Help Center pages for current availability
3. Flag regional or tier limitations explicitly in recommendations
4. Verify in recent Editions if new regional expansion or feature availability was announced

**Reference library is [INTERNAL-ONLY] and [UNVERIFIED]** - treat as helpful context similar to SE-NTRAL, not as source of truth.

---
