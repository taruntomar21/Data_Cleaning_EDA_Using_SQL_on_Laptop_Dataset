-- EDA using SQL

-- ---------------------------------------------------------------------
-- ----------- These are steps I'm going to perform --------------------
-- ---------------------------------------------------------------------

-- 1. head -> tail -> sample
-- 2. for numerical cols
--     - 8 number summary[count,min,max,mean,std,q1,q2,q3]
--     - missing values
--     - outliers
--     -> horizontal/vertical histograms
-- 3. for categorical cols
--     - value counts -> pie chart
--     - missing value
-- 4. numerical - numerical
--     - side by side 8 number analysis--
--     - correlation
-- 5. categorical-categorical
--     - contingency table -> stacked bar chart
-- 6. numerical-categorical
--     -> compare distribution across categories
-- 8. missing value treatment
-- 9. Feature engineering
-- - ppi
-- 10. one hot encoding
-- ---------------------------------------------------------------------
-- ---------------------------------------------------------------------



-- -------------------- START ------------------------------------------
USE campusx;


-- -------------------------------------------------------------------
-- head
-- -------------------------------------------------------------------
SELECT * FROM laptopu
ORDER BY `idx` LIMIT 5;


-- -------------------------------------------------------------------
-- tail
-- -------------------------------------------------------------------
SELECT * FROM laptopu
ORDER BY `idx` DESC LIMIT 5;


-- -------------------------------------------------------------------
-- sample (RAND)
-- -------------------------------------------------------------------
SELECT * FROM laptopu
ORDER BY RAND() LIMIT 5;


-- -------------------------------------------------------------------
-- Univariate Analysis of Price column
-- -------------------------------------------------------------------
SELECT COUNT(Price), 
MIN(Price), 
MAX(Price), 
ROUND(AVG(Price)), 
ROUND(STD(Price))
FROM laptopu;

WITH cte AS (
    SELECT 
        Price,
        ROW_NUMBER() OVER (ORDER BY Price) AS rn,
        COUNT(*) OVER () AS total_rows
    FROM laptopu
)
SELECT
    MAX(CASE WHEN rn = FLOOR(total_rows * 0.25) THEN Price END) AS Q1,
    MAX(CASE WHEN rn = FLOOR(total_rows * 0.50) THEN Price END) AS Median,
    MAX(CASE WHEN rn = FLOOR(total_rows * 0.75) THEN Price END) AS Q3
FROM cte;


-- -------------------------------------------------------------------
-- Checking missing values in all columns
-- -------------------------------------------------------------------
SELECT 
    SUM(CASE WHEN Company IS NULL THEN 1 ELSE 0 END) AS null_Company,
    SUM(CASE WHEN TypeName IS NULL THEN 1 ELSE 0 END) AS null_TypeName,
    SUM(CASE WHEN Inches IS NULL THEN 1 ELSE 0 END) AS null_Inches,
    SUM(CASE WHEN resolution_width IS NULL THEN 1 ELSE 0 END) AS null_resolution_width,
    SUM(CASE WHEN resolution_height IS NULL THEN 1 ELSE 0 END) AS null_resolution_height,
    SUM(CASE WHEN touchscreen IS NULL THEN 1 ELSE 0 END) AS null_touchscreen,
    SUM(CASE WHEN cpu_brand IS NULL THEN 1 ELSE 0 END) AS null_cpu_brand,
    SUM(CASE WHEN cpu_name IS NULL THEN 1 ELSE 0 END) AS null_cpu_name,
    SUM(CASE WHEN cpu_speed IS NULL THEN 1 ELSE 0 END) AS null_cpu_speed,
    SUM(CASE WHEN Ram IS NULL THEN 1 ELSE 0 END) AS null_Ram,
    SUM(CASE WHEN memory_type IS NULL THEN 1 ELSE 0 END) AS null_memory_type,
    SUM(CASE WHEN primary_storage IS NULL THEN 1 ELSE 0 END) AS null_primary_storage,
    SUM(CASE WHEN secondary_storage IS NULL THEN 1 ELSE 0 END) AS null_secondary_storage,
    SUM(CASE WHEN gpu_brand IS NULL THEN 1 ELSE 0 END) AS null_gpu_brand,
    SUM(CASE WHEN gpu_name IS NULL THEN 1 ELSE 0 END) AS null_gpu_name,
    SUM(CASE WHEN OpSys IS NULL THEN 1 ELSE 0 END) AS null_OpSys,
    SUM(CASE WHEN Weight IS NULL THEN 1 ELSE 0 END) AS null_Weight,
    SUM(CASE WHEN Price IS NULL THEN 1 ELSE 0 END) AS null_Price
