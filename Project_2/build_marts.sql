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
