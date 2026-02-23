# Privacy Knowledge Base Index

## Overview

60 Q&A entries across 6 categories, covering GDPR, DPAs, cross-border transfers, AI privacy, consent management, and data security.

**Location:** `.cursor/skills/privacy-advisor/data/knowledge-base/`

**Version:** 2.2 (sourced from Google Sheets/Slides)

---

## Categories

### 1. Consent Management (12 entries)
**File:** `consent-management.json`
**ID range:** cm-001 to cm-012

**Key topics:**
- Consent processes & documentation
- Privacy rights disclosure
- Managing consent preferences
- Third-party data sharing
- GDPR/CCPA compliance
- Privacy policy generator
- Data retention criteria
- Secure deletion vs erasure
- Right-to-be-forgotten
- Data access & deletion
- Policy review cycles
- Visitor privacy

**Merchant challenges:**
- Finding right consent types without impeding buyer journey
- Keeping accurate consent records across platforms
- Staying compliant across multiple jurisdictions
- Personalizing experiences while respecting privacy preferences
- Defining data usage, retention, and deletion clearly

**Shopify positioning:**
- Customizable consent forms (clear, digestible format)
- Centralized consent tracking (unified commerce)
- Regulatory monitoring (auto-updates for GDPR/CCPA)
- Segmentation-based personalization (aggregated data, not PII)
- Third-party tool integration support

---

### 2. Data Minimization (12 entries)
**File:** `data-minimization.json`
**ID range:** dm-001 to dm-012

**Key topics:**
- Necessary data policies
- Feature-specific minimization
- GDPR/CCPA compliance verification
- Retention policies
- Data review & deletion
- Staff/merchant privacy training
- Communicating data usage
- Government access (FISA §702, CLOUD Act)
- Privacy policy summary
- Notifying users of policy changes
- Data preference management
- Feedback process

**Merchant challenges:**
- Balancing collecting only necessary data vs business analytics needs
- Defining clear data collection purposes without repurposing
- Communicating privacy practices clearly
- Making privacy information easily accessible
- Creating straightforward consent protocols

**Shopify positioning:**
- Limiting collection to essentials
- Clear data erasure implementation
- Privacy policy templates
- Prominent consent displays
- User-friendly consent management tools

---

### 3. Data Security (5 entries)
**File:** `data-security.json`
**ID range:** ds-001 to ds-005

**Key topics:**
- Security measures (PCI DSS, SSL, fraud detection)
- Breach incident response
- Encryption standards (SSL/TLS transit, AES at rest)
- Access control (RBAC, 2FA)
- Security audits (SOC2, vulnerability assessment)

**Merchant challenges:**
- Defending against advanced data theft attempts
- Managing data integrity with customer transparency demands
- Tracking data movements across regulatory jurisdictions
- Balancing AI personalization with data security
- Evaluating third-party compliance

**Shopify positioning:**
- Advanced security (end-to-end encryption, PCI DSS, fraud detection, ML algorithms)
- Transparent data tools (policy mgmt, customer data access/modify/delete)
- Compliance simplification (data movement tracking)
- AI + security balance (aggregated data for personalization, not PII)
- Third-party compliance oversight

---

### 4. AI and Privacy (8 entries)
**File:** `ai.json`
**ID range:** ai-001 to ai-008

**Key topics:**
- Data collection for AI features
- Consent for AI
- Security protocols for AI data
- Third-party AI data sharing
- Data access/delete for AI
- AI deployment compliance
- EU AI Act implications
- Third-party AI vendor risk management

**Merchant challenges:**
- AI data collection compounds privacy concerns
- Protecting large datasets from cyber attacks
- Extensive data collection for personalization raises privacy concerns
- Lack of algorithm transparency erodes consumer trust
- Complex, jurisdictionally inconsistent AI + privacy regulations

**Shopify positioning:**
- Responsible data management (transparency on collection & usage)
- Robust security (encryption, 2FA, fraud detection, fewer transfer points)
- Privacy-respecting personalization (aggregated data segmentation, not PII)
- Algorithm transparency (Help Center blogs explaining AI processes)
- Jurisdictionally adaptive compliance tools

---

### 5. Regulatory Compliance (7 entries)
**File:** `regulatory-compliance.json`
**ID range:** rc-001 to rc-007

**Key topics:**
- Major regulation compliance (GDPR, CCPA, LGPD, PIPEDA)
- Non-compliance consequences
- Adapting to regulatory changes
- Data Processing Agreements (DPA)
- Third-party audits (SOC2, PCI DSS)
- Transfer Impact Assessment (TIA)
- DPIA support

**Merchant challenges:**
- Operating across multiple jurisdictions with varying privacy laws
- Keeping up with frequent regulatory updates
- Ensuring new technologies comply with existing regulations
- Balancing compliance complexity with user-friendly interfaces
- Responding to incidents with legal and reputational consequences

**Shopify positioning:**
- Built-in compliance tools (privacy policies, consent mgmt, DPAs)
- Proactive regulatory monitoring & tool updates
- Tech integration designed for continuous compliance
- Clear, user-friendly interfaces maintaining customer trust
- Incident response frameworks & breach guidance

---

### 6. Data Sharing & Cross-Border (16 entries)
**File:** `data-sharing-crossborder.json`
**ID range:** dscb-001 to dscb-016

**Key topics:**
- Cross-border transfers (SCCs + supplementary measures)
- Data residency & center locations
- Third-party vendor compliance
- Data localization requirements
- Subprocessor data sharing
- SCCs protection
- Government access post-Schrems II
- App Store compliance
- EU-US Data Privacy Framework
- Shopify Markets multi-jurisdictional selling
- Shop Pay payment data handling
- Shopify Audiences data sharing
- Shopify Capital data sharing
- PIPEDA applicability
- Tax compliance data sharing
- Shopify Flow automation privacy

**Merchant challenges:**
- Navigating varying international privacy laws while enabling cross-border flows
- Understanding data transfer legal frameworks
- Data localization requirements creating operational friction
- Ensuring third-party app compliance with cross-border regulations
- Monitoring evolving transfer mechanisms (SCCs, adequacy decisions)

**Shopify positioning:**
- Global platform with cross-border compliance (SCCs + safeguards)
- DPA provisions for international transfers (latest SCCs + supplementary measures)
- Proactive framework monitoring (adapts to regulatory changes)
- Subprocessor oversight (cross-border flow management)
- Localization support (documentation + compliance tools)

---

## Escalation Paths

**Consistent across all categories:**
- `#revenue-legal` — Legal & policy questions
- `#support-privacy-legal` — Privacy-specific support escalations
- `revenue-legal@shopify.com` — Email escalation
- `#help-plus-security` — Security-specific questions (esp. data breach, incident response)

**Category-specific escalations noted in individual entries.**

---

## When to Use Each Category

| SE asks about... | Use category |
|---|---|
| Consent forms, cookie banners, right-to-be-forgotten | Consent Management |
| Data collection limits, transparency, policy changes | Data Minimization |
| Encryption, PCI DSS, security audits, breach response | Data Security |
| AI data usage, ML privacy, EU AI Act | AI and Privacy |
| GDPR/CCPA/PIPEDA compliance, DPAs, audits | Regulatory Compliance |
| Cross-border transfers, SCCs, subprocessors, data residency | Data Sharing & Cross-Border |

**Multi-category questions:** Synthesize entries from multiple files. Example: "AI and GDPR" → pull from AI + Regulatory Compliance.
