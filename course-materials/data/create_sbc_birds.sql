-- ============================================================
-- SBC Coastal Bird Monitoring Database
-- Inspired by Santa Barbara Coastal LTER field protocols
-- Annual shorebird and waterbird point-count surveys, 2018–2024
-- ============================================================

CREATE TABLE sites (
  site_code    VARCHAR   PRIMARY KEY,
  site_name    VARCHAR   NOT NULL,
  latitude     DOUBLE    CHECK (latitude BETWEEN -90 AND 90),
  longitude    DOUBLE    CHECK (longitude BETWEEN -180 AND 180),
  habitat_type VARCHAR,
  established  DATE
);

CREATE TABLE species (
  species_code    VARCHAR   PRIMARY KEY,
  common_name     VARCHAR   NOT NULL,
  scientific_name VARCHAR,
  taxon_group     VARCHAR
);

CREATE TABLE observations (
  obs_id       INTEGER   PRIMARY KEY,
  site_code    VARCHAR   REFERENCES sites(site_code),
  species_code VARCHAR   REFERENCES species(species_code),
  obs_date     DATE      NOT NULL,
  count        INTEGER   CHECK (count >= 0),
  observer     VARCHAR
);

-- ---- Sites ----
INSERT INTO sites VALUES
  ('ABUR', 'Arroyo Burro Estuary',         34.4019, -119.7445, 'estuary',    '2001-04-01'),
  ('CARP', 'Carpinteria Salt Marsh',        34.3914, -119.5290, 'salt_marsh', '2000-03-15'),
  ('COPR', 'Coal Oil Point Reserve',        34.4066, -119.8788, 'coastal',    '2003-05-01'),
  ('DVRX', 'Devereaux Slough',             34.4194, -119.8784, 'wetland',    '2001-01-10'),
  ('GOSL', 'Goleta Slough',                34.4257, -119.8431, 'wetland',    '2000-03-15'),
  ('LKCA', 'Lake Los Carneros',            34.4374, -119.7799, 'freshwater', '2005-06-15'),
  ('SNRX', 'Santa Ynez River at Refugio',  34.4680, -120.0677, 'riparian',   '2006-08-01'),
  ('VCAT', 'Ventura Coastal Wetlands',     34.2616, -119.2567, 'wetland',    '2004-11-01');

-- ---- Species ----
INSERT INTO species VALUES
  ('AMAV', 'American Avocet',    'Recurvirostra americana', 'shorebird'),
  ('BUFF', 'Bufflehead',         'Bucephala albeola',       'duck'),
  ('DUNL', 'Dunlin',             'Calidris alpina',         'shorebird'),
  ('GBHE', 'Great Blue Heron',   'Ardea herodias',          'heron'),
  ('GREG', 'Great Egret',        'Ardea alba',              'heron'),
  ('KILL', 'Killdeer',           'Charadrius vociferus',    'plover'),
  ('LBCU', 'Long-billed Curlew', 'Numenius americanus',     'shorebird'),
  ('LESA', 'Least Sandpiper',    'Calidris minutilla',      'shorebird'),
  ('MAGO', 'Marbled Godwit',     'Limosa fedoa',            'shorebird'),
  ('MALL', 'Mallard',            'Anas platyrhynchos',      'duck'),
  ('RUDU', 'Ruddy Duck',         'Oxyura jamaicensis',      'duck'),
  ('SNEG', 'Snowy Egret',        'Egretta thula',           'heron'),
  ('SNPL', 'Snowy Plover',       'Charadrius nivosus',      'plover'),
  ('WESA', 'Western Sandpiper',  'Calidris mauri',          'shorebird'),
  ('WITE', 'Willet',             'Tringa semipalmata',      'shorebird');

