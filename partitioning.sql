-- Table statistics
select schemaname, relname, n_live_tup, n_dead_tup
from pg_stat_user_tables
group by 1, 2, 3, 4
order by 3, 4 desc;

select min(boarding_time), max(boarding_time) from boarding_pass;

-- Partition by boarding time month

-- Create partitioned table
create table boarding_pass_parted
(
    pass_id        integer  not null,
    passenger_id   bigint,
    booking_leg_id bigint,
    seat           text,
    boarding_time  timestamp with time zone,
    precheck       boolean,
    update_ts      timestamp with time zone,
    primary key (pass_id, boarding_time)
)
    partition by range (boarding_time);

create table boarding_pass_parted_2024_05 partition of boarding_pass_parted
for values from ('2024-05-01 00:00:00+0'::timestamp with time zone) to ('(2024-05-31 23:59:59+0'::timestamp with time zone);

create table boarding_pass_parted_2024_06 partition of boarding_pass_parted
for values from ('2024-06-01 00:00:00+0'::timestamp with time zone) to ('2024-06-30 23:59:59+0'::timestamp with time zone);

create table boarding_pass_parted_2024_07 partition of boarding_pass_parted
for values from ('2024-07-01 00:00:00+0'::timestamp with time zone) to ('2024-07-31 23:59:59+0'::timestamp with time zone);

create table boarding_pass_parted_2024_08 partition of boarding_pass_parted
for values from ('2024-08-01 00:00:00+0'::timestamp with time zone) to ('2024-08-31 23:59:59+0'::timestamp with time zone);

-- Ingest data
insert into boarding_pass_parted(pass_id, passenger_id, booking_leg_id, seat, boarding_time, precheck, update_ts)
select pass_id, passenger_id, booking_leg_id, seat, boarding_time, precheck, update_ts from boarding_pass;

-- Test
-- Lookup in parted table
explain analyze
select * from boarding_pass_parted where boarding_time between '2024-05-28' and '2024-05-29';

-- Lookup in full table
explain analyze
select * from boarding_pass where boarding_time between '2024-05-28' and '2024-05-29';

-- Cleanup
drop table boarding_pass_parted_2024_05;
drop table boarding_pass_parted_2024_06;
drop table boarding_pass_parted_2024_07;
drop table boarding_pass_parted_2024_08;
drop table boarding_pass_parted;