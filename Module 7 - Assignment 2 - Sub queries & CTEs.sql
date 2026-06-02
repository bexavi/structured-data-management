-- CTE Code
WITH Lowest_Airport AS (
    SELECT faa, name, alt
    FROM airports
    WHERE lat BETWEEN 35 AND 43
      AND lon BETWEEN -124 AND -120
      AND faa IN (SELECT DISTINCT dest FROM flights) 
    ORDER BY alt ASC
    LIMIT 1
),
Hottest_Day AS (
    SELECT year, month, day, temp
    FROM weather
    WHERE year = 2013
      AND month = 5
      AND temp >= (SELECT MAX(temp) FROM weather WHERE year = 2013 AND month = 5) 
),
Flights_Hottest_Day AS (
    SELECT f.*
    FROM flights f
    WHERE EXISTS (
        SELECT 1
        FROM Hottest_Day h
        WHERE h.year = f.year
          AND h.month = f.month
          AND h.day = f.day
    )
)
SELECT 
    p.tailnum,
    air.name AS airline_name,
    a.name AS destination_airport,
    p.engine,
    p.engines,
    p.seats,
    p.type,
    ROUND(AVG(fh.arr_delay), 2) AS avg_plane_arr_delay,
    (SELECT ROUND(AVG(f.arr_delay), 2)
     FROM flights f
     WHERE f.dest = la.faa
       AND f.year = 2013
       AND f.month = 5) AS avg_all_planes_arr_delay
FROM Flights_Hottest_Day fh
JOIN planes p ON fh.tailnum = p.tailnum
JOIN airlines air ON fh.carrier = air.carrier
JOIN airports a ON fh.dest = a.faa
JOIN Lowest_Airport la ON fh.dest = la.faa
GROUP BY p.tailnum, air.name, a.name, p.engine, p.engines, p.seats, p.type, la.faa
ORDER BY p.tailnum;

-- SQL subquery
SELECT 
    p.tailnum,
    air.name AS airline_name,
    a.name AS destination_airport,
    p.engine,
    p.engines,
    p.seats,
    p.type,
    ROUND(AVG(f.arr_delay), 2) AS avg_plane_arr_delay,
    (SELECT ROUND(AVG(f.arr_delay), 2)
     FROM flights f
     WHERE f.dest = (SELECT faa 
                      FROM airports 
                      WHERE lat BETWEEN 35 AND 43
                        AND lon BETWEEN -124 AND -120
                        AND faa IN (SELECT DISTINCT dest FROM flights)
                      ORDER BY alt ASC
                      LIMIT 1)
       AND f.year = 2013
       AND f.month = 5) AS avg_all_planes_arr_delay
FROM flights f
JOIN planes p ON f.tailnum = p.tailnum
JOIN airlines air ON f.carrier = air.carrier
JOIN airports a ON f.dest = a.faa
WHERE f.dest = (SELECT faa 
                FROM airports 
                WHERE lat BETWEEN 35 AND 43
                  AND lon BETWEEN -124 AND -120
                  AND faa IN (SELECT DISTINCT dest FROM flights)
                ORDER BY alt ASC
                LIMIT 1)
AND f.year = 2013
AND f.month = 5
AND f.day IN (
    SELECT DISTINCT day 
    FROM weather 
    WHERE year = 2013 
      AND month = 5 
      AND temp >= (SELECT MAX(temp) FROM weather WHERE year = 2013 AND month = 5)
)
GROUP BY p.tailnum, air.name, a.name, p.engine, p.engines, p.seats, p.type
ORDER BY p.tailnum;
