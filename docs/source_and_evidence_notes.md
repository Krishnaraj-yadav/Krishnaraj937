# Source and Evidence Notes

- Source workbook: a historical Week 5 VANTAGE360 aggregate KPI workbook.
- The workbook contains aggregate KPI tabs and a pre-existing Data_QA summary.
- Monthly AOV, return, cancellation, pending rates and status-count reconciliation were independently recomputed from the supplied Monthly_KPI aggregates.
- Transaction-level duplicate, foreign-key and amount checks shown in the source workbook's Data_QA sheet are inherited reported results; they were not independently rerun during the Week 8 aggregate validation because raw transaction tables were not available in that pack.
- Dashboard reconciliation, production SQL execution, ticket-level CSAT/SLA and campaign attribution validation require additional access/evidence.
- Any attrition score described in project materials is a rule-based proxy, not a validated prediction.
- SQL query bank uses assumed PostgreSQL table/field names; map them to the approved project schema before execution.