-- ---- Observations ----
-- Site-species pairings based on habitat
-- Counts are pseudo-random but ecologically realistic
-- ~10% of counts are NULL (not recorded), ~11% of observers are NULL
INSERT INTO observations
WITH site_species AS (
  SELECT unnest(['ABUR','ABUR','ABUR','ABUR','ABUR','ABUR']::VARCHAR[])         AS site_code,
         unnest(['GBHE','SNEG','WITE','AMAV','MAGO','LBCU']::VARCHAR[])         AS species_code
  UNION ALL
  SELECT unnest(['CARP','CARP','CARP','CARP','CARP','CARP','CARP']::VARCHAR[]),
         unnest(['GBHE','GREG','SNEG','AMAV','WESA','SNPL','WITE']::VARCHAR[])
  UNION ALL
  SELECT unnest(['COPR','COPR','COPR','COPR','COPR','COPR']::VARCHAR[]),
         unnest(['SNPL','WITE','WESA','LESA','DUNL','KILL']::VARCHAR[])
  UNION ALL
  SELECT unnest(['DVRX','DVRX','DVRX','DVRX','DVRX','DVRX']::VARCHAR[]),
         unnest(['GBHE','GREG','MALL','BUFF','RUDU','KILL']::VARCHAR[])
  UNION ALL
  SELECT unnest(['GOSL','GOSL','GOSL','GOSL','GOSL','GOSL']::VARCHAR[]),
         unnest(['GBHE','SNEG','MALL','AMAV','WITE','KILL']::VARCHAR[])
  UNION ALL
  SELECT unnest(['LKCA','LKCA','LKCA','LKCA','LKCA','LKCA']::VARCHAR[]),
         unnest(['MALL','BUFF','RUDU','GBHE','SNEG','KILL']::VARCHAR[])
  UNION ALL
  SELECT unnest(['SNRX','SNRX','SNRX','SNRX','SNRX','SNRX']::VARCHAR[]),
         unnest(['GBHE','GREG','SNEG','KILL','MALL','LBCU']::VARCHAR[])
  UNION ALL
  SELECT unnest(['VCAT','VCAT','VCAT','VCAT','VCAT','VCAT']::VARCHAR[]),
         unnest(['GBHE','GREG','MALL','RUDU','AMAV','WESA']::VARCHAR[])
),
survey_dates AS (
  SELECT unnest([
    DATE '2018-01-20', DATE '2018-10-27',
    DATE '2019-01-19', DATE '2019-11-02',
    DATE '2020-02-08', DATE '2020-10-17',
    DATE '2021-01-23', DATE '2021-11-06',
    DATE '2022-02-05', DATE '2022-10-29',
    DATE '2023-01-14', DATE '2023-11-11',
    DATE '2024-01-27', DATE '2024-11-02'
  ]) AS obs_date
),
combos AS (
  SELECT
    ss.site_code,
    ss.species_code,
    sd.obs_date,
    ss.site_code || ss.species_code || sd.obs_date::VARCHAR AS hk
  FROM site_species ss
  CROSS JOIN survey_dates sd
),
with_values AS (
  SELECT
    site_code,
    species_code,
    obs_date,
    CASE
      WHEN hash(hk || 'n') % 10 = 0 THEN NULL
      WHEN species_code IN ('WESA', 'DUNL')
           THEN CAST(20 + hash(hk) % 460 AS INTEGER)
      WHEN species_code IN ('MALL', 'BUFF', 'RUDU', 'AMAV', 'WITE')
           THEN CAST(5  + hash(hk) % 95  AS INTEGER)
      WHEN species_code IN ('GBHE', 'GREG', 'SNEG')
           THEN CAST(1  + hash(hk) % 12  AS INTEGER)
      ELSE      CAST(2  + hash(hk) % 28  AS INTEGER)
    END AS count,
    CASE hash(hk || 'o') % 9
      WHEN 0 THEN NULL
      WHEN 1 THEN 'Jamie Ortiz'
      WHEN 2 THEN 'Jamie Ortiz'
      WHEN 3 THEN 'Sam Rivera'
      WHEN 4 THEN 'Sam Rivera'
      WHEN 5 THEN 'Dana Kim'
      WHEN 6 THEN 'Dana Kim'
      WHEN 7 THEN 'Field Crew'
      ELSE       'Field Crew'
    END AS observer
  FROM combos
)
SELECT
  CAST(ROW_NUMBER() OVER (ORDER BY site_code, species_code, obs_date) AS INTEGER) AS obs_id,
  site_code,
  species_code,
  obs_date,
  count,
  observer
FROM with_values
ORDER BY site_code, species_code, obs_date;

-- Verification
SELECT 'sites'        AS tbl, COUNT(*) AS n FROM sites
UNION ALL
SELECT 'species',              COUNT(*)     FROM species
UNION ALL
SELECT 'observations',         COUNT(*)     FROM observations;
