-- COUNT ROWS - AGGREGATION ONLY
SELECT
    COUNT(*)
FROM    
    job_postings_fact;

-- COUNT ROWS - WINDOW FUNCTION
SELECT
    job_id,
    COUNT(*) OVER ()
FROM
    job_postings_fact;

-- PARTITION BY - Find Hourly Salary
SELECT
    job_id,
    job_title_short,
    company_id,
    salary_hour_avg,
    AVG(salary_hour_avg) OVER (
        PARTITION BY job_title_short, company_id
    ) AS avg
FROM 
    job_postings_fact
WHERE 
    salary_hour_avg IS NOT NULL
ORDER BY RANDOM();

-- ORDER BY
SELECT
    job_id,
    job_title_short,
    salary_hour_avg,
    RANK() OVER (
        ORDER BY salary_hour_avg DESC
    ) AS salary_rank
FROM 
    job_postings_fact
WHERE 
    salary_hour_avg IS NOT NULL
ORDER BY 
    salary_hour_avg DESC;

-- PARTITION AND ORDER BY - Find Hourly Salary
SELECT
    job_posted_date,
    job_title_short,
    salary_hour_avg,
    AVG(salary_hour_avg) OVER (
        PARTITION BY job_title_short
        ORDER BY job_posted_date
    ) AS running_avg_by_title
FROM 
    job_postings_fact
WHERE 
    salary_hour_avg IS NOT NULL AND
    job_title_short = 'Data Analyst'
ORDER BY 
    job_title_short,
    job_posted_date;

-- RANK
WITH salary as (
SELECT
    job_id,
    job_title_short,
    salary_hour_avg,
    RANK() OVER (
        PARTITION BY job_title_short
        ORDER BY salary_hour_avg DESC
    ) AS salary_rank
FROM 
    job_postings_fact
WHERE 
    salary_hour_avg IS NOT NULL 
--    AND job_title_short in ('Data Analyst', 'Data Scientist', 'Data Engineer')
)
SELECT 
    job_postings_fact.job_title_short,
    job_postings_fact.job_title,
    name,
    salary.salary_hour_avg,
    salary.salary_rank
FROM salary
INNER JOIN job_postings_fact
ON job_postings_fact.job_id = salary.job_id
INNER JOIN company_dim 
ON job_postings_fact.company_id = company_dim.company_id
WHERE
    name LIKE '%Apple%'
ORDER BY 
    salary.salary_hour_avg DESC,
    job_postings_fact.job_title_short
LIMIT 200
;

SELECT 
    job_id,
    company_id,
    job_title,
    job_title_short,
    job_posted_date,
    salary_year_avg,
    LAG(salary_year_avg) OVER (
        PARTITION BY company_id
        ORDER BY job_posted_date
    ) AS previous_posting_salary,
    salary_year_avg - LAG(salary_year_avg) OVER (
            PARTITION BY company_id
            ORDER BY job_posted_date
        ) AS salary_change,
FROM 
    job_postings_fact
WHERE salary_year_avg IS NOT NULL
ORDER BY  company_id, job_posted_date
LIMIT 60;