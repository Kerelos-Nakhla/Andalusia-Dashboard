# 🏥 Andalusia Healthcare Performance & Financial Intelligence Dashboard

<p align="center">
  <b>Executive Healthcare Analytics, Clinical Throughput & Multi-Hospital Budget Variance Tracking in Power BI</b>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Power_BI-F2C811?style=for-the-badge&logo=powerbi&logoColor=black" alt="Power BI" />
  <img src="https://img.shields.io/badge/DAX-Healthcare_Intelligence-0078D4?style=for-the-badge" alt="DAX" />
  <img src="https://img.shields.io/badge/Domain-Hospital_Operations-107C41?style=for-the-badge" alt="Healthcare" />
  <img src="https://img.shields.io/badge/Budget_Tracking-Variance_Analysis-D83B01?style=for-the-badge" alt="Variance Analysis" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=for-the-badge" alt="License" />
</p>

---

## What this answers

- Whether each business unit and clinical department hit its volume and revenue targets across March, April and May 2025.
- How payer mix shapes the money: 85.20% credit and insurance against 14.80% self-pay, across $575.2M in realized revenue.
- How marketing leads and CRM activity convert into patient volume and revenue, and which drivers move revenue per patient.

## Data

> **Data:** the dataset in this repository is a training dataset, not real Andalusia Hospitals Group data. The figures in this README and in the report are illustrative and do not represent actual Andalusia Hospitals Group financial or operational performance. This project is not affiliated with, endorsed by, or sponsored by Andalusia Hospitals Group.

### 🏗️ Data Architecture & Star Schema

The analytics architecture integrates clinical throughput, billing, marketing, and CRM dimensions into a star schema:

```
                  ┌──────────────────────┐
                  │       dim_date       │
                  └──────────┬───────────┘
                             │
       ┌─────────────────────┼─────────────────────┐
       ▼                     ▼                     ▼
┌──────────────┐      ┌──────────────┐      ┌──────────────┐
│    dim_bu    │      │ fact_billing │      │ dim_country  │
└──────┬───────┘      └──────┬───────┘      └──────┬───────┘
       │                     │                     │
       └─────────────────────┼─────────────────────┘
                             │
       ┌─────────────────────┼─────────────────────┐
       ▼                     ▼                     ▼
┌──────────────┐      ┌──────────────┐      ┌──────────────┐
│ dim_medical_ │      │ fact_market- │      │ dim_payment  │
│  department  │      │     ing      │      │              │
└──────────────┘      └──────────────┘      └──────────────┘
```

- **Fact Tables:**
  - `fact_billing` (146 records, 17 fields): Clinical volume, consultation value, revenue actuals, targets, historicals, and baselines across all clinical partitions.
  - `fact_marketing` (9 records, 11 fields): Digital marketing acquisition channel metrics, actual/target revenue, volume, and RPP.
  - `fact_medical_crm` (9 records, 11 fields): CRM lead tracking, appointment throughput, actual/target revenue, volume, and CPV.
- **Dimension Tables:**
  - `dim_bu` (3 records): Hospital business units (`AMH`, `ASH`, `HJH`).
  - `dim_country` (2 records): Country markets (`Egypt`, `KSA`).
  - `dim_medical_department` (10 records): Specialty departments (Cath LAB, ER, Inpatient, Outpatient, ICU, CCU, NICU, PICU, Open Heart, Pharmacy).
  - `dim_payment` (2 records): Settlement types (`Cash`, `Credit`).
  - `dim_date` (3 records): Monthly calendar dates and temporal attributes.
- **Disconnected Matrix Tables:**
  - `Metrics`: Calculated table providing 18 metric/group combinations for dynamic matrix evaluation.
  - `Matrix`: Visual category helper table for tabular matrix layouts.

### ⚙️ ETL & Power Query Data Pipeline

1. **Extraction & Standardization:**
   - Multi-source Excel workbooks (`fact_billing.xlsx`, `dim_*.xlsx`) normalized in Power Query (M).
   - Date keys cast into standard integer surrogate keys (`YYYYMMDD`).
