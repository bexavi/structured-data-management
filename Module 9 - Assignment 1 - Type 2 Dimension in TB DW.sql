/*select * from tb

create table tb_dw.country_dim (
country_id serial primary key,
country_name varchar(100));

insert into tb_dw.country_dim (country_name) values ('Test Country');
 

insert into tb_dw.country_dim (country_name)
values ('Another Test Country');
select * from tb_dw.country_dim;

delete from tb_dw.country_dim; --and check the sequence definition
select * from tb_dw.country_dim;

insert into tb_dw.country_dim (country_name)
(select distinct country from tb order by country);

select * from tb_dw.country_dim order by country_id;

create table tb_dw.gender_dim (
gender_id int GENERATED ALWAYS AS IDENTITY primary key,
gender_code char(1),
gender_desc varchar(10));

select distinct sex from tb;

insert into tb_dw.gender_dim (gender_code,gender_desc)
(select distinct upper(substr(sex,1,1)), initcap(sex)
from tb order by initcap(sex));

select * from tb_dw.gender_dim;

insert into tb_dw.gender_dim (gender_code,gender_desc)
values ('O','Other');

select year from tb

CREATE TABLE tb_dw.year_dim (
    year_id SERIAL PRIMARY KEY,
    year INT
);

INSERT INTO tb_dw.year_dim (year)
(SELECT DISTINCT year FROM tb ORDER BY year);

SELECT * FROM tb_dw.year_dim ORDER BY year_id;

CREATE TABLE tb_dw.tb_fact (
    country_id INT REFERENCES tb_dw.country_dim (country_id),
    year_id INT REFERENCES tb_dw.year_dim (year_id),
    gender_id INT REFERENCES tb_dw.gender_dim (gender_id),
    child_disease_amt INT,
    adult_disease_amt INT,
    elderly_disease_amt INT,
    PRIMARY KEY (country_id, year_id, gender_id)
);

INSERT INTO tb_dw.tb_fact
(SELECT c.country_id, y.year_id, g.gender_id, t.child, t.adult, t.elderly
FROM tb t, tb_dw.country_dim c, tb_dw.year_dim y, tb_dw.gender_dim g
WHERE t.country = c.country_name
AND t.year = y.year
AND LOWER(t.sex) = LOWER(g.gender_desc));

SELECT COUNT(*) FROM tb;
SELECT COUNT(*) FROM tb_dw.tb_fact;

SELECT * FROM tb_dw.tb_fact ORDER BY country_id, year_id, gender_id;

SELECT * FROM tb WHERE child IS NULL;

SELECT c.country_name, y.year, g.gender_code,
       f.child_disease_amt, f.adult_disease_amt, f.elderly_disease_amt
FROM tb_dw.tb_fact f, tb_dw.country_dim c,
     tb_dw.year_dim y, tb_dw.gender_dim g
WHERE f.country_id = c.country_id
  AND f.year_id = y.year_id
  AND f.gender_id = g.gender_id
ORDER BY c.country_name, y.year, g.gender_code;


SELECT c.country_name, y.year, g.gender_code,
       f.adult_disease_amt
FROM tb_dw.tb_fact f, tb_dw.country_dim c,
     tb_dw.year_dim y, tb_dw.gender_dim g
WHERE f.country_id = c.country_id
  AND f.year_id = y.year_id
  AND f.gender_id = g.gender_id
  AND c.country_id IN (40, 37, 64) -- Assuming these are the Central American country IDs
  AND y.year > 2000
  AND g.gender_code = 'F'
  AND EXISTS (SELECT 1
              FROM tb_dw.tb_fact m
              WHERE m.year_id = f.year_id
                AND m.country_id = f.country_id
                AND m.gender_id <> f.gender_id
                AND f.adult_disease_amt > m.adult_disease_amt)
ORDER BY c.country_name, y.year, g.gender_code;

SELECT c.country_name, y.year, g.gender_code,
       f.adult_disease_amt
FROM tb_dw.tb_fact f, tb_dw.country_dim c,
     tb_dw.year_dim y, tb_dw.gender_dim g
WHERE f.country_id IN (37, 64)
  AND f.country_id = c.country_id
  AND f.year_id = y.year_id
  AND f.gender_id = g.gender_id
  AND y.year > 2000
ORDER BY c.country_name, y.year, g.gender_code; */
-----------------------------------------------------------------------------------------------
-- Start of Assignment 