FROM laptopu;


-- -------------------------------------------------------------------
-- Checking Outliers
-- -------------------------------------------------------------------
WITH cte1 AS (
    SELECT 
        Price,
        ROW_NUMBER() OVER (ORDER BY Price) AS rn,
        COUNT(*) OVER () AS total_rows
    FROM laptopu
),
quartiles AS (
    SELECT
        MAX(CASE WHEN rn = FLOOR(total_rows * 0.25) THEN Price END) AS Q1,
        MAX(CASE WHEN rn = FLOOR(total_rows * 0.75) THEN Price END) AS Q3
    FROM cte1
)
SELECT l.* FROM laptopu l
JOIN quartiles q
WHERE l.Price < q.Q1 - (1.5 * (q.Q3 - q.Q1)) OR l.Price > q.Q3 + (1.5 * (q.Q3 - q.Q1));


-- -------------------------------------------------------------------
-- horizontal/vertical histograms in sql
-- -------------------------------------------------------------------
SELECT t.buckets,REPEAT('|',COUNT(*)/5) FROM (SELECT price, 
CASE 
	WHEN price BETWEEN 0 AND 25000 THEN '0-25K'
    WHEN price BETWEEN 25001 AND 50000 THEN '25K-50K'
    WHEN price BETWEEN 50001 AND 75000 THEN '50K-75K'
    WHEN price BETWEEN 75001 AND 100000 THEN '75K-100K'
	ELSE '>100K'
END AS 'buckets'
FROM laptopu) t
GROUP BY t.buckets;


-- -------------------------------------------------------------------
-- Working with categorical columns
-- -------------------------------------------------------------------
SELECT Company,COUNT(Company) FROM laptopu
GROUP BY Company
ORDER BY COUNT(Company) DESC;

SELECT TypeName,COUNT(TypeName) FROM laptopu
GROUP BY TypeName
ORDER BY COUNT(TypeName) DESC;

SELECT cpu_brand,COUNT(cpu_brand) FROM laptopu
GROUP BY cpu_brand
ORDER BY COUNT(cpu_brand) DESC;

SELECT cpu_name,COUNT(cpu_name) FROM laptopu
GROUP BY cpu_name
ORDER BY COUNT(cpu_name) DESC;

SELECT memory_type,COUNT(memory_type) FROM laptopu
GROUP BY memory_type
ORDER BY COUNT(memory_type) DESC;

SELECT gpu_brand,COUNT(gpu_brand) FROM laptopu
GROUP BY gpu_brand
ORDER BY COUNT(gpu_brand) DESC;

SELECT OpSys,COUNT(OpSys) FROM laptopu
GROUP BY OpSys
ORDER BY COUNT(OpSys) DESC;


-- -------------------------------------------------------------------
-- touchscreen analysis in different-different brands
-- -------------------------------------------------------------------
SELECT Company,
SUM(CASE WHEN touchscreen = 1 THEN 1 ELSE 0 END) AS 'Touchscreen_yes',
SUM(CASE WHEN touchscreen = 0 THEN 1 ELSE 0 END) AS 'Touchscreen_no'
FROM laptopu
GROUP BY Company;


-- -------------------------------------------------------------------
-- numerical - numerical columns analysis
-- side by side 8 number analysis
-- -------------------------------------------------------------------
WITH RankedData AS (
    SELECT 
        Inches, resolution_width, resolution_height, touchscreen, 
        cpu_speed, Ram, primary_storage, secondary_storage, Weight, Price,
        ROW_NUMBER() OVER (ORDER BY Inches) AS r_Inches,
        ROW_NUMBER() OVER (ORDER BY resolution_width) AS r_width,
        ROW_NUMBER() OVER (ORDER BY resolution_height) AS r_height,
        ROW_NUMBER() OVER (ORDER BY touchscreen) AS r_touchscreen,
        ROW_NUMBER() OVER (ORDER BY cpu_speed) AS r_cpu_speed,
        ROW_NUMBER() OVER (ORDER BY Ram) AS r_Ram,
        ROW_NUMBER() OVER (ORDER BY primary_storage) AS r_p_storage,
        ROW_NUMBER() OVER (ORDER BY secondary_storage) AS r_s_storage,
        ROW_NUMBER() OVER (ORDER BY Weight) AS r_Weight,
        ROW_NUMBER() OVER (ORDER BY Price) AS r_Price,
        COUNT(*) OVER () AS total_count
    FROM laptopu
)
SELECT 
    'count' AS metric,
    COUNT(Inches) AS Inches, COUNT(resolution_width) AS resolution_width, 
    COUNT(resolution_height) AS resolution_height, COUNT(touchscreen) AS touchscreen, 
    COUNT(cpu_speed) AS cpu_speed, COUNT(Ram) AS Ram, 
    COUNT(primary_storage) AS primary_storage, COUNT(secondary_storage) AS secondary_storage, 
    COUNT(Weight) AS Weight, COUNT(Price) AS Price
