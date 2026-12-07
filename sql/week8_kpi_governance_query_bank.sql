-- VANTAGE360 Week 8 | KPI Governance Query Bank
-- PostgreSQL templates. Adapt table/column names to the approved project schema.
-- IMPORTANT: These are templates. Run only after confirming actual schema and status vocabulary.
-- No query result is represented as executed against production.

-- 01. Monthly delivered revenue
SELECT DATE_TRUNC('month', order_date)::date AS month,
       SUM(final_amount) AS delivered_revenue
FROM transactions
WHERE LOWER(order_status) = 'delivered'
GROUP BY 1 ORDER BY 1;

-- 02. Monthly order counts by status
SELECT DATE_TRUNC('month', order_date)::date AS month,
       COUNT(DISTINCT transaction_id) AS total_orders,
       COUNT(DISTINCT transaction_id) FILTER (WHERE LOWER(order_status)='delivered') AS delivered_orders,
       COUNT(DISTINCT transaction_id) FILTER (WHERE LOWER(order_status)='returned') AS returned_orders,
       COUNT(DISTINCT transaction_id) FILTER (WHERE LOWER(order_status)='cancelled') AS cancelled_orders,
       COUNT(DISTINCT transaction_id) FILTER (WHERE LOWER(order_status)='pending') AS pending_orders
FROM transactions GROUP BY 1 ORDER BY 1;

-- 03. Delivered AOV
SELECT SUM(final_amount) / NULLIF(COUNT(DISTINCT transaction_id),0) AS delivered_aov
FROM transactions WHERE LOWER(order_status)='delivered';

-- 04. Return rate (completed outcomes only)
SELECT COUNT(DISTINCT transaction_id) FILTER (WHERE LOWER(order_status)='returned')::numeric /
       NULLIF(COUNT(DISTINCT transaction_id) FILTER (WHERE LOWER(order_status) IN ('returned','delivered')),0) AS return_rate
FROM transactions;

-- 05. Cancellation rate
SELECT COUNT(DISTINCT transaction_id) FILTER (WHERE LOWER(order_status)='cancelled')::numeric /
       NULLIF(COUNT(DISTINCT transaction_id),0) AS cancellation_rate
FROM transactions;

-- 06. Pending rate
SELECT COUNT(DISTINCT transaction_id) FILTER (WHERE LOWER(order_status)='pending')::numeric /
       NULLIF(COUNT(DISTINCT transaction_id),0) AS pending_rate
FROM transactions;

-- 07. Repeat purchase customers (confirm qualifying status policy)
SELECT customer_id, COUNT(DISTINCT transaction_id) AS qualifying_orders
FROM transactions
GROUP BY customer_id HAVING COUNT(DISTINCT transaction_id) >= 2
ORDER BY qualifying_orders DESC;

-- 08. Repeat purchase rate using delivered orders
WITH customer_orders AS (
  SELECT customer_id, COUNT(DISTINCT transaction_id) AS order_count
  FROM transactions WHERE LOWER(order_status)='delivered'
  GROUP BY customer_id
)
SELECT COUNT(*) FILTER (WHERE order_count >= 2)::numeric /
       NULLIF(COUNT(*),0) AS repeat_purchase_rate
FROM customer_orders;

-- 09. Active customer count by month
SELECT DATE_TRUNC('month', order_date)::date AS month,
       COUNT(DISTINCT customer_id) AS active_customers
FROM transactions WHERE LOWER(order_status)='delivered'
GROUP BY 1 ORDER BY 1;

-- 10. Monthly retention proxy (customers active in consecutive months)
WITH active AS (
  SELECT DISTINCT DATE_TRUNC('month',order_date)::date AS month, customer_id
  FROM transactions WHERE LOWER(order_status)='delivered'
), paired AS (
  SELECT a.month, COUNT(*) AS retained_customers
  FROM active a JOIN active p
    ON p.customer_id=a.customer_id AND p.month=(a.month - INTERVAL '1 month')::date
  GROUP BY a.month
), prior AS (
  SELECT (month + INTERVAL '1 month')::date AS month, COUNT(*) AS prior_active
  FROM active GROUP BY month
)
SELECT p.month, p.retained_customers,
       p.retained_customers::numeric / NULLIF(prior.prior_active,0) AS month_over_month_retention
FROM paired p JOIN prior ON prior.month=p.month ORDER BY p.month;

-- 11. Customer delivered revenue and order count
SELECT customer_id, COUNT(DISTINCT transaction_id) AS delivered_orders,
       SUM(final_amount) AS delivered_revenue
FROM transactions WHERE LOWER(order_status)='delivered'
GROUP BY customer_id ORDER BY delivered_revenue DESC;

-- 12. Product performance
SELECT product_id, COUNT(DISTINCT transaction_id) AS orders,
       SUM(final_amount) FILTER (WHERE LOWER(order_status)='delivered') AS delivered_revenue,
       SUM(quantity) FILTER (WHERE LOWER(order_status)='delivered') AS delivered_units
FROM transactions GROUP BY product_id ORDER BY delivered_revenue DESC NULLS LAST;

