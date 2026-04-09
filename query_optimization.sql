-- Table statistics
select schemaname, relname, n_live_tup, n_dead_tup
from pg_stat_user_tables
group by 1, 2, 3, 4
order by 3, 4 desc;

-- Block size
SELECT name, setting, short_desc, extra_desc FROM pg_settings WHERE name like '%block%' or short_desc LIKE '%block%';


-------------------------------------
-- Simple query for analyze
-------------------------------------
explain analyze
SELECT f.flight_no,
f.actual_departure,
count(passenger_id) passengers
FROM flight f
JOIN booking_leg bl ON bl.flight_id = f.flight_id
JOIN passenger p ON p.booking_id=bl.booking_id
WHERE f.departure_airport = 'JFK'
AND f.arrival_airport = 'ORD'
AND f.actual_departure BETWEEN '2024-05-26' AND '2024-05-31'
GROUP BY f.flight_id, f.actual_departure;


-------------------------------------
-- Search for passenger
-------------------------------------
explain analyze
select
    *
from
    passenger
where
    last_name = 'Johnson'
  and
    update_ts > '2024-10-23 07:50:00';

create index passenger_last_name_idx on passenger(last_name);

-- Search with column modification.
explain analyze
select * from passenger where lower(last_name) = 'johnson';


create index passenger_last_name_lower_idx on passenger(lower(last_name));

-- Column modification
explain analyze
SELECT * FROM flight
WHERE coalesce(actual_departure, scheduled_departure)
BETWEEN '2024-11-25' AND '2024-11-25';

explain analyze
SELECT * FROM flight
WHERE (actual_departure is null and scheduled_departure BETWEEN '2024-11-25' AND '2024-11-25')
OR (actual_departure BETWEEN '2024-11-25' AND '2024-11-25') ;

create index flight_actual_dep_idx on flight(actual_departure);
create index flight_scheduled_dep_idx on flight(scheduled_departure);

-- Partial index
create index passenger_partial_last_name_idx on passenger(last_name) where update_ts > '2024-10-23 07:50:00';

drop index passenger_partial_last_name_idx;
drop index passenger_last_name_idx;

-- like
explain analyze
select * from passenger where lower(last_name) like 'john%';

CREATE INDEX passenger_last_name_lower_pattern
ON passenger (lower(last_name) text_pattern_ops);

drop index passenger_last_name_lower_pattern;

-- Composite index
explain analyze
SELECT scheduled_departure ,
scheduled_arrival
FROM flight
WHERE departure_airport = 'ORD'
AND arrival_airport = 'JFK'
AND scheduled_arrival BETWEEN '2024-06-03' AND '2026-06-04';

CREATE INDEX flight_depart_arr_sched_dep_sched_arr_idx
ON flight (departure_airport,
arrival_airport,
scheduled_departure,
scheduled_arrival );
drop index flight_depart_arr_sched_dep_sched_arr_idx;

-- INCLUDE
explain analyze
SELECT departure_airport,
scheduled_departure,
scheduled_arrival
FROM flight
WHERE arrival_airport = 'JFK'
AND departure_airport ='ORD'
AND scheduled_departure BETWEEN '2024-06-03' AND '2026-06-04';

CREATE INDEX flight_depart_arr_sched_dep_inc_sched_arr_idx
ON flight (departure_airport,
arrival_airport,
scheduled_departure)
INCLUDE (scheduled_arrival);

drop index flight_depart_arr_sched_dep_inc_sched_arr_idx;

-------------------------------------
-- Optimizer picks seq scan or index scan depending on range
-------------------------------------
create index flight_scheduled_departure_idx on flight(scheduled_departure);

select min(scheduled_departure), max(scheduled_departure) from flight;

explain analyze
SELECT flight_no, departure_airport, arrival_airport
FROM flight
WHERE scheduled_departure BETWEEN '2024-05-15' AND '2024-11-30';

explain analyze
SELECT flight_no, departure_airport, arrival_airport
FROM flight
WHERE scheduled_departure BETWEEN '2024-05-15' AND '2024-06-30';

drop index flight_scheduled_departure_idx;

-------------------------------------
-- Paging
-------------------------------------
explain analyze
select
    *
from
    passenger
order by
    passenger_id
limit 100 offset 100000;

-- Cursor
explain analyze
select
    *
from
    passenger
where
    passenger_id > 100000
order by
    passenger_id limit 100;