2. **Schema Cleansing & Typing:**
   - Currency fields typed as `Fixed Decimal Number` / `Currency` to prevent floating-point calculation drift.
   - Clinical volume measures typed as `Whole Number` (Integer).
   - Zero-division guardrails applied across all ratio calculations via DAX `DIVIDE()`.
3. **Disconnected Modeling:**
   - Custom DAX table `DATATABLE()` generation for matrix row-swapping without Cartesian product degradation.

## Getting Started

1. Open `Andalusia.pbix` in Power BI Desktop. The report was built with a recent Power BI Desktop version.
2. The source workbooks are the `.xlsx` files in `Data/`. If Power BI asks for the source location, point it at that folder and refresh the model.
3. `Dashboard Previews/` holds a screenshot of every report page, so the report can be followed without opening the file.

What is in the repository: the `.pbix` report, the `Data/` workbooks (one table per file), the `Dashboard Previews/` screenshots, the `Assets/` images used in the report, and `sql/` with the SQL practice questions.

### 📁 Repository Structure

```
Andalusia-Dashboard/
│
├── Andalusia.pbix                      # Production Power BI Report & Semantic Model
│
├── Dashboard Previews/                 # High-resolution report screenshots
│   ├── Landing Page.png                # Dashboard landing page
│   ├── 1- Overview Page.png            # Executive report view (dark mode)
│   ├── 2- Overview Page.png            # Executive report view (light mode)
│   └── Model.png                       # Galaxy schema diagram
│
├── Data/                               # Source dataset workbooks
│   ├── dim_bu.xlsx                     # Hospital business units dimension
│   ├── dim_country.xlsx                # Country dimension (Egypt, KSA)
│   ├── dim_date.xlsx                   # Fiscal calendar & date dimension
│   ├── dim_medical_department.xlsx     # 10 clinical medical departments
│   ├── dim_payment.xlsx                # Payment channels (Cash, Credit)
│   ├── fact_billing.xlsx               # Core hospital billing transactions
│   ├── fact_marketing.xlsx             # Digital marketing acquisition metrics
│   └── fact_medical_crm.xlsx           # Patient CRM conversion metrics
│
├── LICENSE                             # MIT License
└── README.md                           # Enterprise documentation & data analysis
```

### 🛠️ Tools & Technologies

- **Business Intelligence:** Microsoft Power BI Desktop (May 2024+ release)
- **Calculation Engine:** DAX (Data Analysis Expressions) with dynamic disconnected matrix switching
- **Data Modeling:** Dimensional Star Schema modeling & surrogate key mapping
- **Data Engineering:** Power Query (M Language) for ETL extraction and typing
- **Analytics Domain:** Healthcare Financial Management, Hospital Capacity Planning & Clinical Variance Tracking

## Dashboard Preview

### 🖼️ Dashboard Visual Tour & Storytelling

#### 1. Landing Page
The landing page introduces the Andalusia healthcare analytics experience and its navigation:

<p align="center">
  <img src="./Dashboard%20Previews/Landing%20Page.png" alt="Andalusia Healthcare Performance — Landing Page" width="95%">
</p>

#### 2. Overview Page — Executive Healthcare Dashboard
Displays the high-level KPI card array, multi-level slicers (Country, Business Unit, Department, Payment Method, Month), and dynamic matrix table reporting financial realization against targets. The page is built in a dark and a light theme:

<p align="center">
  <b>Dark mode</b><br>
  <img src="./Dashboard%20Previews/1-%20Overview%20Page.png" alt="Andalusia Healthcare Performance — Overview Page (dark mode)" width="95%">
</p>

<p align="center">
  <b>Light mode</b><br>
  <img src="./Dashboard%20Previews/2-%20Overview%20Page.png" alt="Andalusia Healthcare Performance — Overview Page (light mode)" width="95%">
</p>

## Analysis

#### 📐 Galaxy Schema Representation
<p align="center">
  <img src="./Dashboard%20Previews/Model.png" alt="Andalusia Healthcare Performance — Power BI Data Model" width="95%">
