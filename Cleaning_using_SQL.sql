USE campusx;

SELECT * FROM laptopu;

-- checking memory consumption
SELECT DATA_LENGTH/1024 FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'campusx'
AND TABLE_NAME = 'laptopu';
 -- Note - DATA_LENGTH tells about that memory, data is occupying in the ROM.
 -- DATA_LENGTH/1024 = in kb
 

-- drop non important columns
-- no column here to drop 


-- drop those rows that have fully null values
-- all values are null
SELECT * FROM laptopu
WHERE Company IS NULL AND TypeName IS NULL AND Inches IS NULL AND ScreenResolution IS NULL AND Cpu IS NULL 
AND Ram IS NULL AND Memory IS NULL AND Gpu IS NULL AND OpSys IS NULL AND WEIGHT IS NULL AND Price IS NULL;
 
-- changing Unnamed: 0 column name to idx
ALTER TABLE laptopu
RENAME COLUMN `Unnamed: 0` TO idx;

ALTER TABLE laptopu
DROP COLUMN idx;

ALTER TABLE laptopu
ADD COLUMN idx INT AUTO_INCREMENT PRIMARY KEY FIRST;


-- checking & droping duplicates
SELECT COUNT(*) FROM (SELECT Company, TypeName, Inches, ScreenResolution, Cpu, Ram, Memory, Gpu, OpSys, Weight, Price, MIN(idx)  FROM laptopu
GROUP BY Company, TypeName, Inches, ScreenResolution, Cpu, Ram, Memory, Gpu, OpSys, Weight, Price) t;

SELECT Company, TypeName, Inches, ScreenResolution, Cpu, Ram, Memory, Gpu, OpSys, Weight, Price, MIN(idx)  FROM laptopu
GROUP BY Company, TypeName, Inches, ScreenResolution, Cpu, Ram, Memory, Gpu, OpSys, Weight, Price;

SELECT * FROM laptopu
WHERE idx NOT IN (
    SELECT idx
    FROM (
        SELECT MIN(idx) AS idx
        FROM laptopu
        GROUP BY Company, TypeName, Inches, ScreenResolution,
                 Cpu, Ram, Memory, Gpu, OpSys, Weight, Price
    ) AS temp
);

DELETE FROM laptopu
WHERE idx NOT IN (
    SELECT idx
    FROM (
        SELECT MIN(idx) AS idx
        FROM laptopu
        GROUP BY Company, TypeName, Inches, ScreenResolution,
                 Cpu, Ram, Memory, Gpu, OpSys, Weight, Price
    ) AS temp
);
 
-- droping and adding index column bcz i deleted some duplicates rows
ALTER TABLE laptopu
DROP COLUMN idx;

ALTER TABLE laptopu
ADD COLUMN idx INT AUTO_INCREMENT PRIMARY KEY FIRST;


-- Working on categorical columns
SELECT DISTINCT(Company) FROM laptopu; 
SELECT DISTINCT(TypeName) FROM laptopu;
SELECT DISTINCT(ScreenResolution) FROM laptopu;

-- Working with numerical column
-- 1. changing inches column from text to decimal
ALTER TABLE laptopu MODIFY COLUMN Inches DECIMAL(10,1);

-- 2. changing ram column from text to int by removing GB
UPDATE laptopu
SET Ram = (SELECT REPLACE(RAM,'GB','')); 

ALTER TABLE laptopu MODIFY COLUMN Ram INTEGER;


-- 2. changing weight column from text to int by removing kg
UPDATE laptopu
SET Weight = (SELECT REPLACE(Weight,'kg','')); 

SELECT *
FROM laptopu
WHERE Weight = '' OR Weight IS NULL;

SELECT DISTINCT(Weight) FROM laptopu
ORDER BY Weight;

SELECT * FROM laptopu
WHERE Weight = '?';

UPDATE laptopu
SET Weight = 1.22
WHERE Weight = '?'; 

ALTER TABLE laptopu MODIFY COLUMN Weight DECIMAL(10,1);

-- 3. working with price column
UPDATE laptopu
SET Price = (SELECT ROUND(Price));

ALTER TABLE laptopu MODIFY COLUMN Price INTEGER;


-- 4. Working with operating system column
-- target by cleaning
-- 		mac
-- 		windows
-- 		linux
-- 		no os
-- 		Android & Chrome - in others category
SELECT OpSys,
CASE
    WHEN OpSys LIKE '%mac%' THEN 'macos'
    WHEN OpSys LIKE 'windows%' THEN 'windows'
    WHEN OpSys LIKE '%linux%' THEN 'linux'
    WHEN OpSys = 'No OS' THEN 'N/A'
    ELSE 'other'
END AS 'os_brand'
FROM laptopu;

UPDATE laptopu
SET OpSys = CASE
    WHEN OpSys LIKE '%mac%' THEN 'macos'
    WHEN OpSys LIKE 'windows%' THEN 'windows'
    WHEN OpSys LIKE '%linux%' THEN 'linux'
    WHEN OpSys = 'No OS' THEN 'N/A'
    ELSE 'other'
END;


-- 5. Working with GPU column
-- creating 2 columns - gpu_brand and gpu_name from gpu
ALTER TABLE laptopu
ADD COLUMN gpu_brand VARCHAR(255) AFTER Gpu,
ADD COLUMN gpu_name VARCHAR(255) AFTER gpu_brand;

UPDATE laptopu
SET gpu_brand = (SELECT SUBSTRING_INDEX(Gpu,' ',1));

UPDATE laptopu
SET gpu_name = (SELECT REPLACE(Gpu,gpu_brand,''));

UPDATE laptopu
SET gpu_name = (TRIM(gpu_name));

