# Tiêu đề lớn Spider Man
## Tiêu đề vừa
### Tiêu đề nhỏ

Nội dung

**Có thể in đậm bằng cách này**
*In nghiêng như này*

- Ý 1
- Ý 2
- Ý 3

Nhắc đến cột **`binthoi`**

1. [`Data_Modeling.sql`](./Data_Modeling.sql) - **File dữ liệu**

2. [`Data_Modeling.sql`](./Data_Modeling.sql) - **File code**

File ảnh chèn như này
![Overview](/Images/spiderbin.png)

```sql
SELECT 
    job_id,
    job_title_short,
    salary_year_avg,
    company_id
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
```