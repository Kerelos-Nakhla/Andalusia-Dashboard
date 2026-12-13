-- Andalusia-Dashboard: schema
-- One table per workbook in ../Data/. Column names follow the workbooks exactly;
-- dates are stored as ISO text (YYYY-MM-DD) so they compare and group as strings.
-- Dialect: SQLite (also valid on PostgreSQL/DuckDB with the quoted identifiers kept).

CREATE TABLE IF NOT EXISTS dim_bu (
    bu     TEXT,
    bu_key INTEGER PRIMARY KEY
);

CREATE TABLE IF NOT EXISTS dim_country (
    country_name TEXT,
    country_key  INTEGER PRIMARY KEY
);

CREATE TABLE IF NOT EXISTS dim_date (
    "Date"     TEXT PRIMARY KEY,
    date_key   INTEGER,
    year       INTEGER,
    month      INTEGER,
    month_name TEXT,
    quarter    INTEGER,
    day        INTEGER,
    day_name   TEXT
);

CREATE TABLE IF NOT EXISTS dim_medical_department (
    medical_department_name TEXT,
    medical_department_key  INTEGER PRIMARY KEY
);

CREATE TABLE IF NOT EXISTS dim_payment (
    payment_type TEXT,
    payment_key  INTEGER PRIMARY KEY
);

CREATE TABLE IF NOT EXISTS fact_billing (
    baseline_volume          REAL,
    baseline_cpv             REAL,
    baseline_revenue         REAL,
    actual_revenue           REAL,
    actual_volume            REAL,
    actual_cpv               REAL,
    historical_volume        REAL,
    historical_cpv           REAL,
    historical_revenue       REAL,
    target_revenue           REAL,
    target_volume            REAL,
    target_cpv               REAL,
    bu_key                   INTEGER REFERENCES dim_bu(bu_key),
    country_key              INTEGER REFERENCES dim_country(country_key),
    date                     TEXT    REFERENCES dim_date("Date"),
    medical_department_key   INTEGER REFERENCES dim_medical_department(medical_department_key),
    payment_key              INTEGER REFERENCES dim_payment(payment_key)
);

CREATE TABLE IF NOT EXISTS fact_marketing (
    baseline_revenue REAL,
    actual_revenue   REAL,
    target_revenue   REAL,
    actual_volume    REAL,
    baseline_volume  REAL,
    baseline_rpp     REAL,
    actual_rpp       REAL,
    target_volume    REAL,
    target_rpp       REAL,
    bu_key           INTEGER REFERENCES dim_bu(bu_key),
    date             TEXT    REFERENCES dim_date("Date")
);

CREATE TABLE IF NOT EXISTS fact_medical_crm (
    baseline_revenue REAL,
    actual_revenue   REAL,
    actual_volume    REAL,
    baseline_volume  REAL,
    actual_cpv       REAL,
    baseline_cpv     REAL,
    target_revenue   REAL,
    target_volume    REAL,
    target_cpv       REAL,
    bu_key           INTEGER REFERENCES dim_bu(bu_key),
    date             TEXT    REFERENCES dim_date("Date")
);