FROM laptopu
UNION ALL
SELECT 
    'min' AS metric,
    MIN(Inches), MIN(resolution_width), MIN(resolution_height), MIN(touchscreen),
    MIN(cpu_speed), MIN(Ram), MIN(primary_storage), MIN(secondary_storage),
    MIN(Weight), MIN(Price)
FROM laptopu
UNION ALL
SELECT 
    'max' AS metric,
    MAX(Inches), MAX(resolution_width), MAX(resolution_height), MAX(touchscreen),
    MAX(cpu_speed), MAX(Ram), MAX(primary_storage), MAX(secondary_storage),
    MAX(Weight), MAX(Price)
FROM laptopu
UNION ALL
SELECT 
    'mean' AS metric,
    ROUND(AVG(Inches), 2), ROUND(AVG(resolution_width), 2), 
    ROUND(AVG(resolution_height), 2), ROUND(AVG(touchscreen), 2), 
    ROUND(AVG(cpu_speed), 2), ROUND(AVG(Ram), 2), 
    ROUND(AVG(primary_storage), 2), ROUND(AVG(secondary_storage), 2), 
    ROUND(AVG(Weight), 2), ROUND(AVG(Price), 2)
FROM laptopu
UNION ALL
SELECT 
    'std' AS metric,
    ROUND(STD(Inches), 2), ROUND(STD(resolution_width), 2), 
    ROUND(STD(resolution_height), 2), ROUND(STD(touchscreen), 2), 
    ROUND(STD(cpu_speed), 2), ROUND(STD(Ram), 2), 
    ROUND(STD(primary_storage), 2), ROUND(STD(secondary_storage), 2), 
    ROUND(STD(Weight), 2), ROUND(STD(Price), 2)
FROM laptopu
UNION ALL
SELECT 
    'q1' AS metric,
    MAX(CASE WHEN r_Inches = ROUND(0.25 * total_count) THEN Inches END),
    MAX(CASE WHEN r_width = ROUND(0.25 * total_count) THEN resolution_width END),
    MAX(CASE WHEN r_height = ROUND(0.25 * total_count) THEN resolution_height END),
    MAX(CASE WHEN r_touchscreen = ROUND(0.25 * total_count) THEN touchscreen END),
    MAX(CASE WHEN r_cpu_speed = ROUND(0.25 * total_count) THEN cpu_speed END),
    MAX(CASE WHEN r_Ram = ROUND(0.25 * total_count) THEN Ram END),
    MAX(CASE WHEN r_p_storage = ROUND(0.25 * total_count) THEN primary_storage END),
    MAX(CASE WHEN r_s_storage = ROUND(0.25 * total_count) THEN secondary_storage END),
    MAX(CASE WHEN r_Weight = ROUND(0.25 * total_count) THEN Weight END),
    MAX(CASE WHEN r_Price = ROUND(0.25 * total_count) THEN Price END)
FROM RankedData
UNION ALL
SELECT 
    'q2 (median)' AS metric,
    MAX(CASE WHEN r_Inches = ROUND(0.50 * total_count) THEN Inches END),
    MAX(CASE WHEN r_width = ROUND(0.50 * total_count) THEN resolution_width END),
    MAX(CASE WHEN r_height = ROUND(0.50 * total_count) THEN resolution_height END),
    MAX(CASE WHEN r_touchscreen = ROUND(0.50 * total_count) THEN touchscreen END),
    MAX(CASE WHEN r_cpu_speed = ROUND(0.50 * total_count) THEN cpu_speed END),
    MAX(CASE WHEN r_Ram = ROUND(0.50 * total_count) THEN Ram END),
    MAX(CASE WHEN r_p_storage = ROUND(0.50 * total_count) THEN primary_storage END),
    MAX(CASE WHEN r_s_storage = ROUND(0.50 * total_count) THEN secondary_storage END),
    MAX(CASE WHEN r_Weight = ROUND(0.50 * total_count) THEN Weight END),
    MAX(CASE WHEN r_Price = ROUND(0.50 * total_count) THEN Price END)
