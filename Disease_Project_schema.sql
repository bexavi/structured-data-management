-- PostgreSQL Schema for Disease OLTP Database

-- 1. Disease Type Table
CREATE TABLE disease_type (
  disease_type_code CHAR(5) PRIMARY KEY,
  disease_type_desc VARCHAR(1000) NOT NULL,
  exclusion_notes TEXT
);

-- 2. Disease Table
CREATE TABLE disease (
  disease_id SERIAL PRIMARY KEY,
  disease_name VARCHAR(100) NOT NULL,
  intensity_level_qty INT DEFAULT 1,
  disease_type_code CHAR(5) REFERENCES disease_type(disease_type_code),
  source_disease_code INT REFERENCES disease(disease_id)
);


-- 3. Race Table
CREATE TABLE race (
  race_code CHAR(5) PRIMARY KEY,
  race_description VARCHAR(100) NOT NULL
);

-- 4. Location Table
CREATE TABLE location (
  location_id SERIAL PRIMARY KEY,
  city_name VARCHAR(100) NOT NULL,
  state_province_name VARCHAR(100),
  country_name VARCHAR(100) NOT NULL,
  developing_flag CHAR(1) NOT NULL,
  wealth_rank_number INT
);

-- 5. Person Table
CREATE TABLE person (
  person_id SERIAL PRIMARY KEY,
  first_name VARCHAR(50),
  last_name VARCHAR(50) NOT NULL,
  gender CHAR(1) NOT NULL,
  primary_location_id INT REFERENCES location(location_id),
  race_code CHAR(5) REFERENCES race(race_code)
);

-- 6. Disease Patient Table
CREATE TABLE diseased_patient (
  person_id INT REFERENCES person(person_id),
  disease_id INT REFERENCES disease(disease_id),
  severity_value INT DEFAULT 1,
  start_date DATE NOT NULL,
  end_date DATE,
  PRIMARY KEY (person_id, disease_id)
);

-- 7. Medicine Table
CREATE TABLE medicine (
  medicine_id SERIAL PRIMARY KEY,
  name VARCHAR(250) NOT NULL,
  company VARCHAR(150),
  active_ingredient VARCHAR(150)
);
select * from medicine

-- 8. Indication Table
CREATE TABLE indication (
  medicine_id INT REFERENCES medicine(medicine_id),
  disease_id INT REFERENCES disease(disease_id),
  indication_date DATE,
  effectiveness_percent FLOAT,
  PRIMARY KEY (medicine_id, disease_id)
);

-- 9. Race Disease Propensity Table
CREATE TABLE race_disease_propensity (
  race_code CHAR(5) REFERENCES race(race_code),
  disease_id INT REFERENCES disease(disease_id),
  propensity_value INT,
  PRIMARY KEY (race_code, disease_id)
);

-------------------------------------------------------------------------------
------------------------------------------------------------------------------

-- Operational DML Queries  
-- 1. List all tables in the database
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public';

-- 2. Find diseases with a source_disease_code that does not exist in the disease table
SELECT d1.disease_name, d1.source_disease_code
FROM disease d1
LEFT JOIN disease d2 ON d1.source_disease_code = d2.disease_id
WHERE d1.source_disease_code IS NOT NULL AND d2.disease_id IS NULL;

-- 3. Count the number of persons for each gender
SELECT gender, COUNT(*) AS count
FROM person
GROUP BY gender;

-- 4. Update severity level
UPDATE diseased_patient
SET severity_value = 9
WHERE person_id = 1 AND disease_id = 3;

-- 5. Delete a disease (CASCADE would be enabled in full version)
DELETE FROM disease WHERE disease_id = 5;

-- 6. In original DDL 
FOREIGN KEY (disease_id) REFERENCES disease(disease_id) ON DELETE CASCADE


---------------------------------------------------------------------------
-------------- Sample Data Insert Scripts (20 rows total) ----------------
---------------------------------------------------------------------------

-- 1. Disease Type
INSERT INTO disease_type VALUES
('INF', 'Infectious Disease', NULL),
('CHN', 'Chronic Condition', NULL),
('GEN', 'Genetic Disorder', 'Exclude secondary mutations');

-- 2. Disease (10 entries)
INSERT INTO disease (disease_id, disease_name, intensity_level_qty, disease_type_cd, source_disease_cd) VALUES
(1, 'Influenza', 5, 'INF', NULL),
(2, 'Diabetes', 6, 'CHN', NULL),
(3, 'Sickle Cell', 7, 'GEN', NULL),
(4, 'Malaria', 8, 'INF', NULL),
(5, 'Tuberculosis', 9, 'INF', NULL),
(6, 'COVID-19', 10, 'INF', NULL),
(7, 'Ebola', 9, 'INF', NULL),
(8, 'Hepatitis', 7, 'CHN', NULL),
(9, 'Asthma', 5, 'CHN', NULL),
(10, 'Hypertension', 6, 'CHN', NULL);

-- 3. Location (5 entries)
INSERT INTO location VALUES
(1, 'New York', 'NY', 'USA', 'N', 9),
(2, 'Lagos', 'Lagos', 'Nigeria', 'Y', 3),
(3, 'Delhi', 'Delhi', 'India', 'Y', 4),
(4, 'London', 'England', 'UK', 'N', 8),
(5, 'Rio', 'RJ', 'Brazil', 'Y', 5);

