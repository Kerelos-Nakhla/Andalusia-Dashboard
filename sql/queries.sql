-- Andalusia-Dashboard: analyst queries
-- ============================================================
-- Dialect: SQLite 3 (window functions, CTEs). The billing table covers
-- March to May 2025, one row per business unit, country, department, date
-- and payment type. Revenue variance is actual_revenue - target_revenue,
-- so a negative number is a shortfall.
-- Load the workbooks and run everything with:
--   python3 sql/run_queries.py

-- Q1. For each business unit, the top 3 departments by revenue variance against target.
WITH variance AS (
    SELECT b.bu,
           d.medical_department_name,
           SUM(f.actual_revenue) AS actual_revenue,
           SUM(f.target_revenue) AS target_revenue,
           SUM(f.actual_revenue) - SUM(f.target_revenue) AS revenue_variance
    FROM fact_billing f
    JOIN dim_bu                 b ON b.bu_key                 = f.bu_key
    JOIN dim_medical_department d ON d.medical_department_key = f.medical_department_key
    GROUP BY b.bu, d.medical_department_name
), ranked AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY bu ORDER BY revenue_variance DESC) AS rn
    FROM variance
)
SELECT bu, rn AS rank_in_bu, medical_department_name, actual_revenue, target_revenue, revenue_variance
FROM ranked
WHERE rn <= 3
ORDER BY bu, rn;

-- Q2. Monthly realization rate (actual divided by target revenue) per business unit, March to May 2025.
WITH monthly AS (
    SELECT b.bu,
           f.date,
           SUM(f.actual_revenue) AS actual_revenue,
           SUM(f.target_revenue) AS target_revenue
    FROM fact_billing f
    JOIN dim_bu b ON b.bu_key = f.bu_key
    GROUP BY b.bu, f.date
), with_rate AS (
    SELECT bu, date,
           actual_revenue, target_revenue,
           ROUND(100.0 * actual_revenue / NULLIF(target_revenue, 0), 2) AS realization_rate_pct,
           ROUND(100.0 * LAG(actual_revenue) OVER (PARTITION BY bu ORDER BY date)
                 / NULLIF(LAG(target_revenue) OVER (PARTITION BY bu ORDER BY date), 0), 2) AS prev_rate_pct
    FROM monthly
)
SELECT bu, date, actual_revenue, target_revenue, realization_rate_pct,
       ROUND(realization_rate_pct - prev_rate_pct, 2) AS change_vs_previous_month_pp
FROM with_rate
ORDER BY bu, date;

-- Q3. Payer mix: each payment type's share of a business unit's actual revenue.
WITH mix AS (
    SELECT b.bu,
           p.payment_type,
           SUM(f.actual_revenue) AS actual_revenue
    FROM fact_billing f
    JOIN dim_bu      b ON b.bu_key      = f.bu_key
    JOIN dim_payment p ON p.payment_key = f.payment_key
    GROUP BY b.bu, p.payment_type
)
SELECT bu, payment_type, actual_revenue,
       ROUND(100.0 * actual_revenue / SUM(actual_revenue) OVER (PARTITION BY bu), 2) AS share_of_bu_revenue_pct
FROM mix
ORDER BY bu, actual_revenue DESC;

-- Q4. Data-quality check: orphan fact rows and duplicate rows at the billing grain.
SELECT 'billing rows with an unknown department' AS check_name, COUNT(*) AS rows_found
FROM fact_billing f LEFT JOIN dim_medical_department d ON d.medical_department_key = f.medical_department_key
WHERE d.medical_department_key IS NULL
UNION ALL
SELECT 'billing rows with an unknown business unit', COUNT(*)
FROM fact_billing f LEFT JOIN dim_bu b ON b.bu_key = f.bu_key WHERE b.bu_key IS NULL
UNION ALL
SELECT 'billing rows with an unknown payment type', COUNT(*)
FROM fact_billing f LEFT JOIN dim_payment p ON p.payment_key = f.payment_key WHERE p.payment_key IS NULL
UNION ALL
SELECT 'billing rows whose date is missing from dim_date', COUNT(*)
FROM fact_billing f LEFT JOIN dim_date d ON d."Date" = f.date WHERE d."Date" IS NULL
UNION ALL
SELECT 'duplicate rows at the billing grain', COUNT(*)
FROM (SELECT bu_key, country_key, medical_department_key, date, payment_key
      FROM fact_billing
      GROUP BY bu_key, country_key, medical_department_key, date, payment_key
      HAVING COUNT(*) > 1)
UNION ALL
SELECT 'billing rows with zero or negative target revenue', COUNT(*)
FROM fact_billing WHERE target_revenue <= 0;

-- Q5. Funnel by business unit and month: marketing, CRM and billing volumes, with the drop-off at each stage.
WITH billing AS (
    SELECT bu_key, date, SUM(actual_volume) AS billing_volume
    FROM fact_billing GROUP BY bu_key, date
)
SELECT b.bu,
       m.date,
       m.actual_volume AS marketing_volume,
       c.actual_volume AS crm_volume,
       bl.billing_volume,
       ROUND(100.0 * c.actual_volume / NULLIF(m.actual_volume, 0), 1) AS marketing_to_crm_pct,
       ROUND(100.0 * bl.billing_volume / NULLIF(c.actual_volume, 0), 1) AS crm_to_billing_pct
FROM fact_marketing m
JOIN fact_medical_crm c ON c.bu_key = m.bu_key AND c.date = m.date
JOIN billing        bl ON bl.bu_key = m.bu_key AND bl.date = m.date
JOIN dim_bu          b ON b.bu_key = m.bu_key
ORDER BY b.bu, m.date;