</p>

### 📌 Executive Overview

The **Andalusia Healthcare Performance & Financial Intelligence System** is an enterprise-grade hospital analytics suite built in Power BI for **Andalusia Hospitals Group**. Designed for hospital C-suite executives, medical directors, and financial controllers, the dashboard monitors operational throughput, consultation volume (C/V), payer mix, marketing lead conversion, and target revenue realization across specialized medical facilities in **Egypt** and the **Kingdom of Saudi Arabia (KSA)**.

Operating across 3 premier hospital business units (**AMH**, **ASH**, and **HJH**) and 10 clinical specialties, this system reconciles clinical activity against baseline models and budgeted targets across **March, April, and May 2025**, tracking **$575.2M in realized revenue** across **174,824 patient encounters**.

```
┌────────────────────────────────────────────────────────────────────────────────────────┐
│                               ANDALUSIA HEALTHCARE GROUP                               │
│              Enterprise Hospital Performance & Clinical Revenue Intelligence           │
└───────────────────────────────────┬────────────────────────────────────────────────────┘
                                    │
           ┌────────────────────────┼────────────────────────┐
           ▼                        ▼                        ▼
┌──────────────────────┐ ┌──────────────────────┐ ┌──────────────────────┐
│  Clinical Operations │ │  Financial Payer Mix │ │   Acquisition Funnel │
│  • 174,824 Patients  │ │  • 85.20% Credit/Ins │ │  • Digital Marketing│
│  • 10 Departments    │ │  • 14.80% Self-Pay   │ │  • Medical CRM Leads │
│  • 71.76% Vol Target │ │  • $4.26M Total C/V  │ │  • RPP & CPV Drivers │
└──────────────────────┘ └──────────────────────┘ └──────────────────────┘
```

### 📊 Executive Scorecard & Key Performance Indicators (KPIs)

The following financial and operational metrics are computed across the full enterprise dataset (March – May 2025):

| Metric Category | Actual Realized | Budgeted Target | Target Gap (Variance) | Historical Prior | Baseline Benchmark | Achievement % | Growth % (vs Prior) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Gross Revenue** | **$575,194,957.95** | $724,887,777.62 | -$149,692,819.67 | $463,678,886.83 | $706,296,549.89 | **79.35%** | **+24.05%** |
| **Patient Volume (Encounters)** | **174,824** | 243,620 | -68,796 | 179,716 | 241,954 | **71.76%** | **-2.72%** |
| **Cumulative C/V (Consultation Value)** | **$4,257,454.92** | $4,964,632.18 | -$707,177.26 | $3,484,116.26 | $4,549,808.79 | **85.76%** | **+22.20%** |
| **Digital Marketing Revenue** | **$72,615,837.94** | $150,682,942.26 | -$78,067,104.32 | — | $83,487,241.15 | **48.19%** | **-13.02%** |
| **Medical CRM Revenue** | **$74,950,599.78** | $101,984,185.44 | -$27,033,585.66 | — | — | **73.49%** | — |

### 🏥 Business Unit & Regional Performance

The healthcare group operates across two geographic territories: **Egypt** (comprising **AMH** and **ASH**) and **KSA** (comprising **HJH** - Hai Al Jamea Hospital, Jeddah):

| Hospital Business Unit | Country | Actual Revenue | Budget Target | Revenue Gap | Rev Ach % | Rev Growth % | Actual Volume | Target Volume | Vol Ach % |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **AMH** (Andalusia Maadi Hospital) | Egypt | **$235,449,127.97** | $298,623,669.59 | -$63,174,541.62 | **78.84%** | **+30.76%** | 78,491 | 107,603 | 72.94% |
| **ASH** (Andalusia Smouha Hospital) | Egypt | **$187,902,589.95** | $259,248,111.65 | -$71,345,521.70 | **72.48%** | **+8.82%** | 47,329 | 70,914 | 66.74% |
| **HJH** (Hai Al Jamea Hospital) | KSA | **$151,843,240.03** | $167,015,996.38 | -$15,172,756.35 | **90.92%** | **+36.86%** | 49,004 | 65,103 | 75.27% |
| **Total Portfolio** | **Multi-Country** | **$575,194,957.95** | **$724,887,777.62** | **-$149,692,819.67** | **79.35%** | **+24.05%** | **174,824** | **243,620** | **71.76%** |

