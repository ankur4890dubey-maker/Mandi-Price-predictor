CREATE DATABASE data_warehouse;

use data_warehouse;

-- creating  the schema;
CREATE SCHEMA bronze;
CREATE SCHEMA silver;
CREATE SCHEMA gold;

show databases;

show schemas;


USE BRONZE;

-- CREATING THE TABLES;

-- BRONZE LAYER
USE bronze;

CREATE TABLE raw_mandi_prices
(
    State VARCHAR(100),
    District VARCHAR(100),
    Market VARCHAR(150),
    Commodity VARCHAR(150),
    Variety VARCHAR(150),
    Grade VARCHAR(100),
    Arrival_Date VARCHAR(50),
    Min_Price VARCHAR(50),
    Max_Price VARCHAR(50),
    Modal_Price VARCHAR(50)
);
USE bronze;

SELECT * 
FROM raw_mandi_prices
LIMIT 10;

USE bronze;
SELECT COUNT(*) AS total_records
FROM mUndi;

SELECT *
FROM mundi
LIMIT 5;
-- CHECKING THE DATAQUALITY;

SELECT State,District,Market,Commodity,Variety,Grade,Arrival_Date,Min_x0020_Price,Max_x0020_Price,Modal_x0020_Price
FROM bronze.mundi
GROUP BY
    State, District, Market, Commodity,
    Variety, Grade, Arrival_Date,
    Min_x0020_Price, Max_x0020_Price,
    Modal_x0020_Price
HAVING COUNT(*) > 1;

-- CHECKING THE MISSING VALUES;
SELECT
    SUM(State IS NULL) AS missing_state,
    SUM(District IS NULL) AS missing_district,
    SUM(Commodity IS NULL) AS missing_commodity,
    SUM(Modal_x0020_Price IS NULL) AS missing_modal_price
FROM bronze.mundi;

SELECT COUNT(DISTINCT Commodity) AS total_commodities
FROM bronze.mundi;

SELECT *
FROM bronze.mundi
WHERE
    CAST(Min_x0020_Price AS DECIMAL(12,2)) < 0
    OR CAST(Max_x0020_Price AS DECIMAL(12,2)) < 0
    OR CAST(Modal_x0020_Price AS DECIMAL(12,2)) < 0;
    
-- COLUMNS;
show columns from bronze.mundi;

-- unique states;

select count(Distinct State) as unique_State
from bronze.mundi;

SELECT COUNT(DISTINCT District) AS unique_districts
FROM bronze.mundi;

SELECT COUNT(DISTINCT Commodity) AS unique_commodities
FROM bronze.mundi;

SELECT
    Commodity,
    AVG(CAST(Modal_x0020_Price AS DECIMAL(12,2))) AS avg_modal_price
FROM bronze.mundi
GROUP BY Commodity
ORDER BY avg_modal_price DESC;

SELECT
    MIN(CAST(Modal_x0020_Price AS DECIMAL(12,2))) AS lowest_price,
    MAX(CAST(Modal_x0020_Price AS DECIMAL(12,2))) AS highest_price,
    AVG(CAST(Modal_x0020_Price AS DECIMAL(12,2))) AS average_price
FROM bronze.mundi;

SELECT
    MIN(Arrival_Date) AS first_arrival,
    MAX(Arrival_Date) AS last_arrival,
    COUNT(DISTINCT Arrival_Date) AS unique_dates
FROM bronze.mundi;


SELECT *
FROM bronze.mundi
WHERE
    CAST(Min_x0020_Price AS DECIMAL(12,2)) >
    CAST(Max_x0020_Price AS DECIMAL(12,2))

    OR CAST(Modal_x0020_Price AS DECIMAL(12,2)) <
    CAST(Min_x0020_Price AS DECIMAL(12,2))

    OR CAST(Modal_x0020_Price AS DECIMAL(12,2)) >
    CAST(Max_x0020_Price AS DECIMAL(12,2));
    
-- SILVER LAYER
use silver;
    CREATE TABLE mandi_cleaned
(
    State VARCHAR(100),
    District VARCHAR(100),
    Market VARCHAR(150),
    Commodity VARCHAR(150),
    Variety VARCHAR(150),
    Grade VARCHAR(100),
    Arrival_Date DATE,
    Min_Price DECIMAL(12,2),
    Max_Price DECIMAL(12,2),
    Modal_Price DECIMAL(12,2)
);