-- 4. Race (3 entries)
INSERT INTO race VALUES
('WHT', 'White'),
('BLK', 'Black'),
('ASN', 'Asian');

-- 5. Person (20 entries, sample)
INSERT INTO person VALUES
(1, 'John', 'Smith', 'M', 1, 'WHT'),
(2, 'Mary', 'Johnson', 'F', 2, 'BLK'),
(3, 'Alice', 'Williams', 'F', 3, 'ASN'),
(4, 'David', 'Brown', 'M', 4, 'WHT'),
(5, 'Sarah', 'Davis', 'F', 5, 'BLK'),
(6, 'James', 'Miller', 'M', 1, 'WHT'),
(7, 'Emma', 'Wilson', 'F', 2, 'ASN'),
(8, 'Michael', 'Moore', 'M', 3, 'BLK'),
(9, 'Olivia', 'Taylor', 'F', 4, 'WHT'),
(10, 'William', 'Anderson', 'M', 5, 'ASN'),
(11, 'Sophia', 'Thomas', 'F', 1, 'BLK'),
(12, 'Benjamin', 'Jackson', 'M', 2, 'WHT'),
(13, 'Ava', 'White', 'F', 3, 'ASN'),
(14, 'Henry', 'Harris', 'M', 4, 'WHT'),
(15, 'Isabella', 'Martin', 'F', 5, 'BLK'),
(16, 'Liam', 'Thompson', 'M', 1, 'ASN'),
(17, 'Mia', 'Garcia', 'F', 2, 'WHT'),
(18, 'Noah', 'Martinez', 'M', 3, 'BLK'),
(19, 'Charlotte', 'Robinson', 'F', 4, 'ASN'),
(20, 'Lucas', 'Clark', 'M', 5, 'WHT');
select * from diseased_patient
-- 6. Diseased Patient (20 entries, sample)
INSERT INTO diseased_patient VALUES
(1, 1, 5, '2023-01-10', '2023-01-20'),
(2, 3, 8, '2022-06-01', NULL),
(3, 4, 7, '2023-02-15', NULL),
(4, 2, 6, '2023-03-01', '2023-04-01'),
(5, 5, 9, '2022-10-10', NULL),
(6, 6, 4, '2022-12-12', '2023-01-10'),
(7, 7, 6, '2023-01-01', NULL),
(8, 8, 5, '2022-11-11', NULL),
(9, 9, 3, '2023-01-15', NULL),
(10, 10, 2, '2022-05-05', '2022-05-15'),
(11, 1, 7, '2023-02-02', NULL),
(12, 2, 6, '2022-06-06', NULL),
(13, 3, 7, '2022-07-07', '2022-07-20'),
(14, 4, 8, '2023-03-03', NULL),
(15, 5, 5, '2023-01-10', '2023-01-30'),
(16, 6, 4, '2022-10-20', NULL),
(17, 7, 6, '2022-08-18', NULL),
(18, 8, 6, '2023-04-01', NULL),
(19, 9, 4, '2023-01-20', '2023-02-10'),
(20, 10, 3, '2023-02-22', NULL);

-- 7. Medicine (10 entries)
INSERT INTO medicine VALUES
(1, 'Med1', 'HealthCorp', 'substance1'),
(2, 'Med2', 'PharmaOne', 'substance2'),
(3, 'Med3', 'MediPlus', 'substance3'),
(4, 'Med4', 'Wellness Inc.', 'substance4'),
(5, 'Med5', 'CareCo', 'substance5'),
(6, 'Med6', 'BioLabs', 'substance6'),
(7, 'Med7', 'HealX', 'substance7'),
(8, 'Med8', 'NovaPharma', 'substance8'),
(9, 'Med9', 'GlobalMeds', 'substance9'),
(10, 'Med10', 'LifeGen', 'substance10');

-- 8. Indication (15 entries)
INSERT INTO indication VALUES
(1, 1, '2023-01-11', 75.0),
(2, 2, '2023-02-01', 65.5),
(3, 3, '2023-01-15', 78.3),
(4, 4, '2022-12-20', 62.2),
(5, 5, '2023-02-10', 70.0),
(6, 6, '2023-03-01', 88.1),
(7, 7, '2023-01-25', 59.5),
(8, 8, '2022-11-30', 80.0),
(9, 9, '2023-04-01', 67.8),
(10, 10, '2023-01-05', 72.6),
(1, 2, '2023-01-20', 65.0),
(2, 4, '2023-02-14', 69.9),
(3, 5, '2023-03-12', 74.4),
(4, 6, '2023-01-30', 68.0),
(5, 7, '2023-03-22', 73.2);

-- 9. Race Disease Propensity (10 entries)
INSERT INTO race_disease_propensity VALUES
('WHT', 1, 4),
('BLK', 3, 9),
('ASN', 2, 6),
('BLK', 4, 8),
('WHT', 5, 3),
('ASN', 6, 5),
('WHT', 7, 7),
('BLK', 8, 6),
('ASN', 9, 4),
('BLK', 10, 7);