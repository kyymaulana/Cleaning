DROP TABLE messy_employee

CREATE TABLE messy_employee_staging (
    employee_id TEXT,
    first_name TEXT,
    last_name TEXT,
    age TEXT,
    department_region TEXT,
    status TEXT,
    join_date TEXT,
    salary TEXT,
    email TEXT,
    phone TEXT,
    performance_score TEXT,
    remote_work TEXT
);


SELECT * FROM messy_employee_staging 

SELECT *,
ROW_NUMBER() OVER(PARTITION BY employee_id,first_name,age,department_region) AS rn
FROM messy_employee_staging


WITH duplikat AS (
SELECT *,
ROW_NUMBER() OVER(PARTITION BY employee_id,first_name,age,department_region) AS rn
FROM messy_employee_staging
)
SELECT * FROM duplikat
WHERE rn >1


UPDATE messy_employee_staging
SET 
    first_name = INITCAP(TRIM(first_name)),
    last_name  = INITCAP(TRIM(last_name));


SELECT 
	AVG(age) AS rata_rata,
	PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY age)
	FROM messy_employee_staging
	WHERE age IS NOT NULL


ALTER TABLE messy_employee_staging ALTER COLUMN age SET DATA TYPE VARCHAR(25)


SELECT age FROM messy_employee_staging
WHERE age = ''

UPDATE messy_employee_staging SET age = NULL
WHERE age = ''

ALTER TABLE messy_employee_staging
ALTER COLUMN age TYPE INT
USING age::INT;


WITH median AS (
	SELECT
	PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY age) AS median_age
	FROM messy_employee_staging
	WHERE age IS NOT NULL
)
UPDATE messy_employee_staging
SET age = median.median_age
FROM median
WHERE age IS NULL

UPDATE messy_employee_staging SET join_date =
TO_DATE(join_date,'%mm/%dd/%YYYY')

ALTER TABLE messy_employee_staging ALTER COLUMN join_date TYPE DATE USING join_date::DATE
SELECT department_region,salary FROM messy_employee_staging
WHERE salary = 'N/A'

UPDATE messy_employee_staging SET salary = NULL
WHERE salary = 'N/A'

WITH salary_median AS(
	SELECT 
	department_region,
	PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY salary::NUMERIC)AS gaji_tengah
	FROM messy_employee_staging
	WHERE salary IS NOT NULL
	GROUP BY department_region
)
UPDATE messy_employee_staging AS e
SET salary = s.gaji_tengah
FROM salary_median AS s
WHERE e.department_region = s.department_region
AND e.salary IS NULL


ALTER TABLE messy_employee_staging ALTER COLUMN salary TYPE NUMERIC USING salary::NUMERIC

SELECT performance_score FROM messy_employee_staging
WHERE performance_score = ''


UPDATE messy_employee_staging SET phone = REPLACE(phone,'-','')
UPDATE  messy_employee_staging SET phone = '08' || phone;

ALTER TABLE messy_employee_staging ALTER COLUMN email SET DATA TYPE VARCHAR(50)
ALTER TABLE messy_employee_staging
ADD CONSTRAINT pk_employee PRIMARY KEY (employee_id);

ALTER TABLE messy_employee_staging
ALTER COLUMN remote_work TYPE BOOLEAN
USING remote_work::BOOLEAN;

CREATE TYPE performance_enum AS ENUM ('Good', 'Average', 'Poor', 'Excellent');

ALTER TABLE messy_employee_staging
ALTER COLUMN performance_score TYPE performance_enum
USING performance_score::performance_enum;