#### 🌍 Geographic Regional Comparison
- **Egypt Territory (AMH + ASH):** **$423,351,717.92** (73.60% portfolio revenue share) | Target: $557.87M | Achievement: **75.89%** | Volume: 125,820 patients.
- **KSA Territory (HJH):** **$151,843,240.03** (26.40% portfolio revenue share) | Target: $167.02M | Achievement: **90.92%** | Volume: 49,004 patients.

### 🩺 Comprehensive Clinical Department Analysis

Analysis of all 10 specialized medical departments and service centers across the hospital network, ranked by total realized revenue:

| Medical Department | Actual Revenue | Rev Share % | Budget Target | Achievement % | YoY Growth % | Actual Volume | Volume Ach % | Strategic Clinical Profile |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **Inpatient** | **$150,911,680.94** | 26.24% | $191,717,345.62 | **78.72%** | +27.43% | 7,107 | 73.09% | Core admissions & surgical bed occupancy |
| **Outpatient** | **$144,245,924.42** | 25.08% | $191,826,663.33 | **75.20%** | +21.07% | 145,030 | 70.55% | Primary clinical throughput & consultation gate |
| **ICU (Intensive Care)** | **$115,071,603.33** | 20.01% | $145,765,994.01 | **78.94%** | +19.06% | 1,285 | 70.99% | High-acuity critical care & life support |
| **ER (Emergency Room)** | **$74,179,685.25** | 12.90% | $94,885,464.00 | **78.18%** | +40.96% | 17,604 | 70.99% | Urgent medical intervention & triage conversion |
| **Cath LAB** | **$26,329,587.41** | 4.58% | $34,531,834.84 | **76.25%** | +5.50% | 593 | 88.77% | Interventional cardiology & angiograms |
| **External - Pharmacy Sales** | **$25,309,128.96** | 4.40% | $36,379,458.96 | **69.57%** | +30.82% | 1,602 | N/A | Commercial outpatient & retail dispensary |
| **NICU (Neonatal ICU)** | **$11,928,192.53** | 2.07% | $4,839,781.80 | **246.46%** | +73.81% | 505 | 480.95% | Specialized newborn critical intensive care |
| **CCU (Coronary Care)** | **$11,144,606.65** | 1.94% | $14,116,273.91 | **78.95%** | +13.80% | 404 | 63.22% | Post-operative cardiac monitoring |
| **PICU (Pediatric ICU)** | **$8,581,884.99** | 1.49% | $6,689,243.69 | **128.29%** | -14.29% | 398 | 173.04% | Pediatric critical care & inpatient monitoring |
| **Open Heart Surgery** | **$7,492,663.47** | 1.30% | $4,135,717.46 | **181.17%** | +27.82% | 296 | 477.42% | Major cardiothoracic surgical procedures |

### 💳 Payer Mix & Financial Risk Analysis

Healthcare revenue is segmented into two core settlement channels: **Credit (Health Insurance / Corporate)** and **Cash (Direct Self-Pay)**:

| Payment Method | Actual Revenue | Rev Share % | Budget Target | Rev Ach % | Patient Volume | Vol Share % | Avg Revenue / Patient |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Credit / Corporate Insurance** | **$490,067,642.30** | **85.20%** | $618,385,666.32 | 79.25% | 144,901 | 82.88% | $3,382.09 |
| **Cash / Direct Self-Pay** | **$85,127,315.65** | **14.80%** | $106,502,111.30 | 79.93% | 29,923 | 17.12% | $2,844.88 |

```
Payer Mix Distribution:
Credit / Insurance : [████████████████████████████████████████] 85.20% ($490.1M)
Cash / Direct      : [███████] 14.80% ($85.1M)
```