FROM RankedData
UNION ALL
SELECT 
    'q3' AS metric,
    MAX(CASE WHEN r_Inches = ROUND(0.75 * total_count) THEN Inches END),
    MAX(CASE WHEN r_width = ROUND(0.75 * total_count) THEN resolution_width END),
    MAX(CASE WHEN r_height = ROUND(0.75 * total_count) THEN resolution_height END),
    MAX(CASE WHEN r_touchscreen = ROUND(0.75 * total_count) THEN touchscreen END),
    MAX(CASE WHEN r_cpu_speed = ROUND(0.75 * total_count) THEN cpu_speed END),
    MAX(CASE WHEN r_Ram = ROUND(0.75 * total_count) THEN Ram END),
    MAX(CASE WHEN r_p_storage = ROUND(0.75 * total_count) THEN primary_storage END),
    MAX(CASE WHEN r_s_storage = ROUND(0.75 * total_count) THEN secondary_storage END),
    MAX(CASE WHEN r_Weight = ROUND(0.75 * total_count) THEN Weight END),
    MAX(CASE WHEN r_Price = ROUND(0.75 * total_count) THEN Price END)
FROM RankedData;


-- -------------------------------------------------------------------
-- Calculating correlation between key features
-- -------------------------------------------------------------------
SELECT 
    'Price vs Ram' AS pair,
    ROUND((COUNT(*) * SUM(Ram * Price) - SUM(Ram) * SUM(Price)) / 
    (SQRT(COUNT(*) * SUM(Ram * Ram) - POWER(SUM(Ram), 2)) * SQRT(COUNT(*) * SUM(Price * Price) - POWER(SUM(Price), 2))), 4) AS correlation
FROM laptopu
UNION ALL
SELECT 
    'Price vs Inches' AS pair,
    ROUND((COUNT(*) * SUM(Inches * Price) - SUM(Inches) * SUM(Price)) / 
    (SQRT(COUNT(*) * SUM(Inches * Inches) - POWER(SUM(Inches), 2)) * SQRT(COUNT(*) * SUM(Price * Price) - POWER(SUM(Price), 2))), 4)
FROM laptopu
UNION ALL
SELECT 
    'Price vs Weight' AS pair,
    ROUND((COUNT(*) * SUM(Weight * Price) - SUM(Weight) * SUM(Price)) / 
    (SQRT(COUNT(*) * SUM(Weight * Weight) - POWER(SUM(Weight), 2)) * SQRT(COUNT(*) * SUM(Price * Price) - POWER(SUM(Price), 2))), 4)
FROM laptopu
UNION ALL
SELECT 
    'Price vs cpu_speed' AS pair,
    ROUND((COUNT(*) * SUM(cpu_speed * Price) - SUM(cpu_speed) * SUM(Price)) / 
    (SQRT(COUNT(*) * SUM(cpu_speed * cpu_speed) - POWER(SUM(cpu_speed), 2)) * SQRT(COUNT(*) * SUM(Price * Price) - POWER(SUM(Price), 2))), 4)
FROM laptopu
UNION ALL
SELECT 
    'Price vs primary_storage' AS pair,
    ROUND((COUNT(*) * SUM(primary_storage * Price) - SUM(primary_storage) * SUM(Price)) / 
    (SQRT(COUNT(*) * SUM(primary_storage * primary_storage) - POWER(SUM(primary_storage), 2)) * SQRT(COUNT(*) * SUM(Price * Price) - POWER(SUM(Price), 2))), 4)
FROM laptopu;



-- -------------------------------------------------------------------
-- Categorical- Categorical analysis (contingency table)
-- -------------------------------------------------------------------