INSERT INTO silver.mandi_cleaned
(
    State,
    District,
    Market,
    Commodity,
    Variety,
    Grade,
    Arrival_Date,
    Min_Price,
    Max_Price,
    Modal_Price
)
SELECT
    TRIM(State),
    TRIM(District),
    TRIM(Market),
    TRIM(Commodity),
    TRIM(Variety),
    TRIM(Grade),
    STR_TO_DATE(Arrival_Date, '%d/%m/%Y'),
    CAST(Min_x0020_Price AS DECIMAL(12,2)),
    CAST(Max_x0020_Price AS DECIMAL(12,2)),
    CAST(Modal_x0020_Price AS DECIMAL(12,2))
FROM bronze.mundi;

SHOW TABLES FROM silver;

DESCRIBE silver.mandi_cleaned;

SELECT
SUM(State IS NULL) AS null_state,
SUM(District IS NULL) AS null_district,
SUM(Market IS NULL) AS null_market,
SUM(Commodity IS NULL) AS null_commodity,
SUM(Variety IS NULL) AS null_variety,
SUM(Grade IS NULL) AS null_grade,
SUM(Arrival_Date IS NULL) AS null_date,
SUM(Min_Price IS NULL) AS null_min_price,
SUM(Max_Price IS NULL) AS null_max_price,
SUM(Modal_Price IS NULL) AS null_modal_price
FROM silver.mandi_cleaned;

SELECT
State, District, Market, Commodity, Variety,
Grade, Arrival_Date, Min_Price, Max_Price, Modal_Price,
COUNT(*) AS duplicate_count
FROM silver.mandi_cleaned
GROUP BY
State, District, Market, Commodity, Variety,
Grade, Arrival_Date, Min_Price, Max_Price, Modal_Price
HAVING COUNT(*) > 1;


-- price validation;
SELECT * 
FROM silver.mandi_cleaned
where Min_Price>Modal_price
or Modal_Price>Max_Price;

-- Negative Price Check;
SELECT * FROM
SILVER.MANDI_CLEANED
WHERE MIN_PRICE<0 OR 
MAX_PRICE<0 OR
MODAL_PRICE<0;

-- DATE VALIDATION;
SELECT
MIN(arrival_date) as earliest_date,
MAX(arrival_date) as latest_date,
count(distinct arrival_date)  as unique_dates
from silver.mandi_cleaned;

-- EMPTY STRING CHECK;

SELECT *
FROM silver.mandi_cleaned
WHERE State = ''
   OR District = ''
   OR Market = ''
   OR Commodity = ''
   OR Variety = ''
   OR Grade = '';
   
-- TRIM VALIDATION;
SELECT *
FROM silver.mandi_cleaned
WHERE State <> TRIM(State)
   OR District <> TRIM(District)
   OR Market <> TRIM(Market)
   OR Commodity <> TRIM(Commodity)
   OR Variety <> TRIM(Variety)
   OR Grade <> TRIM(Grade);
   
-- BUSINESS VALUE VALIDATION;
SELECT
COUNT(DISTINCT State) AS total_states,
COUNT(DISTINCT District) AS total_districts,
COUNT(DISTINCT Market) AS total_markets,
COUNT(DISTINCT Commodity) AS total_commodities,
COUNT(DISTINCT Variety) AS total_varieties,
COUNT(DISTINCT Grade) AS total_grades
FROM silver.mandi_cleaned;


SELECT
(SELECT COUNT(*) FROM bronze.mundi) AS bronze_count,
(SELECT COUNT(*) FROM silver.mandi_cleaned) AS silver_count;


-- GOLD LAYER;
USE gold;

CREATE TABLE dim_state (
    state_id INT AUTO_INCREMENT PRIMARY KEY,
    state_name VARCHAR(100),
    district_name VARCHAR(100),
    UNIQUE KEY unique_state_district (state_name, district_name)
);

CREATE TABLE dim_market (
    market_id INT AUTO_INCREMENT PRIMARY KEY,
    market_name VARCHAR(150) UNIQUE
);

CREATE TABLE dim_commodity (
    commodity_id INT AUTO_INCREMENT PRIMARY KEY,
    commodity_name VARCHAR(150),
    variety VARCHAR(150),
    grade VARCHAR(100),
    UNIQUE KEY unique_commodity (commodity_name, variety, grade)
);