ALTER TABLE laptopu DROP COLUMN Gpu;


-- 6. Working with Cpu Column
ALTER TABLE laptopu
ADD COLUMN cpu_brand VARCHAR(255) AFTER Cpu,
ADD COLUMN cpu_name VARCHAR(255) AFTER cpu_brand,
ADD COLUMN cpu_speed DECIMAL(10,1) AFTER cpu_name;

UPDATE laptopu
SET cpu_brand = (SELECT SUBSTRING_INDEX(Cpu,' ',1));

UPDATE laptopu
SET cpu_speed = (SELECT CAST(REPLACE(SUBSTRING_INDEX(Cpu,' ',-1),'GHz','') AS DECIMAL(10,2)));

UPDATE laptopu
SET cpu_name = (SELECT TRIM(REPLACE(REPLACE(Cpu,cpu_brand,''),SUBSTRING_INDEX(REPLACE(Cpu,cpu_brand,''),' ',-1),'')));

ALTER TABLE laptopu DROP COLUMN Cpu;

-- 7. Working with cpu_name column
SELECT cpu_name,
SUBSTRING_INDEX(TRIM(cpu_name),' ',2)
FROM laptopu;

UPDATE laptopu
SET cpu_name = (SUBSTRING_INDEX(TRIM(cpu_name),' ',2));

SELECT DISTINCT(cpu_name) FROM laptopu;


-- 8. Working on screen resolution column
-- creating three more columns - resolution_width, resolution_height and touchscreen(yes/no)
SELECT ScreenResolution,
SUBSTRING_INDEX(SUBSTRING_INDEX(ScreenResolution,' ',-1),'x',1),
SUBSTRING_INDEX(SUBSTRING_INDEX(ScreenResolution,' ',-1),'x',-1)
FROM laptopu;

ALTER TABLE laptopu
ADD COLUMN resolution_width INTEGER AFTER ScreenResolution,
ADD COLUMN resolution_height INTEGER AFTER resolution_width;

UPDATE laptopu
SET resolution_width = SUBSTRING_INDEX(SUBSTRING_INDEX(ScreenResolution,' ',-1),'x',1),
resolution_height = SUBSTRING_INDEX(SUBSTRING_INDEX(ScreenResolution,' ',-1),'x',-1);

ALTER TABLE laptopu
ADD COLUMN touchscreen INTEGER AFTER resolution_height;

SELECT ScreenResolution LIKE '%Touch%' FROM laptopu;

UPDATE laptopu
SET touchscreen = (ScreenResolution LIKE '%Touch%');

ALTER TABLE laptopu DROP COLUMN ScreenResolution;


-- 9. Working with memory column
-- creating three more columns - type, primary_storage, secondary_storage
ALTER TABLE laptopu
ADD COLUMN memory_type VARCHAR(255) AFTER Memory,
ADD COLUMN primary_storage INTEGER AFTER memory_type,
ADD COLUMN secondary_storage INTEGER AFTER primary_storage;

SELECT Memory,
CASE
    WHEN Memory LIKE '%SSD%' AND Memory LIKE '%HDD%' THEN 'Hybrid'
    WHEN Memory LIKE '%SSD%' THEN 'SSD'
    WHEN Memory LIKE '%HDD%' THEN 'HDD'
    WHEN Memory LIKE '%Flash Storage%' THEN 'Flash Storage'
    WHEN Memory LIKE '%Hybrid%' THEN 'Hybrid'
    WHEN Memory LIKE '%Flash Storage%' AND Memory LIKE '%HDD%' THEN 'Hybrid'
    ELSE NULL
END AS 'memory_type'
FROM laptopu;

UPDATE laptopu
SET memory_type = CASE
    WHEN Memory LIKE '%SSD%' AND Memory LIKE '%HDD%' THEN 'Hybrid'
    WHEN Memory LIKE '%SSD%' THEN 'SSD'
    WHEN Memory LIKE '%HDD%' THEN 'HDD'
    WHEN Memory LIKE '%Flash Storage%' THEN 'Flash Storage'
    WHEN Memory LIKE '%Hybrid%' THEN 'Hybrid'
    WHEN Memory LIKE '%Flash Storage%' AND Memory LIKE '%HDD%' THEN 'Hybrid'
    ELSE NULL
END;

SELECT Memory,
REGEXP_SUBSTR(SUBSTRING_INDEX(Memory,'+',1),'[0-9]+'),
CASE WHEN Memory LIKE '%+%' THEN REGEXP_SUBSTR(SUBSTRING_INDEX(Memory,'+',-1),'[0-9]+') ELSE 0 END
FROM laptopu;

UPDATE laptopu
SET primary_storage = REGEXP_SUBSTR(SUBSTRING_INDEX(Memory,'+',1),'[0-9]+'),
secondary_storage = CASE WHEN Memory LIKE '%+%' THEN REGEXP_SUBSTR(SUBSTRING_INDEX(Memory,'+',-1),'[0-9]+') ELSE 0 END;

SELECT 
primary_storage,
CASE WHEN primary_storage <= 2 THEN primary_storage*1024 ELSE primary_storage END,
secondary_storage,
CASE WHEN secondary_storage <= 2 THEN secondary_storage*1024 ELSE secondary_storage END
FROM laptopu;

UPDATE laptopu
SET primary_storage = CASE WHEN primary_storage <= 2 THEN primary_storage*1024 ELSE primary_storage END,
secondary_storage = CASE WHEN secondary_storage <= 2 THEN secondary_storage*1024 ELSE secondary_storage END;

ALTER TABLE laptopu DROP COLUMN Memory;



-- ------- This is all my work of Data Cleaning on this dataset using SQL. -------------









 