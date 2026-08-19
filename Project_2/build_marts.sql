-- duckdb
-- .quit
-- cd Project_2
-- duckdb dw_marts.duckdb -c ".read build_marts.sql" 

-- Step 1: DW 
.read 01_create_tables_dw.sql

-- Step 2: DW
.read 02_load_schema_dw.sql