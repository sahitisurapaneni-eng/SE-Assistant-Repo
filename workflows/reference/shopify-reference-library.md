# Shopify Reference Library

[INTERNAL-ONLY] [UNVERIFIED - Community Maintained]

## Purpose

This reference library contains curated URLs to key Shopify resources that support solutioning, particularly for regional nuance, product-specific guidance, and feature availability. These resources are **not officially maintained** and should be treated similarly to SE-NTRAL content - helpful context but not source of truth.

**Usage Guidelines:**
- Consult these resources when solutioning involves regional considerations, payments products, or plan-specific features
- Always verify URLs are current and content is up-to-date before sharing with merchants
- Help Center (help.shopify.com) and shopify.dev remain the authoritative public sources
- Flag any stale or broken links by updating the "Last Verified" date

---

## Retail / POS Resources

### Retail Payments Regional Guide
- **URL:** https://docs.google.com/document/d/1VIRaMJ9e735PBerDO7jPYWztnyqX_UkMXX6u16JMY-w/edit
- **Coverage:** Shopify Retail Payments availability, regional nuance, POS-specific payment considerations
- **Regional Relevance:** Multi-region (covers availability by country)
- **Last Verified:** 2026-02-04
- **Notes:** Essential for any retail/POS solutioning involving payments. Includes regional availability that differs from online Shopify Payments.

### POS Hardware Compatibility
- **URL:** https://help.shopify.com/en/manual/sell-in-person/hardware/supported-hardware
- **Coverage:** Supported POS hardware by region, terminal compatibility
- **Regional Relevance:** Global (varies by country)
- **Last Verified:** 2026-02-04
- **Notes:** Official Help Center source - always reference for hardware recommendations.

---

## Plan & Pricing Resources

### Agentic Plan Handbook
- **URL:** https://vault.shopify.io/docs/craft/18772-Commercial/L&D/Product/WIP-product-fundamentals/Agentic-Plan-Handbook-Page
- **Coverage:** Agentic Plan features, positioning, AI-first commerce capabilities
- **Regional Relevance:** Global
- **Last Verified:** 2026-02-04
- **Notes:** [INTERNAL-ONLY] Vault resource for understanding Agentic Plan offering.

---

## Payments Products Resources

### Shopify Payments Availability
- **URL:** https://help.shopify.com/en/manual/payments/shopify-payments/shopify-payments-requirements
- **Coverage:** Countries where Shopify Payments is available, requirements by region
- **Regional Relevance:** Global (varies significantly by country)
- **Last Verified:** 2026-02-04
- **Notes:** Official source for SP regional availability. Check before recommending SP.

### Shop Pay Instalments Availability
- **URL:** https://help.shopify.com/en/manual/payments/shop-pay-installments
- **Coverage:** Shop Pay Instalments (SPI) availability, merchant requirements, consumer eligibility
- **Regional Relevance:** Limited regions (US, CA, UK, AU - verify current list)
- **Last Verified:** 2026-02-04
- **Notes:** SPI has more limited availability than SP. Always verify current country list.

### Shop Pay Component Documentation
- **URL:** https://shopify.dev/docs/api/shop-pay
- **Coverage:** Shop Pay Component integration for non-Shopify checkouts
- **Regional Relevance:** Markets where Shop Pay is available
- **Last Verified:** 2026-02-04
- **Notes:** For merchants wanting Shop Pay on external (non-Shopify) checkout experiences.

---

## B2B Resources

### B2B on Shopify Help Center
- **URL:** https://help.shopify.com/en/manual/b2b
- **Coverage:** B2B features, company accounts, catalogs, payment terms, quantity rules
- **Regional Relevance:** Global (feature availability varies by plan)
- **Last Verified:** 2026-02-04
- **Notes:** Official Help Center for B2B. Note: B2B checkout has different feature availability than D2C checkout.

### B2B Checkout Considerations
- **URL:** https://help.shopify.com/en/manual/b2b/checkout
- **Coverage:** B2B-specific checkout behavior, payment methods, draft orders
- **Regional Relevance:** Global
- **Last Verified:** 2026-02-04
- **Notes:** Critical for understanding D2C vs B2B checkout feature parity.

---

## Regional Availability Resources

### Local Payment Methods
- **URL:** https://help.shopify.com/en/manual/payments/accelerated-checkouts/local-payment-methods
- **Coverage:** Available local payment methods by country (iDEAL, Bancontact, etc.)
- **Regional Relevance:** Region-specific
- **Last Verified:** 2026-02-04
- **Notes:** Essential for international merchants needing local payment options.

### Markets Configuration
- **URL:** https://help.shopify.com/en/manual/markets
- **Coverage:** Shopify Markets setup, international selling, localization
- **Regional Relevance:** Global
- **Last Verified:** 2026-02-04
- **Notes:** For merchants selling to multiple countries/regions.

---

## Editions & Product Updates

### Shopify Editions Archive
- **URL:** https://www.shopify.com/editions
- **Coverage:** Latest product announcements, feature releases
- **Regional Relevance:** Global
- **Last Verified:** 2026-02-04
- **Notes:** Check for recent regional expansion or new feature availability announcements.

---

## AI & Agentic Resources

### SA Agentic Knowledge Base (LLM-Optimized)
- **URL:** https://sa-agentic-kb.quick.shopify.io/llms-full.txt
- **Coverage:** Full-text LLM-consumable knowledge base for the Agentic commerce platform, SA solutioning context, and platform capabilities
- **Regional Relevance:** Global
- **Last Verified:** 2026-02-06
- **Notes:** [INTERNAL-ONLY] Behind Shopify SSO. Designed for LLM ingestion (llms-full.txt format). Useful for Agentic Plan solutioning, AI-first commerce positioning, and understanding platform capabilities in depth.

---

## Competitive Intelligence Resources

### Commerce Battlecards
- **URL:** https://commerce-battlecards.quick.shopify.io/
- **Coverage:** Competitive positioning against major commerce platforms, objection handling, feature comparisons
- **Regional Relevance:** Global
- **Last Verified:** 2026-02-09
- **Notes:** [INTERNAL-ONLY] Behind Shopify SSO. Central hub for competitive battlecard content — useful for deal positioning, bake-offs, and responding to competitor claims.

---

## How to Add New References

When adding new resources to this library:

1. Use the standard metadata format:
```markdown
### [Document Title]
- **URL:** [full URL]
- **Coverage:** [what topics it covers]
- **Regional Relevance:** [which regions/markets]
- **Last Verified:** [YYYY-MM-DD]
- **Notes:** [any caveats, internal-only flags, or context]
```

2. Place in the appropriate category section
3. Mark `[INTERNAL-ONLY]` in notes if the resource is not publicly accessible
4. Update "Last Verified" when you confirm the link and content are current

---

**Maintenance:** This library should be reviewed quarterly to verify links and content accuracy. SEs are encouraged to flag stale resources and suggest additions.