-- DATA INSERTION
INSERT INTO gold.dim_state (state_name, district_name)
SELECT DISTINCT
    State,
    District
FROM silver.mandi_cleaned;

INSERT INTO gold.dim_market (market_name)
SELECT DISTINCT Market
FROM silver.mandi_cleaned;

INSERT INTO gold.dim_commodity
(commodity_name, variety, grade)
SELECT DISTINCT
    Commodity,
    Variety,
    Grade
FROM silver.mandi_cleaned;



CREATE TABLE gold.fact_mandi_prices (
    price_id BIGINT AUTO_INCREMENT PRIMARY KEY,

    state_id INT,
    market_id INT,
    commodity_id INT,

    arrival_date DATE,

    min_price DECIMAL(12,2),
    max_price DECIMAL(12,2),
    modal_price DECIMAL(12,2),

    FOREIGN KEY (state_id)
        REFERENCES gold.dim_state(state_id),

    FOREIGN KEY (market_id)
        REFERENCES gold.dim_market(market_id),

    FOREIGN KEY (commodity_id)
        REFERENCES gold.dim_commodity(commodity_id)
);

INSERT INTO gold.fact_mandi_prices
(
    state_id,
    market_id,
    commodity_id,
    arrival_date,
    min_price,
    max_price,
    modal_price
)

SELECT
    s.state_id,
    m.market_id,
    c.commodity_id,

    sc.Arrival_Date,
    sc.Min_Price,
    sc.Max_Price,
    sc.Modal_Price

FROM silver.mandi_cleaned sc

JOIN gold.dim_state s
    ON sc.State = s.state_name
   AND sc.District = s.district_name

JOIN gold.dim_market m
    ON sc.Market = m.market_name

JOIN gold.dim_commodity c
    ON sc.Commodity = c.commodity_name
   AND sc.Variety = c.variety
   AND sc.Grade = c.grade;
   
   
   -- TESTIING STAR SCHEMA;
   SELECT
    s.state_name,
    s.district_name,
    m.market_name,
    c.commodity_name,
    f.arrival_date,
    f.min_price,
    f.max_price,
    f.modal_price

FROM gold.fact_mandi_prices f

JOIN gold.dim_state s
    ON f.state_id = s.state_id

JOIN gold.dim_market m
    ON f.market_id = m.market_id

JOIN gold.dim_commodity c
    ON f.commodity_id = c.commodity_id

LIMIT 20;

-- RECORD VARIFIACTION;
SELECT
    (SELECT COUNT(*) FROM silver.mandi_cleaned) AS silver_count,
    (SELECT COUNT(*) FROM gold.fact_mandi_prices) AS gold_fact_count;
    
-- CHECHKIING NULL VALUES;
SELECT
    SUM(state_id IS NULL) AS null_state,
    SUM(market_id IS NULL) AS null_market,
    SUM(commodity_id IS NULL) AS null_commodity,
    SUM(arrival_date IS NULL) AS null_date,
    SUM(min_price IS NULL) AS null_min_price,
    SUM(max_price IS NULL) AS null_max_price,
    SUM(modal_price IS NULL) AS null_modal_price
FROM gold.fact_mandi_prices;

-- BUSINESS ANALYSIS;


use gold;

SELECT COUNT(*) FROM gold.dim_state;

SELECT COUNT(*) FROM gold.dim_market;

select count(price_id) as total_price,
avg(modal_price) as average_price,
min(modal_price) as min_model_price,
max(modal_price) as max_modal_price
from gold.fact_mandi_prices;


SELECT
    s.state_name,
    AVG(f.modal_price) AS average_price

FROM gold.dim_state s

JOIN gold.fact_mandi_prices f
    ON s.state_id = f.state_id

GROUP BY s.state_name

ORDER BY average_price DESC;


SELECT
    COUNT(*) AS total_records,
    ROUND(AVG(modal_price), 2) AS average_price,
    MIN(modal_price) AS minimum_price,
    MAX(modal_price) AS maximum_price
FROM gold.fact_mandi_prices;