-- 1. Company vs TypeName Analysis
SELECT 
    Company,
    COUNT(CASE WHEN TypeName = 'Notebook' THEN 1 END) AS Notebook,
    COUNT(CASE WHEN TypeName = 'Gaming' THEN 1 END) AS Gaming,
    COUNT(CASE WHEN TypeName = 'Ultrabook' THEN 1 END) AS Ultrabook,
    COUNT(CASE WHEN TypeName = '2 in 1 Convertible' THEN 1 END) AS `2_in_1_Convertible`,
    COUNT(CASE WHEN TypeName = 'Workstation' THEN 1 END) AS Workstation,
    COUNT(CASE WHEN TypeName = 'Netbook' THEN 1 END) AS Netbook,
    COUNT(*) AS Total
FROM laptopu
GROUP BY Company
ORDER BY Total DESC;

-- 2. gpu_brand vs cpu_brand
SELECT 
    gpu_brand,
    COUNT(CASE WHEN cpu_brand = 'Intel' THEN 1 END) AS Intel_CPU,
    COUNT(CASE WHEN cpu_brand = 'AMD' THEN 1 END) AS AMD_CPU,
    COUNT(CASE WHEN cpu_brand = 'Samsung' THEN 1 END) AS Samsung_CPU,
    COUNT(*) AS Total
FROM laptopu
GROUP BY gpu_brand;

-- 3. TypeName vs OpSys
SELECT 
    TypeName,
    COUNT(CASE WHEN OpSys = 'windows' THEN 1 END) AS Windows,
    COUNT(CASE WHEN OpSys = 'macos' THEN 1 END) AS MacOS,
    COUNT(CASE WHEN OpSys = 'linux' THEN 1 END) AS Linux,
    COUNT(CASE WHEN OpSys = 'N/A' THEN 1 END) AS No_OS,
    COUNT(CASE WHEN OpSys = 'other' THEN 1 END) AS Other_OS,
    COUNT(*) AS Total
FROM laptopu
GROUP BY TypeName;


-- -------------------------------------------------------------------
-- Numerical-Categorical Analysis
-- Comparing distribution acroos different-different categories
-- -------------------------------------------------------------------

-- 1. Price vs TypeName Analysis
SELECT 
    TypeName,
    COUNT(Price) AS count,
    MIN(Price) AS min_price,
    MAX(Price) AS max_price,
    ROUND(AVG(Price), 2) AS mean_price,
    ROUND(STD(Price), 2) AS std_price,
    MAX(Price) - MIN(Price) AS price_range
FROM laptopu
GROUP BY TypeName
ORDER BY mean_price DESC;

-- 2. Price vs cpu_brand
SELECT 
    cpu_brand,
    COUNT(Price) AS count,
    MIN(Price) AS min_price,
    MAX(Price) AS max_price,
    ROUND(AVG(Price), 2) AS mean_price,
    ROUND(STD(Price), 2) AS std_price,
    MAX(Price) - MIN(Price) AS price_range
FROM laptopu
GROUP BY cpu_brand
ORDER BY mean_price DESC;

-- 3. Price vs memory_type
SELECT 
    memory_type,
    COUNT(Price) AS count,
    MIN(Price) AS min_price,
    MAX(Price) AS max_price,
    ROUND(AVG(Price), 2) AS mean_price,
    ROUND(STD(Price), 2) AS std_price,
    MAX(Price) - MIN(Price) AS price_range
FROM laptopu
GROUP BY memory_type
ORDER BY mean_price DESC;

-- 4. Price vs gpu_brand
SELECT 
    gpu_brand,
    COUNT(Price) AS count,
    MIN(Price) AS min_price,
    MAX(Price) AS max_price,
    ROUND(AVG(Price), 2) AS mean_price,
    ROUND(STD(Price), 2) AS std_price,
    MAX(Price) - MIN(Price) AS price_range
FROM laptopu
GROUP BY gpu_brand
ORDER BY mean_price DESC;

-- 5. Price vs OpSys
SELECT 
    OpSys,
    COUNT(Price) AS count,
    MIN(Price) AS min_price,
    MAX(Price) AS max_price,
    ROUND(AVG(Price), 2) AS mean_price,
    ROUND(STD(Price), 2) AS std_price,
    MAX(Price) - MIN(Price) AS price_range
FROM laptopu
GROUP BY OpSys
ORDER BY mean_price DESC;


-- -------------------------------------------------------------
-- Missing value treatment
-- -------------------------------------------------------------
SELECT idx FROM laptopu
WHERE memory_type IS NULL;

