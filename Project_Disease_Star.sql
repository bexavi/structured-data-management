-- Star Schema for Disease Data Warehouse (Schema: dw)
-- 1. Time Dimension
CREATE TABLE dw.dim_time (
  date_key DATE PRIMARY KEY,
  year INT,
  quarter INT,
  month INT,
  day INT,
  weekday VARCHAR(10)
);

-- 2. Location Dimension
CREATE TABLE dw.dim_location (
  location_id INT PRIMARY KEY,
  city_name VARCHAR(100),
  state_province_name VARCHAR(100),
  country_name VARCHAR(100),
  developing_flag CHAR(1),
  wealth_rank_number INT
);

-- 3. Disease Dimension
CREATE TABLE dw.dim_disease (
  disease_id INT PRIMARY KEY,
  disease_name VARCHAR(100),
  intensity_level_qty INT,
  disease_type_cd CHAR(10)
);

-- 4. Patient Dimension
CREATE TABLE dw.dim_patient (
  person_id INT PRIMARY KEY,
  first_name VARCHAR(50),
  last_name VARCHAR(50),
  gender CHAR(1),
  race_cd CHAR(5)
);

-- 5. Medicine Dimension
CREATE TABLE dw.dim_medicine (
  medicine_id INT PRIMARY KEY,
  name VARCHAR(250),
  company VARCHAR(150),
  active_ingredient VARCHAR(150)
);
select * from dw.fact_disease_case
-- 6. Fact Table: Disease Case Fact
CREATE TABLE dw.fact_disease_case (
  fact_id SERIAL PRIMARY KEY,
  person_id INT REFERENCES dw.dim_patient(person_id),
  disease_id INT REFERENCES dw.dim_disease(disease_id),
  medicine_id INT REFERENCES dw.dim_medicine(medicine_id),
  location_id INT REFERENCES dw.dim_location(location_id),
  date_key DATE REFERENCES dw.dim_time(date_key),
  severity_value INT,
  effectiveness_percent FLOAT
);


-- SQL ETL 
--Load dw.dim_disease
INSERT INTO dw.dim_disease
SELECT disease_id, disease_name, intensity_level_qty, disease_type_code
FROM public.disease;

-- Load dw.dim_time
INSERT INTO dw.dim_time (date_key, year, quarter, month, day, weekday)
SELECT 
  DISTINCT start_date AS date_key,
  EXTRACT(YEAR FROM start_date) AS year,
  EXTRACT(QUARTER FROM start_date) AS quarter,
  EXTRACT(MONTH FROM start_date) AS month,
  EXTRACT(DAY FROM start_date) AS day,
  TO_CHAR(start_date, 'Day') AS weekday
FROM diseased_patient;

-- Load dw.dim_patient
INSERT INTO dw.dim_patient 
SELECT person_id, first_name, last_name, gender, race_cd
FROM public.person;

-- Load dw.dim_location
INSERT INTO dw.dim_location 
SELECT location_id, city_name, state_province_name, country_name, developing_flag, wealth_rank_number
FROM public.location;

-- Load dw.dim_medicine
INSERT INTO dw.dim_medicine 
SELECT medicine_id, name, company, active_ingredient
FROM public.medicine;

INSERT INTO dw.fact_disease_case (person_id, disease_id, medicine_id, location_id, date_key, severity_value, effectiveness_percent)
SELECT 
  dp.person_id,
  dp.disease_id,
  i.medicine_id,
  p.primary_location_id,
  dp.start_date,
  dp.severity_value,
  i.effectiveness_percent
FROM diseased_patient dp
JOIN person p ON dp.person_id = p.person_id
JOIN indication i ON dp.disease_id = i.disease_id;

--------------Analytical Questions & Queries---------------------------------
-- 1. **Top 5 Diseases by Patient Count**
SELECT dd.disease_name, COUNT(*) AS case_count
FROM dw.fact_disease_case fdc
JOIN dw.dim_disease dd ON fdc.disease_id = dd.disease_id
GROUP BY dd.disease_name
ORDER BY case_count DESC
LIMIT 5;


-- 2. **Average Medicine Effectiveness per Disease**
SELECT dd.disease_name, AVG(fdc.effectiveness_percent) AS avg_effectiveness
FROM dw.fact_disease_case fdc
JOIN dw.dim_disease dd ON fdc.disease_id = dd.disease_id
GROUP BY dd.disease_name;


-- 3. **Disease Cases by Country**
SELECT dl.country_name, COUNT(*) AS total_cases
FROM dw.fact_disease_case fdc
JOIN dw.dim_location dl ON fdc.location_id = dl.location_id
GROUP BY dl.country_name;


-- 4. **Year-over-Year Disease Trends**
SELECT dt.year, COUNT(*) AS case_volume
FROM dw.fact_disease_case fdc
JOIN dw.dim_time dt ON fdc.date_key = dt.date_key
GROUP BY dt.year
ORDER BY dt.year;


-- 5. **Disease Distribution by Race**
SELECT dp.race_cd, d.disease_name, COUNT(*) AS case_count
FROM dw.fact_disease_case fdc
JOIN dw.dim_patient dp ON fdc.person_id = dp.person_id
JOIN dw.dim_disease d ON fdc.disease_id = d.disease_id
GROUP BY dp.race_cd, d.disease_name;

-- 6. Patient Demographics:
SELECT p.Gender, r.Race_description, COUNT(*) AS Patient_Count
FROM Person p
JOIN Race r ON p.Race_Code = r.Race_Code
GROUP BY p.Gender, r.Race_description;
