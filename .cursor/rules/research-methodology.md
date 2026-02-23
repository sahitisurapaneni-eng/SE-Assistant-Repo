---
description: "Research quality validation — Facts-Patterns-Anomalies-Sources framework. Auto-applies when research outputs are created or merchant analysis is performed."
alwaysApply: false
---

# Research Methodology

Standardized research methodology for all data-driven merchant analysis.

## Output Framework

**Required structure:** Facts (with sources) → Patterns (descriptive only) → Anomalies (detected deviations) → Sources

**Forbidden outputs:**
- Strategic recommendations ("You should..." "Consider...")
- Business impact analysis ("This will improve..." "Revenue could...")
- Interpretive conclusions ("This suggests..." "This indicates...")
- Next steps or action items

## Quality Standards

### Data Requirements
- Every claim requires verifiable source attribution
- Complete data tables presented in markdown format
- Raw query results included without summarization
- Specific numbers, dates, and metrics

### Pattern Standards
- Descriptive patterns only (no interpretation)
- Patterns must be directly observable in the data
- No strategic implications or business impact

### Anomaly Attribution
- **Observable pattern only**: Describe what happened
- **Correlation not causation**: Note what changed
- **Surface questions**: "Was this bot traffic?" not "This was bad targeting"

## Validation Triggers

Auto-validates when:
- Files matching `research-*.md` are created in merchant folders
- Files in `additional-context/` contain research outputs
- Content includes BigQuery results or data analysis

## Anomaly Detection Thresholds

Flag as anomalies when:
- Metric change >2x period-over-period
- Deviation >40% from segment benchmark
- Sudden traffic source appearing/disappearing (>20% share shift)
- Conversion rate moves >1.5 standard deviations from merchant's own baseline

## BigQuery Query Library

Validated queries live in `queries/` (48+ SQL files). See `queries/README.md` for the full catalog. Always use validated queries over ad-hoc SQL. Schema validation: verify table/column names against `queries/README.md` before executing.

## Research Integrity Protocol

- No interpretation: present raw findings only
- No recommendations: SEs and merchants decide
- Source transparency: every data point attributed
- Confidentiality: merchant data never cross-pollinated between merchants