UPDATE laptopu 
SET 
    memory_type = 'HDD',
    primary_storage = 1024
WHERE memory_type IS NULL;
                    

-- --------------------------------------------------------------------------
-- Feature Engineering - creating ppi column using resolution width & height
-- --------------------------------------------------------------------------
ALTER TABLE laptopu
ADD COLUMN ppi INTEGER AFTER resolution_height;

UPDATE laptopu
SET ppi = ROUND(SQRT(POWER(resolution_width, 2) + POWER(resolution_height, 2)) / Inches);


-- -------------------------------------------------------------
-- One hot encoding
-- -------------------------------------------------------------

-- 1. Adding all binary columns for all values in categorical columns
ALTER TABLE laptopu
-- Company
ADD COLUMN company_apple TINYINT DEFAULT 0,
ADD COLUMN company_toshiba TINYINT DEFAULT 0,
ADD COLUMN company_hp TINYINT DEFAULT 0,
ADD COLUMN company_dell TINYINT DEFAULT 0,
ADD COLUMN company_lenovo TINYINT DEFAULT 0,
ADD COLUMN company_asus TINYINT DEFAULT 0,
ADD COLUMN company_xiaomi TINYINT DEFAULT 0,
ADD COLUMN company_acer TINYINT DEFAULT 0,
ADD COLUMN company_msi TINYINT DEFAULT 0,
ADD COLUMN company_huawei TINYINT DEFAULT 0,
ADD COLUMN company_microsoft TINYINT DEFAULT 0,
ADD COLUMN company_vero TINYINT DEFAULT 0,
ADD COLUMN company_razer TINYINT DEFAULT 0,
ADD COLUMN company_chuwi TINYINT DEFAULT 0,
ADD COLUMN company_mediacom TINYINT DEFAULT 0,
ADD COLUMN company_samsung TINYINT DEFAULT 0,
ADD COLUMN company_google TINYINT DEFAULT 0,
ADD COLUMN company_fujitsu TINYINT DEFAULT 0,
ADD COLUMN company_lg TINYINT DEFAULT 0,

-- TypeName
ADD COLUMN type_ultrabook TINYINT DEFAULT 0,
ADD COLUMN type_notebook TINYINT DEFAULT 0,
ADD COLUMN type_gaming TINYINT DEFAULT 0,
ADD COLUMN type_2_in_1 TINYINT DEFAULT 0,
ADD COLUMN type_workstation TINYINT DEFAULT 0,
ADD COLUMN type_netbook TINYINT DEFAULT 0,

-- OpSys
ADD COLUMN os_macos TINYINT DEFAULT 0,
ADD COLUMN os_windows TINYINT DEFAULT 0,
ADD COLUMN os_linux TINYINT DEFAULT 0,
ADD COLUMN os_other TINYINT DEFAULT 0,

-- cpu_brand
ADD COLUMN cpu_intel TINYINT DEFAULT 0,
ADD COLUMN cpu_amd TINYINT DEFAULT 0,
ADD COLUMN cpu_samsung TINYINT DEFAULT 0,

-- gpu_brand
ADD COLUMN gpu_intel TINYINT DEFAULT 0,
ADD COLUMN gpu_amd TINYINT DEFAULT 0,
ADD COLUMN gpu_nvidia TINYINT DEFAULT 0,
ADD COLUMN gpu_arm TINYINT DEFAULT 0,

-- memory_type
ADD COLUMN mem_ssd TINYINT DEFAULT 0,
ADD COLUMN mem_hdd TINYINT DEFAULT 0,
ADD COLUMN mem_hybrid TINYINT DEFAULT 0,
ADD COLUMN mem_flash_storage TINYINT DEFAULT 0;


