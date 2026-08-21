-- Step 07: Company Mart
-- .read 07_create_company_mart.sql

DROP SCHEMA IF EXISTS company_mart CASCADE;

CREATE SCHEMA company_mart;

-- Create Table 1
CREATE TABLE company_mart.dim_date_month (
    month_start_date            DATE        PRIMARY KEY,
    year                        INTEGER,
    month                       INTEGER
);

SELECT '=== Loading Date Month Table ===' AS info; 
INSERT INTO company_mart.dim_date_month (
    month_start_date,
    year,
    month
)
SELECT DISTINCT
    DATE_TRUNC('month', job_posted_date) AS month_start_date,
    EXTRACT(YEAR FROM job_posted_date) AS year,
    EXTRACT(MONTH FROM job_posted_date) AS month
FROM job_postings_fact
ORDER BY month_start_date;

SELECT 'Date Month' AS table_names,
        COUNT(*) AS record_count 
FROM company_mart.dim_date_month;

SELECT '=== Date Month Table Sample ===' AS info;
SELECT * FROM company_mart.dim_date_month LIMIT 10;

-- Create Table 2
CREATE TABLE company_mart.dim_location (
    location_id                 INTEGER        PRIMARY KEY,
    job_country                 VARCHAR,
    job_location                VARCHAR
);

SELECT '=== Loading Dim Location Table ===' AS info; 
INSERT INTO company_mart.dim_location (
    location_id,
    job_country,
    job_location
)
WITH prep AS (
    SELECT DISTINCT
        job_country,
        job_location
    FROM job_postings_fact
) 
SELECT 
    ROW_NUMBER() OVER (ORDER BY job_location) AS location_id,
    job_country,
    MAX(job_location) AS job_location
FROM prep
GROUP BY job_country, job_location;

SELECT 'Dim Location' AS table_names,
        COUNT(*) AS record_count 
FROM company_mart.dim_location;

SELECT '=== Dim Location Table Sample ===' AS info;
SELECT * FROM company_mart.dim_location LIMIT 10;

-- Create Table 3
CREATE TABLE company_mart.dim_company (
    company_id                  INTEGER        PRIMARY KEY,
    company_name                VARCHAR
);

SELECT '=== Loading Dimension Company Table ===' AS info; 
INSERT INTO company_mart.dim_company (
    company_id,
    company_name
)
SELECT 
    company_id,
    name as company_name
FROM company_dim;

SELECT 'Dimension Company' AS table_names,
        COUNT(*) AS record_count 
FROM company_mart.dim_company;

SELECT '=== Dimension Company Table Sample ===' AS info;
SELECT * FROM company_mart.dim_company LIMIT 10;

-- Create Table 4
CREATE TABLE company_mart.bridge_company_location (
    company_id                 INTEGER,
    location_id                INTEGER,
    PRIMARY KEY (company_id, location_id),
    FOREIGN KEY (company_id) REFERENCES company_mart.dim_company(company_id),
    FOREIGN KEY (location_id) REFERENCES company_mart.dim_location(location_id)
);

INSERT INTO company_mart.bridge_company_location (
    company_id,
    location_id
)
SELECT DISTINCT
    jpf.company_id,
    dl.location_id
FROM
    job_postings_fact AS jpf
INNER JOIN 
    company_mart.dim_location as dl 
    ON dl.job_country = jpf.job_country AND dl.job_location = jpf.job_location
ORDER BY company_id;

SELECT 'Bridge Company Location' AS table_names,
        COUNT(*) AS record_count 
FROM company_mart.bridge_company_location;

SELECT '=== Bridge Company Location Table Sample ===' AS info;
SELECT * FROM company_mart.bridge_company_location LIMIT 10;

-- Create Table 5
CREATE TABLE company_mart.dim_job_title_short (
    job_title_short_id         INTEGER      PRIMARY KEY,
    job_title_short            VARCHAR
);

INSERT INTO company_mart.dim_job_title_short (
    job_title_short_id,
    job_title_short
)
SELECT
    ROW_NUMBER() OVER (ORDER BY job_title_short) AS job_title_short_id,
    job_title_short
FROM
    job_postings_fact
GROUP BY job_title_short;

SELECT 'Job Title Short' AS table_names,
        COUNT(*) AS record_count 
FROM company_mart.dim_job_title_short;

SELECT '=== Job Title Short Table Sample ===' AS info;
SELECT * FROM company_mart.dim_job_title_short;

-- Create Table 6
CREATE TABLE company_mart.dim_job_title (
    job_title_id         INTEGER      PRIMARY KEY,
    job_title            VARCHAR
);

INSERT INTO company_mart.dim_job_title (
    job_title_id,
    job_title
)
SELECT
    ROW_NUMBER() OVER (ORDER BY job_title) AS job_title_id,
    job_title
