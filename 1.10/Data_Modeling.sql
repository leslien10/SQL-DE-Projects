SELECT 
    toi da thay doi,
    job_id,
    ben,
    bin,
    job_title_short,
    salary_year_avg,
    company_id_bin,
    ben
FROM
    job_postings_fact
LIMIT 10;

SELECT
    company_id,
    name
FROM
    company_dim
LIMIT 10;

SELECT table_name, column_name, data_type
FROM information_schema.columns
WHERE table_catalog = 'data_jobs';

DESCRIBE job_postings_fact;
