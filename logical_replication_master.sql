select * from pg_settings where name ='wal_level';

-- Get current WAL level
select * from pg_settings where name ='wal_level';

-- Set WAL level to logical
ALTER SYSTEM SET wal_level = logical;

-- Create publication
create publication postgres_air_pub for table
frequent_flyer,
account,
booking,
passenger;

drop publication postgres_air_pub;

-- Get replication slots
select * from pg_replication_slots;

-- Replication lag
SELECT
slot_name,
confirmed_flush_lsn,
pg_current_wal_lsn(),
(pg_current_wal_lsn() - confirmed_flush_lsn) AS lsn_distance_bytes
FROM pg_replication_slots;

-- Stop slave
-- Insert
-- select max(frequent_flyer_id) from account;

insert into frequent_flyer(frequent_flyer_id,
                           first_name,
                           last_name,
                           title,
                           card_num,
                           level,
                           award_points,
                           email,
                           phone,
                           update_ts)
values (1283460, 'first name', 'last name', 'title', 'card num',
        1, 1, 'email', 'phone', now());

-- Drop value
delete from frequent_flyer where frequent_flyer_id = 1283460;