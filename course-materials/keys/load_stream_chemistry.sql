-- Create the table and load from CSV in one step
CREATE TABLE stream_chemistry AS
SELECT * FROM read_csv_auto('stream_chemistry_clean.csv', nullstr = '');

-- Verify: check column names and types
DESCRIBE stream_chemistry;

-- Preview the first few rows
SELECT * FROM stream_chemistry LIMIT 5;

-- How many rows loaded?
SELECT COUNT(*) AS n FROM stream_chemistry;

-- Average nitrate by site, highest to lowest
SELECT site_code,
       site_name,
       ROUND(AVG(no3_uM), 2) AS mean_no3_uM,
       COUNT(*)               AS n_samples
FROM stream_chemistry
WHERE no3_uM IS NOT NULL
GROUP BY site_code, site_name
ORDER BY mean_no3_uM DESC;
