SELECT 
    job_posted_date,
    job_country,
    job_posted_date::DATE AS date,
    job_posted_date::TIME AS time,
    job_posted_date::TIMESTAMP AS timestamp,
    job_posted_date::TIMESTAMPTZ AS timestamptz,
    YEAR(job_posted_date) AS year,
    MONTH(job_posted_date) AS month,
    DAY(job_posted_date) AS day
FROM job_postings_fact
WHERE job_country = 'India' OR job_country = 'United States'
ORDER BY RANDOM()
LIMIT 30;

SELECT
--    job_posted_date,
    EXTRACT(YEAR FROM job_posted_date) as year,
    EXTRACT(MONTH FROM job_posted_date) as month,
--    EXTRACT(DAY FROM job_posted_date) as day,
--    EXTRACT(DAYOFWEEK fROM job_posted_date),
    COUNT(job_id) AS job_count
FROM job_postings_fact
WHERE job_title_short = 'Data Engineer'
GROUP BY year, month
ORDER BY year,month;

SELECT
    DATE_TRUNC('month', job_posted_date) AS job_posted_month,
    COUNT(job_id) AS job_count
FROM job_postings_fact
WHERE 
    job_title_short = 'Data Engineer' AND
    DATE_TRUNC('year', job_posted_date) = '2024-01-01'
GROUP BY DATE_TRUNC('month', job_posted_date)
ORDER BY job_posted_month;

-- TIMEZONE
SELECT
    '2026-01-01 00:00:00+00'::TIMESTAMPTZ AT TIME ZONE 'Asia/Ho_Chi_Minh';

