"""
VANTAGE360 Week 8 aggregate validation runner.
Usage: python validate_week8.py <path-to-week5-workbook.xlsx>
This checks only aggregate workbook consistency, not the production database/dashboard.
"""
import sys
import pandas as pd
import numpy as np

path = sys.argv[1] if len(sys.argv) > 1 else "VANTAGE360_Week5_KPI_and_Customer_Intelligence.xlsx"
m = pd.read_excel(path, sheet_name="Monthly_KPI")
checks = []
status_sum = m[["delivered_orders","returned_orders","cancelled_orders","pending_orders"]].sum(axis=1)
checks.append(("Status counts reconcile", bool((status_sum == m["total_orders"]).all()),
               f"{int((status_sum == m['total_orders']).sum())}/{len(m)} months match"))
aov = m["delivered_revenue"] / m["delivered_orders"].replace(0, np.nan)
checks.append(("Delivered AOV arithmetic", bool(np.allclose(aov, m["average_order_value_delivered"], rtol=0, atol=1e-6)),
               f"max_abs_diff={float((aov-m['average_order_value_delivered']).abs().max()):.12g}"))
ret = m["returned_orders"]/(m["returned_orders"]+m["delivered_orders"])
checks.append(("Return rate arithmetic", bool(np.allclose(ret, m["return_rate_completed"], rtol=0, atol=1e-9)),
               f"max_abs_diff={float((ret-m['return_rate_completed']).abs().max()):.12g}"))
can = m["cancelled_orders"]/m["total_orders"]
checks.append(("Cancellation rate arithmetic", bool(np.allclose(can, m["cancellation_rate"], rtol=0, atol=1e-9)),
               f"max_abs_diff={float((can-m["cancellation_rate"]).abs().max()):.12g}"))
pen = m["pending_orders"]/m["total_orders"]
checks.append(("Pending rate arithmetic", bool(np.allclose(pen, m["pending_rate"], rtol=0, atol=1e-9)),
               f"max_abs_diff={float((pen-m["pending_rate"]).abs().max()):.12g}"))
for name, passed, detail in checks:
    print(("PASS" if passed else "FAIL"), name, detail)
if not all(x[1] for x in checks):
    raise SystemExit(1)
print("NOTE: These checks validate supplied aggregates only. They do not establish source-level, dashboard, UAT, or production validation.")
