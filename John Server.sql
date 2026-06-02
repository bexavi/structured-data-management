SELECT * FROM address;

UPDATE address SET city = 'New York' WHERE name = 'Gerard McGrath';

SELECT * FROM guest;

SELECT * FROM Guest_Only_v;  -- ✅ Works
SELECT * FROM guest;         -- ❌ Still blocked

SELECT "Name", "Last Name" FROM guest;