-- 13. Campaign ROAS (summary-level; attribution is not validated by this query)
SELECT campaign_id, budget_inr, revenue_generated,
       revenue_generated / NULLIF(budget_inr,0) AS roas
FROM campaigns ORDER BY roas DESC NULLS LAST;

-- 14. Campaign aggregate weighted ROAS
SELECT SUM(revenue_generated) / NULLIF(SUM(budget_inr),0) AS aggregate_roas
FROM campaigns;

-- 15. Support CSAT (eligible closed tickets; confirm policy)
SELECT AVG(csat_score) AS avg_csat, COUNT(csat_score) AS scored_tickets,
       COUNT(*) AS eligible_tickets
FROM support_tickets
WHERE LOWER(status) IN ('closed','resolved');

-- 16. Duplicate transaction IDs
SELECT transaction_id, COUNT(*) AS row_count
FROM transactions GROUP BY transaction_id HAVING COUNT(*) > 1;

-- 17. Null/blank critical fields
SELECT
  COUNT(*) FILTER (WHERE transaction_id IS NULL) AS null_transaction_id,
  COUNT(*) FILTER (WHERE customer_id IS NULL) AS null_customer_id,
  COUNT(*) FILTER (WHERE product_id IS NULL) AS null_product_id,
  COUNT(*) FILTER (WHERE order_date IS NULL) AS null_order_date,
  COUNT(*) FILTER (WHERE order_status IS NULL OR BTRIM(order_status)='') AS null_order_status,
  COUNT(*) FILTER (WHERE final_amount IS NULL) AS null_final_amount
FROM transactions;

-- 18. Referential integrity: customer and product
SELECT COUNT(*) AS customer_fk_failures
FROM transactions t LEFT JOIN customers c USING (customer_id)
WHERE c.customer_id IS NULL;

SELECT COUNT(*) AS product_fk_failures
FROM transactions t LEFT JOIN products p USING (product_id)
WHERE p.product_id IS NULL;

-- 19. Invalid numeric values
SELECT COUNT(*) AS invalid_numeric_rows
FROM transactions
WHERE quantity < 0 OR unit_price < 0 OR discount_pct < 0 OR discount_pct > 100 OR final_amount < 0;

-- 20. Amount calculation reconciliation (rounding tolerance)
SELECT COUNT(*) AS amount_mismatch_rows
FROM transactions
WHERE ABS(final_amount - (quantity * unit_price * (1 - discount_pct/100.0))) > 0.01;

-- 21. Unexpected order statuses
SELECT LOWER(BTRIM(order_status)) AS normalized_status, COUNT(*) AS rows
FROM transactions GROUP BY 1 ORDER BY 2 DESC;

-- 22. KPI reconciliation by month against reporting output (confirm monthly_kpi schema)
WITH source_kpi AS (
  SELECT DATE_TRUNC('month',order_date)::date AS month,
         SUM(final_amount) FILTER (WHERE LOWER(order_status)='delivered') AS revenue,
         COUNT(DISTINCT transaction_id) FILTER (WHERE LOWER(order_status)='delivered') AS delivered_orders
  FROM transactions GROUP BY 1
)
SELECT s.month, s.revenue, m.delivered_revenue,
       s.revenue - m.delivered_revenue AS revenue_variance,
       s.delivered_orders, m.delivered_orders
FROM source_kpi s JOIN monthly_kpi m USING (month)
ORDER BY s.month;

-- 23. Revenue month-over-month movement
WITH r AS (
 SELECT DATE_TRUNC('month',order_date)::date AS month,
        SUM(final_amount) FILTER (WHERE LOWER(order_status)='delivered') AS revenue
 FROM transactions GROUP BY 1
)
SELECT month, revenue, LAG(revenue) OVER (ORDER BY month) AS prior_revenue,
       100.0*(revenue-LAG(revenue) OVER (ORDER BY month)) /
       NULLIF(LAG(revenue) OVER (ORDER BY month),0) AS revenue_mom_pct
FROM r ORDER BY month;

-- 24. Ticket SLA breach template (replace :sla_hours with approved target; calendar logic omitted)
SELECT COUNT(*) FILTER (
         WHERE EXTRACT(EPOCH FROM (first_response_at-created_at))/3600.0 > :sla_hours
       )::numeric / NULLIF(COUNT(*),0) AS first_response_sla_breach_rate
FROM support_tickets
WHERE first_response_at IS NOT NULL;

-- 25. Customer activity recency
SELECT customer_id, MAX(order_date) AS last_delivered_order,
       CURRENT_DATE - MAX(order_date)::date AS recency_days
FROM transactions WHERE LOWER(order_status)='delivered'
GROUP BY customer_id ORDER BY recency_days DESC;

-- 26. Data quality: missing dates, statuses, amount
SELECT
 COUNT(*) FILTER (WHERE order_date IS NULL) AS missing_order_date,
 COUNT(*) FILTER (WHERE order_status IS NULL) AS missing_status,
 COUNT(*) FILTER (WHERE final_amount IS NULL) AS missing_amount
FROM transactions;
