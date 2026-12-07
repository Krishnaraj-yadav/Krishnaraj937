"""
VANTAGE360 Week 8 aggregate validation runner.
Usage: python validate_week8.py <path-to-week5-workbook.xlsx>
Checks aggregate workbook consistency only, not the production database or dashboard.
"""
import sys
import pandas as pd
import numpy as np

path = sys.argv[1] if len(sys.argv) > 1 else "VANTAGE360_Week5_KPI_and_Customer_Intelligence.xlsx"
monthly = pd.read_excel(path, sheet_name="Monthly_KPI")
checks = []

status_sum = monthly[["delivered_orders", "returned_orders", "cancelled_orders", "pending_orders"]].sum(axis=1)
checks.append(("Status counts reconcile", bool((status_sum == monthly["total_orders"]).all()),
               f"{int((status_sum == monthly['total_orders']).sum())}/{len(monthly)} months match"))

aov = monthly["delivered_revenue"] / monthly["delivered_orders"].replace(0, np.nan)
aov_diff = (aov - monthly["average_order_value_delivered"]).abs().max()
checks.append(("Delivered AOV arithmetic", bool(np.allclose(aov, monthly["average_order_value_delivered"], rtol=0, atol=1e-6)),
               f"max_abs_diff={float(aov_diff):.12g}"))

ret = monthly["returned_orders"] / (monthly["returned_orders"] + monthly["delivered_orders"])
ret_diff = (ret - monthly["return_rate_completed"]).abs().max()
checks.append(("Return rate arithmetic", bool(np.allclose(ret, monthly["return_rate_completed"], rtol=0, atol=1e-9)),
               f"max_abs_diff={float(ret_diff):.12g}"))

can = monthly["cancelled_orders"] / monthly["total_orders"]
can_diff = (can - monthly["cancellation_rate"]).abs().max()
checks.append(("Cancellation rate arithmetic", bool(np.allclose(can, monthly["cancellation_rate"], rtol=0, atol=1e-9)),
               f"max_abs_diff={float(can_diff):.12g}"))

pending = monthly["pending_orders"] / monthly["total_orders"]
pending_diff = (pending - monthly["pending_rate"]).abs().max()
checks.append(("Pending rate arithmetic", bool(np.allclose(pending, monthly["pending_rate"], rtol=0, atol=1e-9)),
               f"max_abs_diff={float(pending_diff):.12g}"))

for name, passed, detail in checks:
    print(("PASS" if passed else "FAIL"), name, detail)

if not all(item[1] for item in checks):
    raise SystemExit(1)

print("NOTE: These checks validate supplied aggregates only. They do not establish source-level, dashboard, UAT, or production validation.")