ALTER TABLE tb_dw.country_dim
ADD COLUMN country_code VARCHAR(2),
ADD COLUMN effective_date DATE,
ADD COLUMN expiry_date DATE,
ADD COLUMN is_current BOOLEAN;

UPDATE tb_dw.country_dim
SET country_code = 'NA',
    effective_date = '1900-01-01',
    expiry_date = NULL,
    is_current = TRUE;

-- Update DRC back to ZAIRE
UPDATE tb_dw.country_dim
SET country_name = 'Zaire',
	country_code = 'ZR'
WHERE country_name = 'Democratic Republic of the Congo' AND is_current = TRUE;

-- Close the old Zaire record
UPDATE tb_dw.country_dim
SET expiry_date = '2008-01-01',
    is_current = FALSE
WHERE country_code = 'ZR' AND is_current = TRUE;

-- Zaire to Democratic Republic of the Congo
INSERT INTO tb_dw.country_dim (country_name, country_code, effective_date, is_current)
VALUES ('Democratic Republic of the Congo', 'CD', '2008-01-02', TRUE);

select * from tb_dw.country_dim;

-- Close the old Swaziland record
UPDATE tb_dw.country_dim
SET expiry_date = '2008-01-01',
    is_current = FALSE
WHERE country_name = 'Swaziland' AND is_current = TRUE;

-- Swaziland to Eswatini
INSERT INTO tb_dw.country_dim (country_name, country_code, effective_date, expiry_date, is_current)
SELECT country_name, 'SZ', '1900-01-01', '2008-01-01', FALSE
FROM tb_dw.country_dim
WHERE country_name = 'Eswatini';


SELECT * FROM tb_dw.tb_fact;

-- Update fact table to reference new country records
UPDATE tb_dw.tb_fact
SET country_id = (SELECT country_id FROM tb_dw.country_dim 
                  WHERE country_code = 'CD' AND is_current = TRUE)
WHERE country_id IN (SELECT country_id FROM tb_dw.country_dim 
                     WHERE country_code = 'ZR' AND is_current = FALSE);

UPDATE tb_dw.tb_fact
SET country_id = (SELECT country_id FROM tb_dw.country_dim 
                  WHERE country_code = 'SZ' AND is_current = TRUE)
WHERE country_id IN (SELECT country_id FROM tb_dw.country_dim 
                     WHERE country_code = 'SZ' AND is_current = FALSE);

-- Query the current country names
SELECT * FROM tb_dw.country_dim 
WHERE is_current = FALSE;


-- Query historical records for a specific date (e.g., 2007-12-31)
SELECT * FROM tb_dw.country_dim 
WHERE '2007-12-31' 
BETWEEN effective_date 
AND COALESCE(expiry_date);


-- Query historical records for a specific country (Zaire/DRC)
SELECT * FROM tb_dw.country_dim 
WHERE country_code 
IN ('ZR', 'CD') 
ORDER BY effective_date;


-- Query historical records for Swaziland/Eswatini
SELECT * FROM tb_dw.country_dim 
WHERE country_code 
IN ('SZ')
ORDER BY effective_date;

-- Query to Check Updated Fact Table
SELECT f.country_id, f.year_id, f.gender_id, c.country_name, c.effective_date
FROM tb_dw.tb_fact f
JOIN tb_dw.country_dim c ON f.country_id = c.country_id
WHERE c.effective_date = '2008-01-02';

select * from tb_dw.tb_fact
