# Priority Scoring Model Reference

This document defines the complete priority scoring formula, tier classification, and SOQL query templates for the prioritization skill.

---

## Priority Score Formula

**Priority Score = Revenue Points + (Close Probability × 2) + Urgency Points**

**Score Range:** 4-16 points

---

## Revenue Points

Based on Opportunity Amount (Annual Contract Value):

| Revenue Range | Points |
|--------------|--------|
| $5M+ | 10 |
| $2M - $5M | 8 |
| $1M - $2M | 6 |
| $500K - $1M | 4 |
| $100K - $500K | 2 |
| < $100K | 1 |

**Note:** Use `Amount` field from Salesforce Opportunity. If Amount is null or 0, default to 1 point.

---

## Close Probability Points (Doubled)

Based on Salesforce Probability field (multiplied by 2):

| Probability | Points (×2) |
|------------|-------------|
| Very High (90%) | 3.6 |
| High (60%) | 2.4 |
| Medium (40%) | 1.6 |
| Low (20%) | 0.8 |
| Very Low (5%) | 0.2 |

**Calculation:** `(Probability / 100) × 2`

**Note:** If Probability is null, default to 0.4 (Medium = 0.8 points).

---

## Urgency Points

Based on Close Date proximity:

| Timeframe | Points |
|-----------|--------|
| This week (0-7 days) | +4 |
| This month (8-30 days) | +2 |
| Next month (31-60 days) | +1 |
| Later (>60 days) | 0 |

**Calculation:** Compare `CloseDate` to current date.

---

## Tier Classification

Based on Priority Score:

| Tier | Score Range | Time Allocation | Description |
|------|-------------|-----------------|-------------|
| **Tier 1 Hot** | 12-16 | 60% | Highest priority deals requiring immediate attention |
| **Tier 2 Warm** | 8-11 | 30% | Active deals requiring regular follow-up |
| **Tier 3 Watch** | 4-7 | 10% | Deals to monitor, lower touch |
| **Pipeline** | <4 | Monitor | Early-stage or low-probability deals |

---

## Post-Sales Prioritization

Launch Cases are prioritized by Health and Status (not scored):

### Priority Order:

1. **Critical (Red Health)**
   - Health = "Red" or "Critical"
   - Immediate action required

2. **At Risk (Yellow Health)**
   - Health = "Yellow" or "At Risk"
   - Requires attention to prevent escalation

3. **High Priority (Green + Launch/Test Status)**
   - Health = "Green"
   - Status = "Launch" or "Test"
   - Active launch support needed

4. **Active (Green + Build/Explore Status)**
   - Health = "Green"
   - Status = "Build" or "Explore"
   - Standard active support

5. **Lower Priority (Awaiting Handover/On Hold)**
   - Status = "Awaiting Handover" or "On Hold"
   - Minimal active work required

---

## SOQL Query Templates

### Query for Priority Dashboard (Opportunities)

```sql
SELECT 
    Id,
    Name,
    Amount,
    CloseDate,
    StageName,
    Probability,
    Account.Name,
    Account.Id,
    Account.Industry,
    Owner.Name,
    RecordType.Name,
    (SELECT UserId FROM OpportunityTeamMembers WHERE UserId = '[SALESFORCE_USER_ID]')
FROM Opportunity
WHERE 
    RecordType.Name = 'Sales'
    AND CloseDate >= [QUARTER_START_DATE]
    AND CloseDate <= [QUARTER_END_DATE]
    AND Id IN (
        SELECT OpportunityId 
        FROM OpportunityTeamMember 
        WHERE UserId = '[SALESFORCE_USER_ID]'
    )
ORDER BY CloseDate ASC
```

**Replace:**
- `[SALESFORCE_USER_ID]` - From personal-config.md
- `[QUARTER_START_DATE]` - From personal-config.md (format: YYYY-MM-DD)
- `[QUARTER_END_DATE]` - From personal-config.md (format: YYYY-MM-DD)

### Query for Direct Opportunity Update (By Opp ID)

```sql
SELECT 
    Id,
    Name,
    Amount,
    CloseDate,
    StageName,
    Probability,
    Account.Name,
    Account.Id
FROM Opportunity
WHERE Id = '[OPPORTUNITY_ID]'
```

**Use case:** When updating a specific opportunity from config.md or user request.

### Query for Launch Cases

```sql
SELECT 
    Id,
    Subject,
    Status,
    Health__c,
    Account.Name,
    Account.Id,
    CreatedDate,
    LastModifiedDate,
    Owner.Name
FROM Case
WHERE 
    RecordType.Name = 'Launch'
    AND OwnerId = '[SALESFORCE_USER_ID]'
    AND Status != 'Closed'
ORDER BY 
    CASE Health__c
        WHEN 'Red' THEN 1
        WHEN 'Yellow' THEN 2
        WHEN 'Green' THEN 3
        ELSE 4
    END,
    Status ASC,
    CreatedDate DESC
```

**Replace:**
- `[SALESFORCE_USER_ID]` - From personal-config.md

**Note:** `Health__c` is a custom field. If field name differs, adjust accordingly.

---

## Example Calculations

### Example 1: Large Deal Closing Soon
- Amount: $6M → Revenue Points: 10
- Probability: 90% → Close Probability Points: (90/100) × 2 = 1.8
- Close Date: 5 days → Urgency Points: 4
- **Total Score:** 10 + 1.8 + 4 = **15.8** → **Tier 1 Hot**

### Example 2: Medium Deal Next Month
- Amount: $1.5M → Revenue Points: 6
- Probability: 60% → Close Probability Points: (60/100) × 2 = 1.2
- Close Date: 45 days → Urgency Points: 1
- **Total Score:** 6 + 1.2 + 1 = **8.2** → **Tier 2 Warm**

### Example 3: Small Deal This Week
- Amount: $300K → Revenue Points: 2
- Probability: 20% → Close Probability Points: (20/100) × 2 = 0.4
- Close Date: 3 days → Urgency Points: 4
- **Total Score:** 2 + 0.4 + 4 = **6.4** → **Tier 3 Watch**

---

## SE Compensation Context

**2026 SE Role:** Team-target + billed revenue (3-yr share)

**Key Principles:**
- Individual success → team success
- Booked revenue → long-term merchant value
- Focus on deals that drive both immediate and long-term value

**Implications for Prioritization:**
- Tier 1 deals often represent significant revenue impact
- Post-Sales success (launches) drives long-term billed revenue
- Balance pre-sales (booking) with post-sales (billing) priorities
- Team deals require coordination and shared success

---

## Notes

- Priority scores are calculated dynamically based on current Salesforce data
- Scores can change as CloseDate approaches (urgency increases) or Probability updates
- Always use team member filter for Opportunities to capture team deals
- Post-Sales prioritization is qualitative (Health/Status) rather than quantitative (score)
- Dashboard should reflect real-time Salesforce data

---

## Field Mappings

**Salesforce Opportunity Fields:**
- `Amount` → Annual Contract Value (for Revenue Points)
- `Probability` → Close Probability (for Probability Points)
- `CloseDate` → Close Date (for Urgency Points)
- `StageName` → Deal Stage (context only)
- `Account.Name` → Account Name (display)
- `RecordType.Name` → Must be 'Sales' (filter)

**Salesforce Case Fields:**
- `Health__c` → Health Status (Red/Yellow/Green)
- `Status` → Case Status (Launch/Test/Build/Explore/etc.)
- `Subject` → Case Title (display)
- `Account.Name` → Account Name (display)
- `RecordType.Name` → Must be 'Launch' (filter)
