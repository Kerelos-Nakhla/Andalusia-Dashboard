# SQL practice: Andalusia-Dashboard

Status: **written and executed.** 13 queries in [`queries.sql`](queries.sql), every one of them run against the workbooks in [`../Data/`](../Data).

## How to reproduce

```bash
python3 sql/run_queries.py      # loads the workbooks, applies schema.sql, runs every query
```

- **Dialect:** SQLite 3, using window functions and CTEs. The result tables below come from that run, not from estimates.
- **Schema:** [`schema.sql`](schema.sql), one `CREATE TABLE` per workbook, dates stored as ISO text so string comparison and `strftime` work.
- **Loader:** [`run_queries.py`](run_queries.py) reads every `.xlsx` in `../Data/`, creates the tables, inserts the rows, then executes each statement in `queries.sql` in order.
- The same statements run on PostgreSQL and DuckDB; only the quoted identifiers such as `"bank/cash"` need to stay quoted.

## Checklist

- [x] **Q1.** For each business unit, rank medical departments by revenue variance against target (`actual_revenue - target_revenue`) and return the top 3 per unit (`ROW_NUMBER` over `fact_billing` and `dim_medical_department`). — [query](queries.sql#L10) · [result](#q1)
- [x] **Q2.** Monthly realization rate (actual revenue divided by target revenue) per business unit, with the change against the previous month (`LAG`) for March to May 2025. — [query](queries.sql#L30) · [result](#q2)
- [x] **Q3.** Payer mix: each payment type's share of actual revenue per business unit, using a windowed total (`SUM ... OVER (PARTITION BY bu_key)`). — [query](queries.sql#L52) · [result](#q3)
- [x] **Q4.** Data-quality check: `fact_billing` rows whose `medical_department_key`, `bu_key`, `payment_key` or `date` has no match in the dimensions, plus duplicate rows at the same grain (business unit, country, department, date, payment type). — [query](queries.sql#L67) · [result](#q4)
- [x] **Q5.** Funnel by business unit: line up marketing, CRM and billing actual volumes for the same business unit and date, and compute the drop-off from one stage to the next (`fact_marketing`, `fact_medical_crm`, `fact_billing` joined on `bu_key` and `date`). — [query](queries.sql#L90) · [result](#q5)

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

## Results

<a id="q1"></a>
### Q1. For each business unit, the top 3 departments by revenue variance against target.

| bu | rank_in_bu | medical_department_name | actual_revenue | target_revenue | revenue_variance |
| --- | --- | --- | --- | --- | --- |
| AMH | 1 | NICU | 5,990,646.25 | 1,109,137.07 | 4,881,509.18 |
| AMH | 2 | PICU | 155,715.44 | 155,715.44 | 0.00 |
| AMH | 3 | External - Pharmacy Sales | 12,803,188.83 | 16,815,810.51 | -4,012,621.68 |
| ASH | 1 | PICU | 3,374,095.47 | 3,820,483.57 | -446,388.10 |
| ASH | 2 | Cath LAB | 10,827,842.95 | 16,137,470.21 | -5,309,627.26 |
| ASH | 3 | External - Pharmacy Sales | 12,192,314.04 | 19,198,808.64 | -7,006,494.60 |
| HJH | 1 | Open Heart | 7,492,663.47 | 4,135,717.46 | 3,356,946.00 |
| HJH | 2 | PICU | 5,052,074.09 | 2,713,044.68 | 2,339,029.41 |
| HJH | 3 | NICU | 5,937,546.28 | 3,730,644.73 | 2,206,901.55 |

<a id="q2"></a>
### Q2. Monthly realization rate (actual divided by target revenue) per business unit, March to May 2025.

| bu | date | actual_revenue | target_revenue | realization_rate_pct | change_vs_previous_month_pp |
| --- | --- | --- | --- | --- | --- |
| AMH | 2025-03-01 | 91,237,865.86 | 99,130,783.64 | 92.04 |  |
| AMH | 2025-04-01 | 103,192,650.70 | 102,456,673.59 | 100.72 | 8.68 |
| AMH | 2025-05-01 | 41,018,611.42 | 97,036,212.36 | 42.27 | -58.45 |
| ASH | 2025-03-01 | 72,455,582.62 | 86,480,346.12 | 83.78 |  |
| ASH | 2025-04-01 | 84,353,534.05 | 87,350,999.59 | 96.57 | 12.79 |
| ASH | 2025-05-01 | 31,093,473.29 | 85,416,765.94 | 36.40 | -60.17 |
| HJH | 2025-03-01 | 47,841,406.66 | 54,330,474.97 | 88.06 |  |
| HJH | 2025-04-01 | 54,638,250.64 | 56,873,331.04 | 96.07 | 8.01 |
| HJH | 2025-05-01 | 49,363,582.72 | 55,812,190.37 | 88.45 | -7.62 |

<a id="q3"></a>
### Q3. Payer mix: each payment type's share of a business unit's actual revenue.

| bu | payment_type | actual_revenue | share_of_bu_revenue_pct |
| --- | --- | --- | --- |
| AMH | Credit | 208,156,013.75 | 88.41 |
| AMH | Cash | 27,293,114.22 | 11.59 |
| ASH | Credit | 157,438,679.75 | 83.79 |
| ASH | Cash | 30,463,910.21 | 16.21 |
| HJH | Credit | 124,472,948.80 | 81.97 |
| HJH | Cash | 27,370,291.23 | 18.03 |

<a id="q4"></a>
### Q4. Data-quality check: orphan fact rows and duplicate rows at the billing grain.

| check_name | rows_found |
| --- | --- |
| billing rows with an unknown department | 0 |
| billing rows with an unknown business unit | 0 |
| billing rows with an unknown payment type | 0 |
| billing rows whose date is missing from dim_date | 0 |
| duplicate rows at the billing grain | 0 |
| billing rows with zero or negative target revenue | 0 |

<a id="q5"></a>
### Q5. Funnel by business unit and month: marketing, CRM and billing volumes, with the drop-off at each stage.

| bu | date | marketing_volume | crm_volume | billing_volume | marketing_to_crm_pct | crm_to_billing_pct |
| --- | --- | --- | --- | --- | --- | --- |
| AMH | 2025-03-01 | 7,647.00 | 5,393.00 | 29,452.00 | 70.50 | 546.10 |
| AMH | 2025-04-01 | 9,442.00 | 5,964.00 | 35,271.00 | 63.20 | 591.40 |
| AMH | 2025-05-01 | 3,531.00 | 1,278.00 | 13,768.00 | 36.20 | 1,077.30 |
| ASH | 2025-03-01 | 3,666.00 | 3,374.00 | 17,643.00 | 92.00 | 522.90 |
| ASH | 2025-04-01 | 4,409.00 | 4,003.00 | 21,397.00 | 90.80 | 534.50 |
| ASH | 2025-05-01 | 1,647.00 | 763.00 | 8,289.00 | 46.30 | 1,086.40 |
| HJH | 2025-03-01 | 9,135.00 | 7,473.00 | 18,283.00 | 81.80 | 244.70 |
| HJH | 2025-04-01 | 11,591.00 | 9,066.00 | 23,174.00 | 78.20 | 255.60 |
| HJH | 2025-05-01 | 3,227.00 | 2,290.00 | 7,547.00 | 71.00 | 329.60 |

<a id="q6"></a>
### Q6. The inverse view: where the biggest revenue shortfalls sit.

| bu | medical_department_name | payment_type | actual_revenue | target_revenue | shortfall |
| --- | --- | --- | --- | --- | --- |
| AMH | Outpatient | Credit | 76,143,267.69 | 98,959,831.58 | -22,816,563.89 |
| ASH | Inpatient | Credit | 42,521,390.46 | 59,462,408.79 | -16,941,018.33 |
| AMH | Inpatient | Credit | 49,568,735.07 | 66,472,146.93 | -16,903,411.86 |
| ASH | Outpatient | Credit | 30,424,137.85 | 42,189,556.15 | -11,765,418.30 |
| ASH | ICU | Credit | 42,169,859.94 | 53,698,815.34 | -11,528,955.40 |
| ASH | ER | Credit | 22,291,216.79 | 30,480,885.15 | -8,189,668.36 |
| AMH | ER | Credit | 32,879,308.51 | 40,033,868.00 | -7,154,559.49 |
| HJH | ICU | Credit | 34,785,169.17 | 41,704,851.30 | -6,919,682.13 |
| HJH | Outpatient | Credit | 20,017,651.55 | 25,836,557.40 | -5,818,905.85 |
| ASH | External - Pharmacy Sales | Credit | 10,497,943.49 | 16,256,042.36 | -5,758,098.87 |
| AMH | ICU | Credit | 22,897,017.36 | 28,431,505.32 | -5,534,487.96 |
| ASH | Inpatient | Cash | 5,228,869.72 | 9,646,752.81 | -4,417,883.09 |

_15 rows in total; first 12 shown. Run the query for the full result._

<a id="q7"></a>
### Q7. Revenue per unit of volume: actual against target, by business unit.

| bu | actual_cpv | target_cpv | cpv_gap |
| --- | --- | --- | --- |
| HJH | 3,098.59 | 2,565.41 | 533.18 |
| ASH | 3,970.14 | 3,655.81 | 314.33 |
| AMH | 2,999.70 | 2,775.24 | 224.46 |

<a id="q8"></a>
### Q8. Cash versus credit mix over time, per business unit.

| bu | date | cash_revenue | credit_revenue | credit_share_pct |
| --- | --- | --- | --- | --- |
| AMH | 2025-03-01 | 12,864,491.00 | 78,373,375.00 | 85.90 |
| AMH | 2025-04-01 | 10,612,685.00 | 92,579,966.00 | 89.70 |
| AMH | 2025-05-01 | 3,815,938.00 | 37,202,673.00 | 90.70 |
| ASH | 2025-03-01 | 10,057,905.00 | 62,397,677.00 | 86.10 |
| ASH | 2025-04-01 | 13,897,288.00 | 70,456,246.00 | 83.50 |
| ASH | 2025-05-01 | 6,508,717.00 | 24,584,756.00 | 79.10 |
| HJH | 2025-03-01 | 8,463,961.00 | 39,377,445.00 | 82.30 |
| HJH | 2025-04-01 | 7,112,957.00 | 47,525,294.00 | 87.00 |
| HJH | 2025-05-01 | 11,793,373.00 | 37,570,210.00 | 76.10 |

<a id="q9"></a>
### Q9. Departments by actual revenue, with their realization rate and share of the book.

| medical_department_name | actual_revenue | target_revenue | realization_rate_pct | share_of_total_revenue_pct |
| --- | --- | --- | --- | --- |
| Inpatient | 150,911,680.94 | 191,717,345.62 | 78.70 | 26.20 |
| Outpatient | 144,245,924.42 | 191,826,663.33 | 75.20 | 25.10 |
| ICU | 115,071,603.33 | 145,765,994.01 | 78.90 | 20.00 |
| ER | 74,179,685.25 | 94,885,464.00 | 78.20 | 12.90 |
| Cath LAB | 26,329,587.41 | 34,531,834.84 | 76.20 | 4.60 |
| External - Pharmacy Sales | 25,309,128.96 | 36,379,458.96 | 69.60 | 4.40 |
| NICU | 11,928,192.53 | 4,839,781.80 | 246.50 | 2.10 |
| CCU | 11,144,606.65 | 14,116,273.91 | 78.90 | 1.90 |
| PICU | 8,581,885.00 | 6,689,243.69 | 128.30 | 1.50 |
| Open Heart | 7,492,663.47 | 4,135,717.46 | 181.20 | 1.30 |

<a id="q10"></a>
### Q10. Marketing efficiency: revenue per patient against target, by business unit and month.

| bu | date | actual_revenue_per_patient | target_revenue_per_patient | gap | actual_volume |
| --- | --- | --- | --- | --- | --- |
| AMH | 2025-03-01 | 1,589.20 | 1,775.18 | -185.98 | 7,647.00 |
| AMH | 2025-04-01 | 1,608.14 | 1,735.25 | -127.11 | 9,442.00 |
| AMH | 2025-05-01 | 1,456.55 | 1,764.50 | -307.95 | 3,531.00 |
| ASH | 2025-03-01 | 1,192.99 | 1,780.09 | -587.10 | 3,666.00 |
| ASH | 2025-04-01 | 1,707.39 | 1,792.66 | -85.27 | 4,409.00 |
| ASH | 2025-05-01 | 1,376.28 | 1,867.21 | -490.93 | 1,647.00 |
| HJH | 2025-03-01 | 976.24 | 700.26 | 275.97 | 9,135.00 |
| HJH | 2025-04-01 | 1,032.77 | 684.07 | 348.70 | 11,591.00 |
| HJH | 2025-05-01 | 1,573.96 | 677.51 | 896.45 | 3,227.00 |

<a id="q11"></a>
### Q11. CRM conversion: cost per visit against the baseline, by business unit and month.

| bu | date | actual_cost_per_visit | baseline_cost_per_visit | target_cost_per_visit | change_vs_baseline_pct |
| --- | --- | --- | --- | --- | --- |
| AMH | 2025-03-01 | 2,805.71 | 2,602.93 | 2,805.71 | 7.80 |
| AMH | 2025-04-01 | 2,675.68 | 2,632.66 | 2,675.68 | 1.60 |
| AMH | 2025-05-01 | 3,348.28 | 2,602.93 | 2,602.93 | 28.60 |
| ASH | 2025-03-01 | 2,175.35 | 2,279.55 | 2,279.55 | -4.60 |
| ASH | 2025-04-01 | 3,107.53 | 2,262.95 | 2,607.30 | 37.30 |
| ASH | 2025-05-01 | 2,860.10 | 2,279.55 | 2,279.55 | 25.50 |
| HJH | 2025-03-01 | 818.45 | 831.56 | 831.56 | -1.60 |
| HJH | 2025-04-01 | 925.20 | 833.70 | 925.20 | 11.00 |
| HJH | 2025-05-01 | 1,361.16 | 831.56 | 831.56 | 63.70 |

<a id="q12"></a>
### Q12. Month-over-month growth in actual revenue per business unit.

| bu | date | actual_revenue | change_amount | change_pct |
| --- | --- | --- | --- | --- |
| AMH | 2025-03-01 | 91,237,865.86 |  |  |
| AMH | 2025-04-01 | 103,192,650.70 | 11,954,785.00 | 13.10 |
| AMH | 2025-05-01 | 41,018,611.42 | -62,174,039.00 | -60.30 |
| ASH | 2025-03-01 | 72,455,582.62 |  |  |
| ASH | 2025-04-01 | 84,353,534.05 | 11,897,951.00 | 16.40 |
| ASH | 2025-05-01 | 31,093,473.29 | -53,260,061.00 | -63.10 |
| HJH | 2025-03-01 | 47,841,406.66 |  |  |
| HJH | 2025-04-01 | 54,638,250.64 | 6,796,844.00 | 14.20 |
| HJH | 2025-05-01 | 49,363,582.72 | -5,274,668.00 | -9.70 |

<a id="q13"></a>
### Q13. Country split of revenue, with each country's share of its business unit.

| bu | country_name | actual_revenue | share_of_bu_pct |
| --- | --- | --- | --- |
| AMH | Egypt | 235,449,128.00 | 100.00 |
| ASH | Egypt | 187,902,590.00 | 100.00 |
| HJH | KSA | 151,843,240.00 | 100.00 |
