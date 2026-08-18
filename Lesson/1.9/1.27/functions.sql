SELECT LENGTH('SQL');

SELECT LOWER('SQL');

SELECT UPPER('SQl');

SELECT LEFT('SQl', 2);

SELECT RIGHT('SQl', 2);

SELECT SUBSTRING('SQl', 2, 1);

SELECT CONCAT('SQl', '-', 'Functions');

SELECT 'SQl' || '-' || 'Functions';

SELECT TRIM(' SQL    ');

SELECT LTRIM(' SQL    ');

SELECT RTRIM(' SQL    ');

SELECT REPLACE('SQQQQQQL','Q','*');

SELECT
    salary_year_avg,
    salary_hour_avg,
    COALESCE(salary_year_avg, salary_hour_avg*2080)
FROM
    job_postings_fact
WHERE
    salary_hour_avg IS NOT NULL OR salary_year_avg IS NOT NULL
LIMIT 10;

-- FINAL EXAMPLE
SELECT 
    job_title_short,
    salary_year_avg,
    salary_hour_avg,
    COALESCE(salary_year_avg, salary_hour_avg*2080) as standardized_salary,
    CASE
        WHEN COALESCE(salary_year_avg, salary_hour_avg*2080) IS NULL THEN 'Missing'
        WHEN COALESCE(salary_year_avg, salary_hour_avg*2080) < 75_000 THEN 'Low'
        WHEN COALESCE(salary_year_avg, salary_hour_avg*2080) < 150_000 THEN 'Medium'
        ELSE 'High'
    END AS salary_avg_category
FROM job_postings_fact
ORDER BY standardized_salary DESC;