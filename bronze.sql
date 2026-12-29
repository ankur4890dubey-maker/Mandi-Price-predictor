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
    