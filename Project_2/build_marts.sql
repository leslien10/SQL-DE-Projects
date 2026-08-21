-- duckdb
-- .quit
-- cd Project_2
-- duckdb dw_marts.duckdb -c ".read build_marts.sql" 

-- Step 1: DW - Create tables
.read 01_create_tables_dw.sql

-- Step 2: DW - Insert data into tables
.read 02_load_schema_dw.sql

-- Step 3: Mart - Create Flat Mart
.read 03_create_flat_mart.sql

-- Step 4: Mart - Create Skills Demand Mart
.read 04_create_skills_mart.sql

-- Step 5: Mart - Create Priority Roles Mart
.read 05_create_priority_mart.sql

-- Step 6: Mart - Update priority roles mart
.read 06_update_priority_mart.sql

-- Step 07: Company Mart
.read 07_create_company_mart.sql

-- git add .
-- git commit -m "build skills demand mart"
-- git switch develop/project-2
-- git merge feature/skills-mart
-- git branch -d feature/skills-mart
-- duckdb md:dw_marts -c ".read build_marts.sql"  