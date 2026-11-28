# Layoffs Data Cleaning — PostgreSQL

## Overview
This repository documents an end-to-end data cleaning training project implemented in **PostgreSQL**. The objective was to take a raw, unstandardized corporate layoffs dataset and transform it into a clean, consistent table ready for exploratory data analysis (EDA) and reporting.

While the reference tutorial by Alex The Analyst was demonstrated using MySQL, this implementation translates and adapts the entire workflow into **PostgreSQL**, accounting for dialect differences in duplicate removal, type casting, and multi-table `UPDATE` syntax.

---

## Dataset
The dataset contains global company layoff records across multiple years, capturing attributes such as:
- `company`
- `location`
- `industry`
- `total_laid_off`
- `percentage_laid_off`
- `date` (stored initially as raw text)
- `stage`
- `country`
- `funds_raised_millions`

*Source:* The raw dataset (`layoffs.csv`) and problem framing originate from [Alex The Analyst's Data Cleaning Tutorial]([https://www.youtube.com/@AlexTheAnalyst](https://youtu.be/4UltKCnnnTA?si=THgdWwpFF5f5ayk8)).

---

## Tools & Technologies
- **PostgreSQL** — Relational database engine used for staging, transforming, and querying data
- **SQL** — Analytical querying, window functions, CTEs, and DML operations
- **DBeaver** — Database administration and query execution environment
- **Git / GitHub** — Version control and project documentation

---

## My Learning Approach
Rather than passively copying code from the tutorial, I used an active **"try first, compare second"** workflow for every stage of the project:

1. **Pause before each cleaning step** once the problem area was introduced.
2. **Investigate the raw data independently** using diagnostic `SELECT`, `GROUP BY`, and `DISTINCT` queries in DBeaver.
3. **Identify anomalies and decide on cleaning rules** (e.g., handling whitespace, unifying inconsistent category labels, or determining which null records lacked analytical value).
4. **Write and execute my own PostgreSQL queries** from scratch.
5. **Compare my approach against the tutorial** to evaluate edge cases, query structure, and alternative solutions.
6. **Verify the final dataset** to confirm all transformations behaved as expected without unintended data loss.

Adapting the MySQL-based tutorial to PostgreSQL also required solving dialect-specific differences independently rather than relying on copy-paste syntax.

---

## Data Cleaning Process
The cleaning workflow followed a structured sequence on a dedicated staging table (`layoffs_staging`) to preserve the raw import untouched:

1. **Staging Table Creation:** Duplicated the raw table (`layoffs`) into `layoffs_staging` using `CREATE TABLE ... AS TABLE` to isolate transformations.
2. **Duplicate Detection & Removal:**
   - Investigated duplicate records using `GROUP BY` and `HAVING COUNT(*) > 1` across `company`, `total_laid_off`, `date`, and `funds_raised_millions`.
   - Partitioned rows using `ROW_NUMBER() OVER (PARTITION BY ... ORDER BY ctid)` inside a CTE.
   - Adapted MySQL's `DELETE` on CTE limitation by leveraging PostgreSQL's physical row identifier (`ctid`) with `DELETE ... USING` to remove exact duplicate rows safely.
3. **Whitespace & String Standardization:**
   - Removed leading and trailing spaces in `company` names using `TRIM()`.
   - Consolidated fragmented `industry` labels (`LIKE 'Crypto%'` $\rightarrow$ `'Crypto'`).
   - Standardized inconsistent `location` spelling (`'Malmo'` $\rightarrow$ `'Malmö'`).
   - Removed trailing periods from `country` values using `TRIM(TRAILING '.' FROM country)`.
4. **Date Type Conversion:**
   - Verified date parsing with `TO_DATE(date, 'MM/DD/YYYY')` and converted the `date` column to PostgreSQL's native `DATE` type using `ALTER TABLE ... ALTER COLUMN date TYPE DATE USING date::DATE`.
5. **Null & Empty Value Handling:**
   - Converted empty strings (`''`) in `industry` to `NULL` for consistent missing-value handling.
   - Populated missing `industry` values using a self-join (`UPDATE ... FROM`) on matching `company` records where industry data was already present.
   - Investigated rows where both `total_laid_off` and `percentage_laid_off` were `NULL` and deleted records that provided no usable layoff metrics for downstream analysis.
6. **Final Verification:** Audited distinct values, null counts, and table records post-cleaning.

---

## Key SQL Techniques
- **CTEs (`WITH`)** for structuring duplicate detection before deletion
- **Window Functions (`ROW_NUMBER() OVER (PARTITION BY ... ORDER BY ctid)`)** for ranking duplicate records
- **PostgreSQL `ctid` & `DELETE ... USING`** for removing duplicate rows cleanly in PostgreSQL
- **Aggregations (`GROUP BY`, `HAVING COUNT(*) > 1`)** for identifying duplicate groups
- **DML Operations (`UPDATE`, `DELETE`)** and PostgreSQL `UPDATE ... FROM` self-join syntax
- **Pattern Matching (`LIKE`)** and exact equality (`=`) for string standardization
- **String Functions (`TRIM`, `TRIM(TRAILING '.' FROM ...)`)** for whitespace and punctuation cleanup
- **Self-Joins (`JOIN`)** for verifying and imputing missing industry values across matching companies
- **Null & Empty String Handling (`IS NULL`, `IS NOT NULL`, `= ''`)** for standardizing and filtering missing records
- **DDL & Type Casting (`CREATE TABLE ... AS TABLE`, `ALTER TABLE`, `TO_DATE`, `::DATE`)** for staging and enforcing schema types
