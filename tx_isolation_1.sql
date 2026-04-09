create table tx_isol_test(id bigserial, val varchar);

-- Phantom read
insert into tx_isol_test(val) values ('one');

update tx_isol_test set val = 'one-two' where id = 1;
update tx_isol_test set val = 'one-two-three' where id = 1;