### 📅 Monthly Performance & Realization Trend

Performance progression across the 3 analyzed months of 2025:

| Period | Actual Revenue | Target Revenue | Target Gap | Rev Ach % | YoY Growth % | Actual Volume | Volume Ach % |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **March 2025** | $211,534,855.14 | $239,941,604.73 | -$28,406,749.59 | 88.16% | +37.85% | 65,378 | 80.59% |
| **April 2025** | **$242,184,435.39** | $246,681,004.22 | **-$4,496,568.83** | **98.18%** | **+69.08%** | **79,842** | **97.68%** |
| **May 2025** | $121,475,667.43 | $238,265,168.67 | -$116,789,501.24 | 50.98% | -27.26% | 29,604 | 36.66% |

### 📢 Patient Acquisition & CRM Conversion Funnel

The data model correlates financial billing with digital marketing spend and clinical CRM lead pipelines:

#### 1. Digital Marketing Performance (`fact_marketing`)
- **Realized Marketing Revenue:** **$72,615,837.94** (vs **$150.68M Target**, **48.19% Ach %**)
- **Marketing Patient Volume:** **54,295** (vs **110,952 Target**, **48.94% Ach %**)
- **Realized Revenue Per Patient (RPP):** **$12,513.53** (vs **$12,776.73 Target**, **97.94% Ach %**)
- **Growth vs Baseline:** **-13.02%** revenue contraction against the $83.49M baseline benchmark.

#### 2. Medical CRM Performance (`fact_medical_crm`)
- **Realized CRM Revenue:** **$74,950,599.78** (vs **$101.98M Target**, **73.49% Ach %**)
- **CRM Inpatient / Clinic Volume:** **39,604** (vs **57,635 Target**, **68.72% Ach %**)
- **Realized Cost Per Visit (CPV):** **$20,077.46** (vs **$17,839.06 Target**, **112.55% Ach %**)

### 💡 Key Strategic Insights & Discoveries

1. **The $149.7M Target Gap Bottleneck:**
   - Realized revenue of **$575.2M achieved 79.35%** of the allocated $724.9M target.
   - Crucially, patient encounter volume (**174,824 vs 243,620, 71.76% Ach**) accounted for the vast majority of the shortfall. Consultation value per visit remained robust (**85.76% of target** and **+22.20% growth**), indicating that **patient throughput and clinical scheduling bottlenecks**—not clinical underpricing—drove the variance.

2. **KSA (HJH) Operational Excellence vs Egypt Scaling:**
   - **HJH (Jeddah, KSA)** outperformed all units with **90.92% target achievement** and **+36.86% growth**, leaving a narrow deficit of just -$15.2M.
   - **AMH (Maadi, Egypt)** contributed the highest absolute volume ($235.4M, 78.84% Ach, +30.76% growth).
   - **ASH (Smouha, Egypt)** experienced the steepest operational lag at **72.48% revenue achievement** and only **+8.82% growth**, pointing to local capacity underutilization in Alexandria.

3. **Critical Care & Surgical Super-Performers:**
   - **NICU (Neonatal ICU)** shattered targets, achieving **246.46% of budget** ($11.93M vs $4.84M target, +73.81% growth).
   - **Open Heart Surgery** achieved **181.17% of budget** ($7.49M vs $4.14M target, +27.82% growth).
   - **PICU** achieved **128.29% of budget** ($8.58M).
   - Together, these specialized surgical and intensive care units offset outpatient clinic volume deficits.

4. **April Operational Peak:**
   - **April 2025** recorded an outstanding **98.18% budget achievement** ($242.2M realized vs $246.7M target) and **+69.08% YoY growth**, demonstrating optimal facility occupancy before May seasonal variations.

5. **Heavy Institutional Payer Reliance (85.20% Credit):**
   - With **85.20% of revenue coming through corporate and private health insurers**, cash flow stability heavily depends on medical claim approval velocity, denial management, and insurer reimbursement cycles.

### 📐 Core DAX Measures & Formulas Reference

