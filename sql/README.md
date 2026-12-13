# SQL practice: Andalusia-Dashboard

Status: **not written yet.** This folder holds the SQL side of the project: one query per question below, run against the same schema the Power BI report uses.

## Checklist

- [ ] **Q1.** For each business unit, rank medical departments by revenue variance against target (`actual_revenue - target_revenue`) and return the top 3 per unit (`ROW_NUMBER` over `fact_billing` and `dim_medical_department`).
- [ ] **Q2.** Monthly realization rate (actual revenue divided by target revenue) per business unit, with the change against the previous month (`LAG`) for March to May 2025.
- [ ] **Q3.** Payer mix: each payment type's share of actual revenue per business unit, using a windowed total (`SUM ... OVER (PARTITION BY bu_key)`).
- [ ] **Q4.** Data-quality check: `fact_billing` rows whose `medical_department_key`, `bu_key`, `payment_key` or `date` has no match in the dimensions, plus duplicate rows at the same grain (business unit, country, department, date, payment type).
- [ ] **Q5.** Funnel by business unit: line up marketing, CRM and billing actual volumes for the same business unit and date, and compute the drop-off from one stage to the next (`fact_marketing`, `fact_medical_crm`, `fact_billing` joined on `bu_key` and `date`).

## Where the schema lives

The tables are the workbooks in [`../Data/`](../Data), one table per file. Load them as-is into any SQL engine (DuckDB, SQLite, SQL Server, PostgreSQL) so the questions can be answered without reshaping anything.

| Table | Columns |
| :--- | :--- |
| `dim_bu` | `bu`, `bu_key` |
| `dim_country` | `country_name`, `country_key` |
| `dim_date` | `Date`, `date_key`, `year`, `month`, `month_name`, `quarter`, `day`, `day_name` |
| `dim_medical_department` | `medical_department_name`, `medical_department_key` |
| `dim_payment` | `payment_type`, `payment_key` |
| `fact_billing` | `baseline_volume`, `baseline_cpv`, `baseline_revenue`, `actual_revenue`, `actual_volume`, `actual_cpv`, `historical_volume`, `historical_cpv`, `historical_revenue`, `target_revenue`, `target_volume`, `target_cpv`, `bu_key`, `country_key`, `date`, `medical_department_key`, `payment_key` |
| `fact_marketing` | `baseline_revenue`, `actual_revenue`, `target_revenue`, `actual_volume`, `baseline_volume`, `baseline_rpp`, `actual_rpp`, `target_volume`, `target_rpp`, `bu_key`, `date` |
| `fact_medical_crm` | `baseline_revenue`, `actual_revenue`, `actual_volume`, `baseline_volume`, `actual_cpv`, `baseline_cpv`, `target_revenue`, `target_volume`, `target_cpv`, `bu_key`, `date` |

## Conventions for the queries

- One query per question, numbered to match this checklist.
- Each query starts with a comment naming the question and what the result should show.
- Join the fact tables to the dimensions on their `*_key` columns; do not hard-code dimension values.
- Include at least one query that checks data quality (a fact row with no matching dimension row), not only reporting queries.
