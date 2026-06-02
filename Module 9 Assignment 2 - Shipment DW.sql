

-- Type 2 needs dates, current ind and unique code
create table port_dim (
port_dim_id integer primary key,
port_nbr integer,
port_name varchar(50),
port_state varchar(20),
total_trade_amt decimal(15),
effective_date date,
expiry_date date,
current_nbr integer);

insert into port_dim 
values (100, 1, 'Port of South Louisiana','Lousiana',
	   238585604,to_date('11-02-2022','MM-DD-YYYY'),
	   null,1);

insert into port_dim 
values (101, 2, 'Port of Houston','Texas',
	   229246833,to_date('11-02-2022','MM-DD-YYYY'),
	   null,1);
	   
insert into port_dim 
values (102, 3, 'Port of Newark','New Jersey',
	   123322644,to_date('11-02-2022','MM-DD-YYYY'),
	   null,1);
	   
select * from port_dim order by port_dim_id;

-- Looks good, now name changed to for 3 to 
-- Port of Newark and New York on 11/9

insert into port_dim 
values (103, 3, 'Port of Newark and New York','New Jersey',
	   123322644,to_date('11-09-2022','MM-DD-YYYY'),
	   null,1);
update port_dim set expiry_date = 
		to_date('11-08-2022','MM-DD-YYYY'), 
		current_nbr = 0 where port_dim_id = 102;
		
--delete from port_dim where port_dim_id = 104;
select * from port_dim order by port_dim_id;

-- current rows only
select * from port_dim 
where current_nbr = 1
order by port_dim_id;

-- State changes a week later
insert into port_dim 
values (104, 3, 'Port of Newark and New York','New York',
	   123322644,to_date('11-16-2022','MM-DD-YYYY'),
	   null,1);
update port_dim set expiry_date = 
		to_date('11-15-2022','MM-DD-YYYY'), 
		current_nbr = 0 where port_dim_id = 103;
		
select * from port_dim order by port_dim_id;

-- current rows only
select * from port_dim 
where current_nbr = 1
order by port_dim_id;

-- Fact tables will point to the appropriate row, so 
-- it gets data 'as was' at time of reporting.
select port_name, port_state from port_dim where port_dim_id in (102, 103, 104)
order by port_dim_id;
-- What if always want current - Say fact points to original
-- Newark port but you want current.  Fact will have 102
select c.port_name, c.port_state,c.current_nbr 
from port_dim c, port_dim o
where o.port_dim_id = 102 -- this comes from fact
and o.port_nbr = c.port_nbr -- what is in common
and c.current_nbr = 1;

-- What if we wanted at as of specific date, say 11/11
select sd.port_name, sd.port_state,
sd.effective_date, sd.expiry_date, sd.current_nbr
from port_dim sd, port_dim o
where o.port_dim_id = 102 -- this comes from fact
and o.port_nbr = sd.port_nbr -- what is in common
and sd.effective_date <= 
to_date('11-11-2022', 'MM-DD-YYYY')
and 
coalesce(sd.expiry_date,
to_date('12-31-9999','MM-DD-YYYY'))
>= to_date('11-11-2022', 'MM-DD-YYYY');

-- original - one way
select fp.port_name, fp.port_state,
fp.effective_date, fp.expiry_date, fp.current_nbr
from port_dim fp, port_dim f
where f.port_dim_id = 102 -- this comes from fact
and f.port_nbr = fp.port_nbr -- what is in common
order by fp.effective_date limit 1;

-- Start of Assignment

-- Dimension Tables
-- Time Dimension (dim_time) 
CREATE TABLE dim_time (
    time_id SERIAL PRIMARY KEY,
    full_date DATE,
    year INTEGER,
    quarter INTEGER,
    month INTEGER,
    day INTEGER,
    day_of_week VARCHAR(10)
);

-- Port Dimension (dim_port) - SCD Type 2

CREATE TABLE dim_port (
    port_id SERIAL PRIMARY KEY,
    port_nbr INTEGER,
    port_name VARCHAR(100),
    port_state VARCHAR(50),
    effective_date DATE,
    expiry_date DATE,
    current_flag BOOLEAN
);

-- Carrier Dimension (dim_carrier)

CREATE TABLE dim_carrier (
    carrier_id SERIAL PRIMARY KEY,
    carrier_name VARCHAR(100),
    carrier_type VARCHAR(50)
);

-- Product Dimension (dim_product)

CREATE TABLE dim_product (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100),
    product_category VARCHAR(50)
);

-- Fact Table (fact_shipments)

CREATE TABLE fact_shipments (
    shipment_id SERIAL PRIMARY KEY,
    shipment_date_id INTEGER REFERENCES dim_time(time_id),
    source_port_id INTEGER REFERENCES dim_port(port_id),
    destination_port_id INTEGER REFERENCES dim_port(port_id),
    carrier_id INTEGER REFERENCES dim_carrier(carrier_id),
    product_id INTEGER REFERENCES dim_product(product_id),
    shipment_weight DECIMAL(12,2),
    shipment_value DECIMAL(15,2),
    shipment_quantity INTEGER
);

-- DML (Data Manipulation Language) - Loading Data
-- Loading Dimension Data

INSERT INTO dim_time (full_date, year, quarter, month, day, day_of_week)
VALUES ('2024-03-01', 2024, 1, 3, 1, 'Friday');

INSERT INTO dim_port (port_nbr, port_name, port_state, effective_date, expiry_date, current_flag)
VALUES (1, 'Port of South Louisiana', 'Louisiana', '2024-03-01', NULL, TRUE);

INSERT INTO dim_carrier (carrier_name, carrier_type)
VALUES ('FedEx', 'Air Freight');

INSERT INTO dim_product (product_name, product_category)
VALUES ('Steel Pipes', 'Industrial Materials');

-- Loading fact table
INSERT INTO fact_shipments (shipment_date_id, source_port_id, destination_port_id, carrier_id, product_id, shipment_weight, shipment_value, shipment_quantity)
VALUES (1, 1, 1, 1, 1, 10000.50, 250000.00, 500);

select * from fact_shipments
--  Queries for Results
-- Retrieve all shipments with port details
SELECT f.shipment_id, t.full_date, sp.port_name AS source_port, dp.port_name AS destination_port, 
       c.carrier_name, p.product_name, f.shipment_weight, f.shipment_value
FROM fact_shipments f
JOIN dim_time t ON f.shipment_date_id = t.time_id
JOIN dim_port sp ON f.source_port_id = sp.port_id
JOIN dim_port dp ON f.destination_port_id = dp.port_id
JOIN dim_carrier c ON f.carrier_id = c.carrier_id
JOIN dim_product p ON f.product_id = p.product_id;

-- Get shipments from a specific port
SELECT f.shipment_id, t.full_date, sp.port_name AS source_port, f.shipment_value
FROM fact_shipments f
JOIN dim_time t ON f.shipment_date_id = t.time_id
JOIN dim_port sp ON f.source_port_id = sp.port_id
WHERE sp.port_name = 'Port of South Louisiana';


