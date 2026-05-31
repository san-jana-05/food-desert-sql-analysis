-- ============================================================
--  URBAN FOOD DESERT ANALYSIS
--  A Resume SQL Project | MySQL Workbench
--  Solves: Identifying neighborhoods with poor food access
-- ============================================================

-- Step 1: Create and select the database
CREATE DATABASE IF NOT EXISTS food_desert_db;
USE food_desert_db;


-- ============================================================
--  SCHEMA: 3 Tables
-- ============================================================

CREATE TABLE neighborhoods (
    neighborhood_id   INT PRIMARY KEY AUTO_INCREMENT,
    name              VARCHAR(100) NOT NULL,
    city              VARCHAR(100) NOT NULL,
    population        INT,
    avg_income        DECIMAL(10, 2),   -- annual household income in USD
    area_sqkm         DECIMAL(6, 2)     -- size of neighborhood
);

CREATE TABLE grocery_stores (
    store_id          INT PRIMARY KEY AUTO_INCREMENT,
    store_name        VARCHAR(100) NOT NULL,
    store_type        VARCHAR(50),      -- 'Supermarket', 'Corner Store', 'Farmers Market'
    neighborhood_id   INT,
    has_fresh_produce TINYINT(1),       -- 1 = Yes, 0 = No
    is_affordable     TINYINT(1),       -- 1 = Yes (budget-friendly), 0 = No
    FOREIGN KEY (neighborhood_id) REFERENCES neighborhoods(neighborhood_id)
);

CREATE TABLE residents (
    resident_id         INT PRIMARY KEY AUTO_INCREMENT,
    neighborhood_id     INT,
    age_group           VARCHAR(20),    -- 'Child', 'Adult', 'Senior'
    has_vehicle         TINYINT(1),     -- 1 = Yes, 0 = No
    dist_to_store_km    DECIMAL(4, 2),  -- distance to nearest grocery store
    FOREIGN KEY (neighborhood_id) REFERENCES neighborhoods(neighborhood_id)
);


-- ============================================================
--  SAMPLE DATA
-- ============================================================

INSERT INTO neighborhoods (name, city, population, avg_income, area_sqkm) VALUES
('Greenfield',    'Metro City',  12000, 72000.00, 4.5),
('Riverside',     'Metro City',   8500, 34000.00, 3.2),
('Oakwood',       'Metro City',  15000, 89000.00, 6.1),
('Eastside',      'Metro City',   9200, 28000.00, 2.8),
('Northgate',     'Metro City',  11000, 61000.00, 5.0),
('Southbrook',    'Metro City',   7800, 22000.00, 2.3),
('Westpark',      'Metro City',  13500, 55000.00, 4.8),
('Centralville',  'Metro City',  10200, 47000.00, 3.7);

INSERT INTO grocery_stores (store_name, store_type, neighborhood_id, has_fresh_produce, is_affordable) VALUES
('FreshMart',          'Supermarket',    1, 1, 1),
('Green Grocer',       'Farmers Market', 1, 1, 0),
('QuickStop',          'Corner Store',   2, 0, 1),
('Metro Superstore',   'Supermarket',    3, 1, 1),
('Organic Hub',        'Supermarket',    3, 1, 0),
('Whole Foods Co.',    'Supermarket',    3, 1, 0),
('Northgate Market',   'Supermarket',    5, 1, 1),
('Daily Needs',        'Corner Store',   5, 0, 1),
('Westpark Grocers',   'Supermarket',    7, 1, 1),
('Central Bazaar',     'Farmers Market', 8, 1, 1);
-- Note: Neighborhoods 4 (Eastside) and 6 (Southbrook) have NO stores — food deserts!

INSERT INTO residents (neighborhood_id, age_group, has_vehicle, dist_to_store_km) VALUES
(1, 'Adult',  1, 0.5),
(1, 'Senior', 0, 0.8),
(1, 'Child',  0, 0.6),
(2, 'Adult',  0, 2.1),
(2, 'Senior', 0, 2.8),
(2, 'Adult',  1, 1.9),
(3, 'Adult',  1, 0.3),
(3, 'Child',  0, 0.4),
(4, 'Adult',  0, 4.5),   -- Eastside: far from any store
(4, 'Senior', 0, 5.2),
(4, 'Adult',  1, 3.8),
(5, 'Adult',  1, 0.7),
(5, 'Child',  0, 0.9),
(6, 'Adult',  0, 4.1),   -- Southbrook: far from any store
(6, 'Senior', 0, 4.8),
(6, 'Child',  0, 3.9),
(7, 'Adult',  1, 0.6),
(7, 'Senior', 0, 1.1),
(8, 'Adult',  1, 0.5),
(8, 'Adult',  0, 0.7);


-- ============================================================
--  ANALYSIS QUERIES
-- ============================================================

-- ---------------------------------------------------------------
-- QUERY 1: How many grocery stores does each neighborhood have?
-- (Shows: COUNT, GROUP BY, ORDER BY)
-- ---------------------------------------------------------------
SELECT
    n.name                        AS neighborhood,
    COUNT(g.store_id)             AS total_stores
