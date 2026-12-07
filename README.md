# Krishnaraj Yadav | Data Analytics Portfolio

**Focus:** Data Analyst • Business Analyst • Business Intelligence  
**Core tools:** SQL (PostgreSQL), Python, Pandas, Excel, Power BI concepts, KPI design, data quality and business reporting

This repository presents selected work from my VANTAGE360 Customer Intelligence internship project. It is organized as a practical portfolio: business questions, KPI definitions, reusable SQL, validation logic, findings and evidence limitations.

## Project: VANTAGE360 Customer Intelligence

VANTAGE360 is a retail/customer-intelligence analytics project using a synthetic educational dataset. My documented contributions represented here focus on KPI monitoring, business performance analysis, SQL query development, analytical reconciliation and KPI governance.

### Workstreams represented

| Workstream | Scope | Portfolio evidence |
|---|---|---|
| Week 5 — KPI monitoring | Delivered revenue, orders, AOV, returns, cancellations, pending orders, channel/category and campaign analysis | KPI definitions and query patterns |
| Week 6 — KPI reconciliation & QA | Reconciliation checks, validation tracking and QA documentation | Reconciliation approach and evidence notes |
| Week 7 — Business performance intelligence | Month-over-month and year-over-year comparisons, threshold retesting and KPI monitoring | Advanced KPI analysis documented in project work |
| Week 8 — KPI governance | KPI dictionary, validation framework, UAT cases, issue tracking and aggregate-level checks | Governance SQL, Python validation script and evidence notes |

## Selected KPI definitions

- **Delivered revenue:** Sum of transaction final amount for Delivered orders only.
- **Delivered AOV:** Delivered revenue divided by the count of Delivered orders.
- **Return rate:** Returned orders divided by Returned plus Delivered orders.
- **Cancellation rate:** Cancelled orders divided by all orders.
- **Pending rate:** Pending orders divided by all orders.
- **Campaign ROAS:** Attributed campaign revenue divided by campaign budget; attribution quality must be checked separately.

Thresholds in the analysis are proposed investigation rules for the exercise, not company-approved SLAs. An alert indicates an item to investigate; it does not establish root cause.

## Repository structure

```text
.
├── README.md
├── sql/
│   └── week8_kpi_governance_query_bank.sql
├── python/
│   └── validate_week8.py
└── docs/
    └── source_and_evidence_notes.md
```

## How to use

### SQL
1. Open the script in PostgreSQL-compatible tooling.
2. Confirm the actual database schema, column names and status vocabulary.
3. Update table/column references where needed.
4. Run first in a safe development environment.
5. Compare query output with approved source totals before using it in reporting.

### Python validation
Install dependencies:

```bash
pip install pandas openpyxl numpy
```

Run the aggregate validation script with the approved source workbook:

```bash
python python/validate_week8.py path/to/VANTAGE360_Week5_KPI_and_Customer_Intelligence.xlsx
```

The script checks arithmetic consistency in supplied monthly aggregate KPI data. It is not a substitute for transaction-level validation or production database testing.

## Tools and skills demonstrated

- **SQL:** CTEs, aggregations, conditional counts, window functions, joins, KPI calculations and reconciliation patterns
- **Python:** Pandas-based workbook processing and reproducible validation
- **Excel:** KPI dictionaries, reconciliation/QA tracking, UAT and issue registers
- **Analytics:** KPI definition, trend analysis, threshold monitoring and business interpretation
- **Documentation:** evidence boundaries, assumptions, limitations and handover notes

## Important scope and evidence boundaries

- The source training data is described as synthetic/educational; findings should not be interpreted as real-company performance.
- Week 8 validation in this repository is limited to aggregate-level arithmetic checks from the supplied workbook.
- Raw transaction/support-level foreign-key and duplicate checks were not independently rerun as part of the Week 8 validation because raw source tables were not available in that pack.
- Production SQL execution, live Power BI dashboard reconciliation, ticket-level SLA/CSAT validation and live UAT are not claimed as completed.
- SQL files are reusable templates and must be mapped to the approved project schema before execution.
- Any attrition/risk score discussed in project materials is a rule-based proxy, not a validated churn probability or production ML model.

## About me

I am building practical skills in data analytics and business intelligence, with an interest in translating business questions into measurable KPIs, reliable analysis and clear reporting.

**GitHub:** [Krishnaraj-yadav](https://github.com/Krishnaraj-yadav)

---
*Portfolio note: this repository contains selected documentation, SQL templates and validation code. It intentionally excludes raw customer-level data, private internship correspondence, credentials and other contributors' files.*
