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
