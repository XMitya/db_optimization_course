create schema postgres_air;

-- Create tables
create table frequent_flyer
(
    frequent_flyer_id integer not null
        primary key,
    first_name        text                                                                                   not null,
    last_name         text                                                                                   not null,
    title             text                                                                                   not null,
    card_num          text                                                                                   not null,
    level             integer                                                                                not null,
    award_points      integer                                                                                not null,
    email             text                                                                                   not null,
    phone             text                                                                                   not null,
    update_ts         timestamp with time zone
);

create table account
(
    account_id        integer  not null
        primary key,
    login             text                                                                     not null,
    first_name        text                                                                     not null,
    last_name         text                                                                     not null,
    frequent_flyer_id integer,
    update_ts         timestamp with time zone
);

create table booking
(
    booking_id   bigint not null
        primary key,
    booking_ref  text   not null
        unique,
    booking_name text,
    account_id   integer,
    email        text   not null,
    phone        text   not null,
    update_ts    timestamp with time zone,
    price        numeric(7, 2)
);

create table passenger
(
    passenger_id integer  not null
        primary key,
    booking_id   integer                                                                      not null,
    booking_ref  text,
    passenger_no integer,
    first_name   text                                                                         not null,
    last_name    text                                                                         not null,
    account_id   integer,
    update_ts    timestamp with time zone,
    age          integer
);

create subscription postgres_air_sub
connection 'host=pg-master port=5432 dbname=master_db user=postgres password=postgres connect_timeout=10'
publication postgres_air_pub;

-- Disabling subscription
alter subscription postgres_air_sub disable;
alter subscription postgres_air_sub enable;

-- Table statistics
select schemaname, relname, n_live_tup, n_dead_tup
from pg_stat_user_tables
group by 1, 2, 3, 4
order by 3, 4 desc;

-- Cancel replication
drop subscription postgres_air_sub;

drop table frequent_flyer, account, booking, passenger;
truncate table frequent_flyer, account, booking, passenger;

select * from frequent_flyer;