All business logic is implemented via modular DAX measure groups in the Power BI Semantic Model:

#### 1. Financial & Clinical Billing Measures (`Dax Billing`)

```dax
// --- Base Aggregations ---
Revenue Actual = SUM('fact_billing'[Actual Revenue])

Revenue Target = SUM('fact_billing'[Target Revenue])

Revenue Historical = SUM('fact_billing'[Historical Revenue])

Revenue Baseline = SUM('fact_billing'[Baseline Revenue])

Volume Actual = SUM('fact_billing'[Actual Volume])

Volume Target = SUM('fact_billing'[Target Volume])

Volume Historical = SUM('fact_billing'[Historical Volume])

Volume Baseline = SUM('fact_billing'[Baseline Volume])

CPV Actual = SUM('fact_billing'[Actual C/V])

CPV Target = SUM('fact_billing'[Target C/V])

CPV Historical = SUM('fact_billing'[Historical C/V])

CPV Baseline = SUM('fact_billing'[Baseline C/V])

// --- Variance & Achievement Rates ---
Revenue Ach % = 
DIVIDE(
    [Revenue Actual],
    [Revenue Target]
)

Revenue G % = 
DIVIDE(
    [Revenue Actual] - [Revenue Historical],
    [Revenue Historical]
)

Volume Ach % = 
DIVIDE(
    [Volume Actual],
    [Volume Target]
)

Volume G % = 
DIVIDE(
    [Volume Actual] - [Volume Historical],
    [Volume Historical]
)

CPV Ach % = 
DIVIDE(
    [CPV Actual],
    [CPV Target]
)

CPV G % = 
DIVIDE(
    [CPV Actual] - [CPV Historical],
    [CPV Historical]
)
```

#### 2. Dynamic Matrix Switcher (`Metrics`)

A disconnected calculated table (`Metrics`) drives dynamic matrix visual pivoting across groups and calculation types:

```dax
Matrix Value = 
VAR _Group = SELECTEDVALUE(Metrics[Group])
VAR _Metric = SELECTEDVALUE(Metrics[Metric])

RETURN
SWITCH(
    TRUE(),

    _Group = "Revenue" && _Metric = "Baseline",   [Revenue Baseline],
    _Group = "Revenue" && _Metric = "Historical", [Revenue Historical],
    _Group = "Revenue" && _Metric = "Actual",     [Revenue Actual],
    _Group = "Revenue" && _Metric = "Target",     [Revenue Target],
    _Group = "Revenue" && _Metric = "Ach %",      [Revenue Ach %],
    _Group = "Revenue" && _Metric = "G %",        [Revenue G %],

    _Group = "Volume" && _Metric = "Baseline",    [Volume Baseline],
    _Group = "Volume" && _Metric = "Historical",  [Volume Historical],
    _Group = "Volume" && _Metric = "Actual",      [Volume Actual],
    _Group = "Volume" && _Metric = "Target",      [Volume Target],
    _Group = "Volume" && _Metric = "Ach %",       [Volume Ach %],
    _Group = "Volume" && _Metric = "G %",         [Volume G %],

    _Group = "CPV" && _Metric = "Baseline",       [CPV Baseline],
    _Group = "CPV" && _Metric = "Historical",     [CPV Historical],
    _Group = "CPV" && _Metric = "Actual",         [CPV Actual],
    _Group = "CPV" && _Metric = "Target",         [CPV Target],
    _Group = "CPV" && _Metric = "Ach %",          [CPV Ach %],
    _Group = "CPV" && _Metric = "G %",            [CPV G %]
)
```

#### 3. Digital Marketing Measures (`Dax Digital Marketing`)