-- Q6. The inverse view: where the biggest revenue shortfalls sit.
SELECT b.bu,
       d.medical_department_name,
       p.payment_type,
       SUM(f.actual_revenue) AS actual_revenue,
       SUM(f.target_revenue) AS target_revenue,
       SUM(f.actual_revenue) - SUM(f.target_revenue) AS shortfall
FROM fact_billing f
JOIN dim_bu                 b ON b.bu_key                 = f.bu_key
JOIN dim_medical_department d ON d.medical_department_key = f.medical_department_key
JOIN dim_payment            p ON p.payment_key            = f.payment_key
GROUP BY b.bu, d.medical_department_name, p.payment_type
HAVING SUM(f.actual_revenue) - SUM(f.target_revenue) < 0
ORDER BY shortfall
LIMIT 15;

-- Q7. Revenue per unit of volume: actual against target, by business unit.
SELECT b.bu,
       ROUND(SUM(f.actual_revenue) / NULLIF(SUM(f.actual_volume), 0), 2) AS actual_cpv,
       ROUND(SUM(f.target_revenue) / NULLIF(SUM(f.target_volume), 0), 2) AS target_cpv,
       ROUND(SUM(f.actual_revenue) / NULLIF(SUM(f.actual_volume), 0)
             - SUM(f.target_revenue) / NULLIF(SUM(f.target_volume), 0), 2) AS cpv_gap
FROM fact_billing f
JOIN dim_bu b ON b.bu_key = f.bu_key
GROUP BY b.bu
ORDER BY cpv_gap DESC;

-- Q8. Cash versus credit mix over time, per business unit.
SELECT b.bu,
       f.date,
       ROUND(SUM(CASE WHEN p.payment_type = 'Cash'   THEN f.actual_revenue ELSE 0 END), 0) AS cash_revenue,
       ROUND(SUM(CASE WHEN p.payment_type = 'Credit' THEN f.actual_revenue ELSE 0 END), 0) AS credit_revenue,
       ROUND(100.0 * SUM(CASE WHEN p.payment_type = 'Credit' THEN f.actual_revenue ELSE 0 END)
             / NULLIF(SUM(f.actual_revenue), 0), 1) AS credit_share_pct
FROM fact_billing f
JOIN dim_bu      b ON b.bu_key      = f.bu_key
JOIN dim_payment p ON p.payment_key = f.payment_key
GROUP BY b.bu, f.date
ORDER BY b.bu, f.date;

-- Q9. Departments by actual revenue, with their realization rate and share of the book.
WITH dept AS (
    SELECT d.medical_department_name,
           SUM(f.actual_revenue) AS actual_revenue,
           SUM(f.target_revenue) AS target_revenue
    FROM fact_billing f
    JOIN dim_medical_department d ON d.medical_department_key = f.medical_department_key
    GROUP BY d.medical_department_name
)
SELECT medical_department_name, actual_revenue, target_revenue,
       ROUND(100.0 * actual_revenue / NULLIF(target_revenue, 0), 1) AS realization_rate_pct,
       ROUND(100.0 * actual_revenue / (SELECT SUM(actual_revenue) FROM dept), 1) AS share_of_total_revenue_pct
FROM dept
ORDER BY actual_revenue DESC;

-- Q10. Marketing efficiency: revenue per patient against target, by business unit and month.
SELECT b.bu, m.date,
       ROUND(m.actual_rpp, 2) AS actual_revenue_per_patient,
       ROUND(m.target_rpp, 2) AS target_revenue_per_patient,
       ROUND(m.actual_rpp - m.target_rpp, 2) AS gap,
       ROUND(m.actual_volume, 0) AS actual_volume
FROM fact_marketing m
JOIN dim_bu b ON b.bu_key = m.bu_key
ORDER BY b.bu, m.date;

-- Q11. CRM conversion: cost per visit against the baseline, by business unit and month.
SELECT b.bu, c.date,
       ROUND(c.actual_cpv, 2) AS actual_cost_per_visit,
       ROUND(c.baseline_cpv, 2) AS baseline_cost_per_visit,
       ROUND(c.target_cpv, 2) AS target_cost_per_visit,
       ROUND(100.0 * c.actual_cpv / NULLIF(c.baseline_cpv, 0) - 100.0, 1) AS change_vs_baseline_pct
FROM fact_medical_crm c
JOIN dim_bu b ON b.bu_key = c.bu_key
ORDER BY b.bu, c.date;

-- Q12. Month-over-month growth in actual revenue per business unit.
WITH monthly AS (
    SELECT b.bu, f.date, SUM(f.actual_revenue) AS actual_revenue
    FROM fact_billing f
    JOIN dim_bu b ON b.bu_key = f.bu_key
    GROUP BY b.bu, f.date
)
SELECT bu, date, actual_revenue,
       ROUND(actual_revenue - LAG(actual_revenue) OVER (PARTITION BY bu ORDER BY date), 0) AS change_amount,
       ROUND(100.0 * (actual_revenue - LAG(actual_revenue) OVER (PARTITION BY bu ORDER BY date))
             / NULLIF(LAG(actual_revenue) OVER (PARTITION BY bu ORDER BY date), 0), 1) AS change_pct
FROM monthly
ORDER BY bu, date;

-- Q13. Country split of revenue, with each country's share of its business unit.
SELECT b.bu, c.country_name,
       ROUND(SUM(f.actual_revenue), 0) AS actual_revenue,
       ROUND(100.0 * SUM(f.actual_revenue) / SUM(SUM(f.actual_revenue)) OVER (PARTITION BY b.bu), 1) AS share_of_bu_pct
FROM fact_billing f
JOIN dim_bu      b ON b.bu_key      = f.bu_key
JOIN dim_country c ON c.country_key = f.country_key
GROUP BY b.bu, c.country_name
ORDER BY b.bu, actual_revenue DESC;
