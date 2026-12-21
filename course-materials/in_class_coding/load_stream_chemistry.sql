-- Create the table and load from CSV in one step
CREATE TABLE stream_chemistry AS
SELECT * FROM read_csv_auto(___, nullstr = '');

-- Verify: check column names and types
DESCRIBE stream_chemistry;

-- Preview the first few rows
SELECT * FROM stream_chemistry LIMIT 5;

-- How many rows loaded?
SELECT COUNT(*) AS n FROM stream_chemistry;

-- Average nitrate by site, highest to lowest
___;
