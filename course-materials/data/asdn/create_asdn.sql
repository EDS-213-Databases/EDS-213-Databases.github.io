-- ============================================================
-- ASDN: Arctic Shorebird Demographics Network
-- Arctic shorebird ecology and nest monitoring, 1993-2014
-- 16 field sites across Alaska, Canada, and Russia
-- Source: UCSB Library Research Data Services / EDS 213
-- ============================================================

CREATE TABLE Species (
    Code          VARCHAR PRIMARY KEY,
    Common_name   VARCHAR NOT NULL,
    Scientific_name VARCHAR,
    Relevance     VARCHAR
);
COPY Species FROM 'species.csv' (HEADER TRUE);

CREATE TABLE Site (
    Code      VARCHAR PRIMARY KEY,
    Site_name VARCHAR NOT NULL,
    Location  VARCHAR,
    Latitude  FLOAT CHECK (Latitude  BETWEEN -90  AND 90),
    Longitude FLOAT CHECK (Longitude BETWEEN -180 AND 180),
    Area      FLOAT CHECK (Area > 0)
);
INSERT INTO Site
    SELECT Code,
           "Site name"                  AS Site_name,
           Location,
           Latitude,
           Longitude,
           "Total_Study_Plot_Area_(ha)" AS Area
    FROM read_csv_auto('site.csv');

CREATE TABLE Bird_nests (
    Site     VARCHAR NOT NULL,
    Nest_ID  VARCHAR PRIMARY KEY,
    Species  VARCHAR NOT NULL,
    FOREIGN KEY (Site)    REFERENCES Site(Code),
    FOREIGN KEY (Species) REFERENCES Species(Code)
);
COPY Bird_nests FROM 'nests_big.csv' (HEADER TRUE);

CREATE TABLE Bird_eggs (
    Nest_ID  VARCHAR  NOT NULL,
    Egg_num  INTEGER  NOT NULL,
    Length   FLOAT    NOT NULL CHECK (Length > 0),
    Width    FLOAT    NOT NULL CHECK (Width  > 0),
    PRIMARY KEY (Nest_ID, Egg_num),
    FOREIGN KEY (Nest_ID) REFERENCES Bird_nests(Nest_ID)
);
COPY Bird_eggs FROM 'eggs_big.csv' (HEADER TRUE);

-- Verification
SELECT 'Site'       AS tbl, COUNT(*) AS n FROM Site
UNION ALL
SELECT 'Species',           COUNT(*)     FROM Species
UNION ALL
SELECT 'Bird_nests',        COUNT(*)     FROM Bird_nests
UNION ALL
SELECT 'Bird_eggs',         COUNT(*)     FROM Bird_eggs;
