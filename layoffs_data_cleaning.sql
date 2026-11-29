SELECT *
FROM layoffs l;

CREATE TABLE layoffs_staging AS TABLE layoffs;

SELECT *
FROM layoffs_staging ls;


-- FINDING AND REMOVING DUPLICATES

SELECT company, total_laid_off, date, funds_raised_millions, 
		COUNT(*) AS num
FROM layoffs_staging ls 
GROUP BY company, total_laid_off, date, funds_raised_millions
HAVING COUNT(*) > 1;

WITH cte AS (
SELECT *,
		ctid,
		ROW_NUMBER() OVER(PARTITION BY company, total_laid_off, date, funds_raised_millions ORDER BY ctid) AS row_num
FROM layoffs_staging ls
)

DELETE
FROM layoffs_staging AS ls
USING cte AS c
WHERE ls.ctid = c.ctid AND c.row_num > 1;


-- STANDARDIZING DATA

SELECT company, TRIM(company)
FROM layoffs_staging ls
ORDER BY company;

UPDATE layoffs_staging ls 
SET company = TRIM(company);

SELECT DISTINCT industry
FROM layoffs_staging ls
ORDER BY 1;

SELECT *
FROM layoffs_staging ls 
WHERE ls.industry LIKE 'Crypto%';

UPDATE layoffs_staging ls 
SET industry = 'Crypto'
WHERE ls.industry LIKE 'Crypto%';

SELECT DISTINCT location 
FROM layoffs_staging ls
ORDER BY 1;

UPDATE layoffs_staging ls 
SET location = 'Malmö'
WHERE location = 'Malmo';

SELECT DISTINCT country
FROM layoffs_staging ls 
ORDER BY 1;

UPDATE layoffs_staging ls 
SET country = TRIM(TRAILING '.' FROM country);

ALTER TABLE layoffs_staging
ALTER COLUMN percentage_laid_off TYPE NUMERIC(10,2)
USING percentage_laid_off::NUMERIC(10,2);

ALTER TABLE layoffs_staging
ALTER COLUMN total_laid_off TYPE INTEGER
USING total_laid_off::INTEGER;

SELECT date,
TO_DATE(date, 'MM/DD/YYYY')
FROM layoffs_staging ls;

SELECT date, COUNT(*) 
FROM layoffs_staging ls 
GROUP BY date;

ALTER TABLE layoffs_staging 
ALTER COLUMN date TYPE DATE
USING date::DATE;

SELECT *
FROM layoffs_staging ls
WHERE ls.industry IS NULL OR ls.industry = ''
ORDER BY 1;

SELECT *
FROM layoffs_staging ls
WHERE company = 'Airbnb';

UPDATE layoffs_staging ls
SET industry = NULL
WHERE ls.industry = '';

SELECT ls.company, ls.industry, ls2.industry
FROM layoffs_staging ls 
JOIN layoffs_staging ls2 ON ls.company = ls2.company
WHERE ls.industry IS NULL AND ls2.industry IS NOT NULL;

UPDATE layoffs_staging ls 
SET industry = ls2.industry
FROM layoffs_staging ls2 
WHERE ls.company = ls2.company
AND ls.industry IS NULL AND ls2.industry IS NOT NULL;

SELECT *
FROM layoffs_staging ls
WHERE company = 'Bally''s Interactive';

SELECT *
FROM layoffs_staging ls;

SELECT *
FROM layoffs_staging ls 
WHERE total_laid_off IS NULL
	AND ls.percentage_laid_off IS NULL;

DELETE 
FROM layoffs_staging
WHERE total_laid_off IS NULL
	AND percentage_laid_off IS NULL;