SELECT
    (SELECT COUNT(DISTINCT state_name)
     FROM gold.dim_state) AS total_states,

    (SELECT COUNT(*)
     FROM gold.dim_market) AS total_markets,

    (SELECT COUNT(*)
     FROM gold.dim_commodity) AS total_commodity_combinations;
     
  --   Har state ka highest Modal Price;
     SELECT
    s.state_name,
    MAX(f.modal_price) AS highest_price
FROM gold.fact_mandi_prices f
JOIN gold.dim_state s
    ON f.state_id = s.state_id
GROUP BY s.state_name
ORDER BY highest_price DESC;

-- Har state mein total mandi records;
SELECT
    s.state_name,
    COUNT(*) AS total_records
FROM gold.fact_mandi_prices f
JOIN gold.dim_state s
    ON f.state_id = s.state_id
GROUP BY s.state_name
ORDER BY total_records DESC;


-- Top 5 states jahan average price sabse zyada hai;
SELECT
    s.state_name,
    ROUND(AVG(f.modal_price), 2) AS average_price
FROM gold.fact_mandi_prices f
JOIN gold.dim_state s
    ON f.state_id = s.state_id
GROUP BY s.state_name
ORDER BY average_price DESC
LIMIT 5;

-- Har commodity ka average Modal Price;

SELECT
    c.commodity_name,
    ROUND(AVG(f.modal_price), 2) AS average_price
FROM gold.fact_mandi_prices f
JOIN gold.dim_commodity c
    ON f.commodity_id = c.commodity_id
GROUP BY c.commodity_name
ORDER BY average_price DESC;

-- Top 10 expensive commodities;

SELECT
    c.commodity_name,
    ROUND(AVG(f.modal_price), 2) AS average_price
FROM gold.fact_mandi_prices as f
JOIN gold.dim_commodity  as c
    ON f.commodity_id = c.commodity_id
GROUP BY c.commodity_name
ORDER BY average_price DESC
LIMIT 10;


-- Sabse expensive individual commodity record;
SELECT
    c.commodity_name,
    c.variety,
    c.grade,
    f.modal_price
FROM gold.fact_mandi_prices f
JOIN gold.dim_commodity c
    ON f.commodity_id = c.commodity_id
ORDER BY f.modal_price DESC
LIMIT 1;


-- Har commodity ke total records;

SELECT
    c.commodity_name,
    COUNT(*) AS total_records
FROM gold.fact_mandi_prices f
JOIN gold.dim_commodity c
    ON f.commodity_id = c.commodity_id
GROUP BY c.commodity_name
ORDER BY total_records DESC;



SELECT
    m.market_name,
    ROUND(AVG(f.modal_price), 2) AS average_price
FROM gold.fact_mandi_prices f
JOIN gold.dim_market m
    ON f.market_id = m.market_id
GROUP BY m.market_name
ORDER BY average_price DESC
LIMIT 10;

SELECT
    CASE
        WHEN modal_price < 2000 THEN 'Low Price'
        WHEN modal_price <= 5000 THEN 'Medium Price'
        ELSE 'High Price'
    END AS price_category,

    COUNT(*) AS total_records

FROM gold.fact_mandi_prices

GROUP BY price_category
ORDER BY total_records DESC;

SELECT *
FROM gold.fact_mandi_prices
WHERE modal_price = 0;

SELECT *
FROM gold.fact_mandi_prices
WHERE modal_price > 50000
ORDER BY modal_price DESC;



WITH state_analysis AS
(
    SELECT
        s.state_name,
        AVG(f.modal_price) AS average_price
    FROM gold.fact_mandi_prices f
    JOIN gold.dim_state s
        ON f.state_id = s.state_id
    GROUP BY s.state_name
)

SELECT
    state_name,
    ROUND(average_price, 2) AS average_price,
    DENSE_RANK() OVER (
        ORDER BY average_price DESC
    ) AS state_rank
FROM state_analysis;




WITH commodity_analysis AS
(
    SELECT
        c.commodity_name,
        AVG(f.modal_price) AS average_price
    FROM gold.fact_mandi_prices f
    JOIN gold.dim_commodity c
        ON f.commodity_id = c.commodity_id
    GROUP BY c.commodity_name
)

SELECT
    commodity_name,
    ROUND(average_price, 2) AS average_price,
    DENSE_RANK() OVER (
        ORDER BY average_price DESC
    ) AS commodity_rank
FROM commodity_analysis;