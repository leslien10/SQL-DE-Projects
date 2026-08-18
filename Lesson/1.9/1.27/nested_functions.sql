SELECT [1, 2, 3];

SELECT list(['apple', 'banana', 'tomato']);

WITH skills AS (
    SELECT 'python' AS skill
    UNION ALL
    SELECT 'sql'
    UNION ALL
    SELECT 'r'
), skills_array AS (
    SELECT ARRAY_AGG(skill ORDER BY skill) AS skills
    FROM skills
)
SELECT
    skills[1] AS st_skills,
    skills[2] AS nd_skills,
    skills[3] AS rd_skills
FROM skills_array;

-- STRUCT
SELECT {skill: 'python', type: 'programming'} AS skill_struct;

WITH skill_struck AS (    
    SELECT
        STRUCT_PACK(
            skill := 'python',
            type := 'programming'
        ) AS s
)
SELECT
    s.skill,
    s.type
FROM skill_struck;


WITH skill_table AS (
    SELECT 'python' AS skills, 'programming' AS types
    UNION ALL
    SELECT 'sql', 'query_language'
    UNION ALL
    SELECT 'r', 'programming'
)
SELECT 
    STRUCT_PACK (
        skill := skills,
        type := types
    ) AS result
FROM skill_table;

-- ARRAY OF STRUCTS
SELECT [
    {skill: 'python', type: 'programming'},
    {skill: 'python', type: 'programming'}
] AS skills_array_of_structs;

WITH skill_table AS (
    SELECT 'python' AS skills, 'programming' AS types
    UNION ALL
    SELECT 'sql', 'query_language'
    UNION ALL
    SELECT 'r', 'programming'
), skill_array_struct AS (
        SELECT 
            ARRAY_AGG(
                STRUCT_PACK (
                    skill := skills,
                    type := types
                )
            ) AS array_struct
    FROM skill_table
)
SELECT 
    array_struct[1].skill,
    array_struct[2].type,
    array_struct[3]
FROM skill_array_struct;

-- JSON TO STRUCK
WITH raw_skill_json AS (
    SELECT '{"skill":"python","type":"programming"}'::JSON AS skill_json
)
SELECT
    STRUCT_PACK (
        skill := json_extract_string(skill_json, '$.skill'),
        type := json_extract_string(skill_json, '$.type')
    )
    skill_json
FROM raw_skill_json;

-- JSON TO ARRAY OF STRUCK
WITH raw_json AS ( 
    SELECT
        '[
        {"skill":"python","type":"programming"},
        {"skill":"sql","type":"query"},
        {"skill":"r","type":"programming"}
        ]'::JSON AS skill_json
)
SELECT
    ARRAY_AGG(
            STRUCT_PACK(
            skill := json_extract_string(e.value, '$.skill'),
            type := json_extract_string(e.value, '$.type')
            )
        ORDER BY json_extract_string(e.value, '$.skill')
    ) AS skills
FROM raw_json, json_each(skill_json) AS e;

-- FINAL 
CREATE OR REPLACE TEMP TABLE job_skills_array AS 
    SELECT
        jpf.job_id,
        jpf.job_title_short,
        jpf.salary_year_avg,
        ARRAY_AGG(sd.skills) AS skills_array
    FROM job_postings_fact as jpf
    LEFT JOIN skills_job_dim as sjd
        ON jpf.job_id = sjd.job_id
    LEFT JOIN skills_dim as sd 
        ON sjd.skill_id = sd.skill_id
    GROUP BY ALL
;

WITH result AS (
    SELECT 
        job_id,
        job_title_short,
        salary_year_avg,
        UNNEST(skills_array) AS skills
    FROM job_skills_array
    WHERE salary_year_avg IS NOT NULL
    )
SELECT 
    skills,
    MEDIAN(salary_year_avg) as median_salary
FROM result
GROUP BY skills
ORDER BY median_salary DESC;

--

CREATE OR REPLACE TEMP TABLE job_skills_array_struct AS 
    SELECT
        jpf.job_id,
        jpf.job_title_short,
        jpf.salary_year_avg,
        ARRAY_AGG(
            STRUCT_PACK(
                skill_type := sd.type,
                skill_name := sd.skills
            )
        ) AS skill_types
    FROM job_postings_fact as jpf
    LEFT JOIN skills_job_dim as sjd
        ON jpf.job_id = sjd.job_id
    LEFT JOIN skills_dim as sd 
        ON sjd.skill_id = sd.skill_id
    GROUP BY ALL;

WITH result AS (
    SELECT DISTINCT
        job_id,
        job_title_short,
        salary_year_avg,
        UNNEST(skill_types).skill_type AS skill_type_bin
    FROM job_skills_array_struct
)
SELECT
    skill_type_bin,
    MEDIAN(salary_year_avg) as salary_avg
FROM result
WHERE salary_year_avg IS NOT NULL
GROUP BY skill_type_bin
ORDER BY salary_avg DESC;