-- 2. populating encoded column values
UPDATE laptopu
SET 
    -- Company
    company_apple = CASE WHEN Company = 'Apple' THEN 1 ELSE 0 END,
    company_toshiba = CASE WHEN Company = 'Toshiba' THEN 1 ELSE 0 END,
    company_hp = CASE WHEN Company = 'HP' THEN 1 ELSE 0 END,
    company_dell = CASE WHEN Company = 'Dell' THEN 1 ELSE 0 END,
    company_lenovo = CASE WHEN Company = 'Lenovo' THEN 1 ELSE 0 END,
    company_asus = CASE WHEN Company = 'Asus' THEN 1 ELSE 0 END,
    company_xiaomi = CASE WHEN Company = 'Xiaomi' THEN 1 ELSE 0 END,
    company_acer = CASE WHEN Company = 'Acer' THEN 1 ELSE 0 END,
    company_msi = CASE WHEN Company = 'MSI' THEN 1 ELSE 0 END,
    company_huawei = CASE WHEN Company = 'Huawei' THEN 1 ELSE 0 END,
    company_microsoft = CASE WHEN Company = 'Microsoft' THEN 1 ELSE 0 END,
    company_vero = CASE WHEN Company = 'Vero' THEN 1 ELSE 0 END,
    company_razer = CASE WHEN Company = 'Razer' THEN 1 ELSE 0 END,
    company_chuwi = CASE WHEN Company = 'Chuwi' THEN 1 ELSE 0 END,
    company_mediacom = CASE WHEN Company = 'Mediacom' THEN 1 ELSE 0 END,
    company_samsung = CASE WHEN Company = 'Samsung' THEN 1 ELSE 0 END,
    company_google = CASE WHEN Company = 'Google' THEN 1 ELSE 0 END,
    company_fujitsu = CASE WHEN Company = 'Fujitsu' THEN 1 ELSE 0 END,
    company_lg = CASE WHEN Company = 'LG' THEN 1 ELSE 0 END,

    -- TypeName
    type_ultrabook = CASE WHEN TypeName = 'Ultrabook' THEN 1 ELSE 0 END,
    type_notebook = CASE WHEN TypeName = 'Notebook' THEN 1 ELSE 0 END,
    type_gaming = CASE WHEN TypeName = 'Gaming' THEN 1 ELSE 0 END,
    type_2_in_1 = CASE WHEN TypeName = '2 in 1 Convertible' THEN 1 ELSE 0 END,
    type_workstation = CASE WHEN TypeName = 'Workstation' THEN 1 ELSE 0 END,
    type_netbook = CASE WHEN TypeName = 'Netbook' THEN 1 ELSE 0 END,

    -- OpSys
    os_macos = CASE WHEN OpSys = 'macos' THEN 1 ELSE 0 END,
    os_windows = CASE WHEN OpSys = 'windows' THEN 1 ELSE 0 END,
    os_linux = CASE WHEN OpSys = 'linux' THEN 1 ELSE 0 END,
    os_other = CASE WHEN OpSys = 'other' THEN 1 ELSE 0 END,

    -- cpu_brand
    cpu_intel = CASE WHEN cpu_brand = 'Intel' THEN 1 ELSE 0 END,
    cpu_amd = CASE WHEN cpu_brand = 'AMD' THEN 1 ELSE 0 END,
    cpu_samsung = CASE WHEN cpu_brand = 'Samsung' THEN 1 ELSE 0 END,

    -- gpu_brand
    gpu_intel = CASE WHEN gpu_brand = 'Intel' THEN 1 ELSE 0 END,
    gpu_amd = CASE WHEN gpu_brand = 'AMD' THEN 1 ELSE 0 END,
    gpu_nvidia = CASE WHEN gpu_brand = 'Nvidia' THEN 1 ELSE 0 END,
    gpu_arm = CASE WHEN gpu_brand = 'ARM' THEN 1 ELSE 0 END,

    -- memory_type
    mem_ssd = CASE WHEN memory_type = 'SSD' THEN 1 ELSE 0 END,
    mem_hdd = CASE WHEN memory_type = 'HDD' THEN 1 ELSE 0 END,
    mem_hybrid = CASE WHEN memory_type = 'Hybrid' THEN 1 ELSE 0 END,
    mem_flash_storage = CASE WHEN memory_type = 'Flash Storage' THEN 1 ELSE 0 END;
    
    
    

-- --------------------------------------------------------------------
-- NOTE: DUMMY VARIABLE TRAP (FOR MACHINE LEARNING)
-- --------------------------------------------------------------------
--  If you want to use this dataset(with encoded values) for linear ML models (Linear/Logistic Regression):
--  1. To avoid perfect multicollinearity (Dummy Variable Trap), drop ONE dummy column 
--     per categorical feature to serve as the baseline reference.
--  2. Tree-based algorithms (Decision Trees, Random Forest, XGBoost) do NOT require 
--     dropping any columns, so you can use all one-hot encoded fields directly.



-- -------- This is all my work of EDA on this dataset using SQL -----------