FROM
    job_postings_fact
GROUP BY job_title;

SELECT 'Job Title' AS table_names,
        COUNT(*) AS record_count 
FROM company_mart.dim_job_title;

SELECT '=== Job Title Table Sample ===' AS info;
SELECT * FROM company_mart.dim_job_title;

-- Create Table 7
CREATE TABLE company_mart.bridge_job_title (
    job_title_short_id                 INTEGER,
    job_title_id                       INTEGER,
    PRIMARY KEY (job_title_short_id, job_title_id),
    FOREIGN KEY (job_title_short_id) REFERENCES company_mart.dim_job_title_short(job_title_short_id),
    FOREIGN KEY (job_title_id) REFERENCES company_mart.dim_job_title(job_title_id)
);

INSERT INTO company_mart.bridge_job_title (
    job_title_short_id,
    job_title_id
)
SELECT DISTINCT
    jts.job_title_short_id,
    jt.job_title_id
FROM
    job_postings_fact AS jpf
INNER JOIN 
    company_mart.dim_job_title_short as jts
    ON jts.job_title_short = jpf.job_title_short
INNER JOIN
    company_mart.dim_job_title as jt
    ON jt.job_title = jpf.job_title;

SELECT 'Bridge Job Title' AS table_names,
        COUNT(*) AS record_count 
FROM company_mart.bridge_job_title;

SELECT '=== Bridge Job Title Table Sample ===' AS info;
SELECT * FROM company_mart.bridge_job_title
LIMIT 20;

-- Create Table 8
CREATE TABLE company_mart.fact_company_hiring_monthly (
    company_id                          INTEGER,
    job_title_short_id                  INTEGER,
    month_start_date                    DATE,
    job_country                         VARCHAR,
    postings_count                      INTEGER,
    median_salary_year                  DOUBLE,
    min_salary_year                     DOUBLE,
    max_salary_year                     DOUBLE,
    remote_share                        INTEGER,
    health_insurance_share              INTEGER,
    no_degree_mention_share             INTEGER,
    PRIMARY KEY (
        company_id, 
        job_title_short_id,
        month_start_date,
        job_country),
    FOREIGN KEY (company_id) REFERENCES company_mart.dim_company(company_id),
    FOREIGN KEY (job_title_short_id) REFERENCES company_mart.dim_job_title_short(job_title_short_id),
    FOREIGN KEY (month_start_date) REFERENCES company_mart.dim_date_month(month_start_date)
);

INSERT INTO company_mart.fact_company_hiring_monthly (
    company_id,
    job_title_short_id,
    month_start_date,
    job_country,
    postings_count,
    median_salary_year,
    min_salary_year,
    max_salary_year,
    remote_share,
    health_insurance_share,
    no_degree_mention_share
)
WITH preparation AS (
    SELECT
        jpf.company_id,
        jts.job_title_short_id,
        DATE_TRUNC('month', jpf.job_posted_date) AS month_start_date,
        jpf.job_country,
        salary_year_avg,
        CASE WHEN jpf.job_work_from_home = TRUE THEN 1 ELSE 0 END AS is_remote,
        CASE WHEN jpf.job_health_insurance = TRUE THEN 1 ELSE 0 END AS has_health_insurance,
        CASE WHEN jpf.job_no_degree_mention = TRUE THEN 1 ELSE 0 END AS no_dregree_mentioned
    FROM job_postings_fact AS jpf
    LEFT JOIN company_mart.dim_job_title_short AS jts
        ON jpf.job_title_short = jts.job_title_short
    WHERE 
        jpf.company_id IS NOT NULL
        AND jpf.job_title_short IS NOT NULL
        AND jpf.job_posted_date IS NOT NULL
        AND jpf.job_country IS NOT NULL
)
SELECT 
    preparation.company_id,
    preparation.job_title_short_id,
    preparation.month_start_date,
    preparation.job_country,
    COUNT(*) AS postings_count,
    MEDIAN(salary_year_avg) AS median_salary_year,
    MIN(salary_year_avg) AS min_salary_year,
    MAX(salary_year_avg) AS max_salary_year,
    SUM(is_remote) AS remote_share,
    SUM(has_health_insurance) AS health_insurance_share,
    SUM(no_dregree_mentioned) AS no_degree_mention_share
FROM
    preparation
GROUP BY 
    preparation.company_id,
    preparation.job_title_short_id,
    preparation.month_start_date,
    preparation.job_country
ORDER BY preparation.month_start_date;

SELECT 'Fact Title' AS table_names,
        COUNT(*) AS record_count 
FROM company_mart.fact_company_hiring_monthly;

SELECT '=== Fact Table Sample ===' AS info;
SELECT * FROM company_mart.fact_company_hiring_monthly
LIMIT 20;