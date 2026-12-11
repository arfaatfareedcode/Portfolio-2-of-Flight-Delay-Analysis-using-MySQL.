create Database Flights_delays;
use flights_delays;
select * from airlines;
select   * from airports;
select * from flights;
-- Problem 1 -- Average departure delay per airline (non-cancelled flights)
SELECT a.airline_name, ROUND(AVG(f.dep_delay_min), 2) AS avg_dep_delay
FROM flights f
JOIN airlines a ON a.airline_id = f.airline_id
WHERE f.cancelled = 0
GROUP BY a.airline_id, a.airline_name
ORDER BY avg_dep_delay DESC;


select avg(dep_delay_min)
from flights
where cancelled = 0;
-- Problem 2 -- Data quality: find flights where origin_id equals dest_id and decide how to handle them.

select  flight_id,origin_id,dest_id
from flights
where origin_id = dest_id;

-- Problem 3 -- Load factor (passengers / seats) per airline
SELECT
    airlines.airline_id,
    airlines.airline_name,
    SUM(flights.passengers) AS total_passengers,
    SUM(flights.seats)      AS total_seats,
    ROUND(
        SUM(flights.passengers) * 100.0 / NULLIF(SUM(flights.seats), 0),
        2
    ) AS load_factor_pct
FROM flights
JOIN airlines
    ON airlines.airline_id = flights.airline_id
GROUP BY
    airlines.airline_id,
    airlines.airline_name
ORDER BY load_factor_pct DESC;


-- Problem 4 -- 10 busiest routes (origin to destination) and their average delay. 
select
origin_id,
dest_id,
count(*) AS Total_Flights,
round(avg(dep_delay_min),2) AS Average_Delay_Min
from flights
group by origin_id ,dest_id 
order by Total_Flights DESC
limit 10;

-- Problem 5 -- Delay by scheduled departure time bucket and the cancellation rate per month.
-- Problem 5(a): Delay by scheduled departure time bucket
SELECT
    CASE
        WHEN scheduled_dep_hour BETWEEN 5 AND 11 THEN 'Morning (05-11)'
        WHEN scheduled_dep_hour BETWEEN 12 AND 16 THEN 'Afternoon (12-16)'
        WHEN scheduled_dep_hour BETWEEN 17 AND 20 THEN 'Evening (17-20)'
        ELSE 'Night (21-04)'
    END AS time_bucket,
    COUNT(*)                     AS total_flights,
    ROUND(AVG(dep_delay_min), 2) AS avg_delay_minutes
FROM flights
WHERE cancelled = 0
  AND scheduled_dep_hour IS NOT NULL
GROUP BY time_bucket
ORDER BY avg_delay_minutes DESC;

-- Problem 5(b): Cancellation rate per month
SELECT
    DATE_FORMAT(flight_date, '%Y-%m') AS flight_month,
    COUNT(*)                          AS total_flights,
    SUM(cancelled = 1)                AS cancelled_flights,
    ROUND(SUM(cancelled = 1) * 100.0 / COUNT(*), 2) AS cancellation_rate_pct
FROM flights
GROUP BY flight_month
ORDER BY flight_month;