FROM neighborhoods n
LEFT JOIN grocery_stores g ON n.neighborhood_id = g.neighborhood_id
GROUP BY n.neighborhood_id, n.name
ORDER BY total_stores ASC;


-- ---------------------------------------------------------------
-- QUERY 2: Which neighborhoods are food deserts?
--          (Zero grocery stores with fresh produce)
-- (Shows: LEFT JOIN, WHERE IS NULL — a classic interview query)
-- ---------------------------------------------------------------
SELECT
    n.name        AS food_desert_neighborhood,
    n.population,
    n.avg_income
FROM neighborhoods n
LEFT JOIN grocery_stores g
    ON n.neighborhood_id = g.neighborhood_id
    AND g.has_fresh_produce = 1
WHERE g.store_id IS NULL
ORDER BY n.population DESC;


-- ---------------------------------------------------------------
-- QUERY 3: Average income — food deserts vs. non food deserts
-- (Shows: CASE WHEN, AVG, GROUP BY — tells a story with data)
-- ---------------------------------------------------------------
SELECT
    CASE
        WHEN g.store_id IS NULL THEN 'Food Desert'
        ELSE 'Has Access'
    END                          AS food_access_status,
    COUNT(DISTINCT n.neighborhood_id) AS num_neighborhoods,
    ROUND(AVG(n.avg_income), 2)  AS avg_household_income,
    SUM(n.population)            AS total_population
FROM neighborhoods n
LEFT JOIN grocery_stores g
    ON n.neighborhood_id = g.neighborhood_id
    AND g.has_fresh_produce = 1
GROUP BY food_access_status;


-- ---------------------------------------------------------------
-- QUERY 4: Residents without a vehicle who live far from stores
--          (Most vulnerable people — no car, no nearby food)
-- (Shows: WHERE with multiple conditions, COUNT, JOIN)
-- ---------------------------------------------------------------
SELECT
    n.name                              AS neighborhood,
    COUNT(r.resident_id)                AS vulnerable_residents,
    ROUND(AVG(r.dist_to_store_km), 2)   AS avg_distance_km
FROM residents r
JOIN neighborhoods n ON r.neighborhood_id = n.neighborhood_id
WHERE r.has_vehicle = 0
  AND r.dist_to_store_km > 1.5
GROUP BY n.neighborhood_id, n.name
ORDER BY avg_distance_km DESC;


-- ---------------------------------------------------------------
-- QUERY 5: Rank neighborhoods by food access score
--          Score = number of affordable stores with fresh produce
-- (Shows: calculated columns, ORDER BY, real-world scoring logic)
-- ---------------------------------------------------------------
SELECT
    n.name                               AS neighborhood,
    n.population,
    n.avg_income,
    COUNT(g.store_id)                    AS access_score
FROM neighborhoods n
LEFT JOIN grocery_stores g
    ON n.neighborhood_id = g.neighborhood_id
    AND g.has_fresh_produce = 1
    AND g.is_affordable = 1
GROUP BY n.neighborhood_id, n.name, n.population, n.avg_income
ORDER BY access_score ASC, n.avg_income ASC;


-- ---------------------------------------------------------------
-- QUERY 6: What percentage of residents live more than 1 km
--          from any grocery store, by neighborhood?
-- (Shows: calculated percentage columns — great for analysts)
-- ---------------------------------------------------------------
SELECT
    n.name                                              AS neighborhood,
    COUNT(r.resident_id)                                AS total_residents,
    SUM(CASE WHEN r.dist_to_store_km > 1.0 THEN 1 ELSE 0 END) AS residents_far,
    ROUND(
        SUM(CASE WHEN r.dist_to_store_km > 1.0 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(r.resident_id), 1
    )                                                   AS pct_far_from_store
FROM residents r
JOIN neighborhoods n ON r.neighborhood_id = n.neighborhood_id
GROUP BY n.neighborhood_id, n.name
ORDER BY pct_far_from_store DESC;


-- ---------------------------------------------------------------
-- QUERY 7: Full summary — the final report
--          Everything combined in one view
-- (Shows: multi-table JOIN, aggregation, real insight delivery)
-- ---------------------------------------------------------------
SELECT
    n.name                                                AS neighborhood,
    n.population,
    n.avg_income,
    COUNT(DISTINCT g.store_id)                            AS total_stores,
    SUM(CASE WHEN g.has_fresh_produce = 1 THEN 1 ELSE 0 END) AS stores_with_produce,
    ROUND(AVG(r.dist_to_store_km), 2)                     AS avg_dist_to_store_km,
    SUM(CASE WHEN r.has_vehicle = 0 THEN 1 ELSE 0 END)    AS residents_no_vehicle
FROM neighborhoods n
LEFT JOIN grocery_stores g  ON n.neighborhood_id = g.neighborhood_id
LEFT JOIN residents r       ON n.neighborhood_id = r.neighborhood_id
GROUP BY n.neighborhood_id, n.name, n.population, n.avg_income
ORDER BY stores_with_produce ASC, avg_dist_to_store_km DESC;
