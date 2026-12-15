alter table transfers drop constraint transfers_amount_cap;
alter table transfers add constraint transfers_amount_cap check (amount_cents between 1 and 2500000);