```dax
Ach % Revenue DM = DIVIDE(SUM('fact_marketing'[Actual Revenue]), SUM('fact_marketing'[Target Revenue]))

Ach % Volume DM = DIVIDE(SUM('fact_marketing'[Actual Volume]), SUM('fact_marketing'[Target Volume]))

Ach % RPP DM = DIVIDE(SUM('fact_marketing'[Actual RPP]), SUM('fact_marketing'[Target RPP]))

G % Revenue DM = DIVIDE((SUM('fact_marketing'[Actual Revenue]) - SUM('fact_marketing'[Baseline Revenue])), SUM('fact_marketing'[Baseline Revenue]))

G % Volume DM = DIVIDE((SUM('fact_marketing'[Actual Volume]) - SUM('fact_marketing'[Baseline Volume])), SUM('fact_marketing'[Baseline Volume]))

G % RPP DM = DIVIDE((SUM('fact_marketing'[Actual RPP]) - SUM('fact_marketing'[Baseline RPP])), SUM('fact_marketing'[Baseline RPP]))
```

#### 4. Medical CRM Funnel Measures (`Dax Medica CRM`)

```dax
Ach % Revenue MCRM = DIVIDE(SUM('fact_medical_crm'[Actual Revenue]), SUM('fact_medical_crm'[Target Revenue]))

Ach % Volume MCRM = DIVIDE(SUM('fact_medical_crm'[Actual Volume]), SUM('fact_medical_crm'[Target Volume]))

Ach % CPV MCRM = DIVIDE(SUM('fact_medical_crm'[Actual CPV]), SUM('fact_medical_crm'[Target CPV]))

G % Revenue MCRM = DIVIDE((SUM('fact_medical_crm'[Actual Revenue]) - SUM('fact_medical_crm'[Baseline Revenue])), SUM('fact_medical_crm'[Baseline Revenue]))

G % Volume MCRM = DIVIDE((SUM('fact_medical_crm'[Actual Volume]) - SUM('fact_medical_crm'[Baseline Volume])), SUM('fact_medical_crm'[Baseline Volume]))

G % CPV MCRM = DIVIDE((SUM('fact_medical_crm'[Actual CPV]) - SUM('fact_medical_crm'[Baseline CPV])), SUM('fact_medical_crm'[Baseline CPV]))
```

## SQL

The SQL side of this project is being added. `sql/README.md` tracks the five questions below as a checklist and `sql/queries.sql` will hold the queries. Nothing has been written there yet, so no query results are published for these questions.

The schema is the set of workbooks in `Data/`, one table per file. Load them into any SQL engine (DuckDB, SQLite, SQL Server, PostgreSQL) to run the queries.

1. For each business unit, rank medical departments by revenue variance against target (`actual_revenue - target_revenue`) and return the top 3 per unit (`ROW_NUMBER` over `fact_billing` and `dim_medical_department`).
2. Monthly realization rate (actual revenue divided by target revenue) per business unit, with the change against the previous month (`LAG`) for March to May 2025.
3. Payer mix: each payment type's share of actual revenue per business unit, using a windowed total (`SUM ... OVER (PARTITION BY bu_key)`).
4. Data-quality check: `fact_billing` rows whose `medical_department_key`, `bu_key`, `payment_key` or `date` has no match in the dimensions, plus duplicate rows at the same grain (business unit, country, department, date, payment type).
5. Funnel by business unit: line up marketing, CRM and billing actual volumes for the same business unit and date, and compute the drop-off from one stage to the next (`fact_marketing`, `fact_medical_crm`, `fact_billing` joined on `bu_key` and `date`).

## Notes and limitations

- Every figure in this README is computed from the training dataset in `Data/`. Treat the numbers as an illustration of the analysis, not as a report on the real organisation.
- The screenshots in `Dashboard Previews/` are static. Interactivity (slicers, drill-through, tooltips) needs the `.pbix` file opened in Power BI Desktop.
- The SQL section is a plan, not a result. The five questions are listed so the queries can be reviewed as they are written.
- Bands, tiers and segments used in the report are fields defined in the dataset, not external industry benchmarks.

### 📜 License & Author

- **Author:** Kerelos Nakhla ([GitHub Profile](https://github.com/Kerelos-Nakhla) • [Portfolio](https://kerelos-nakhla.github.io/Portfolio/))
- **License:** Licensed under the [MIT License](LICENSE)

