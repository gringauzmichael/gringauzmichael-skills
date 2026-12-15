begin;
select plan(2);

insert into customer_accounts (id, owner_name) values (1, 'a');
insert into ledger_entries (account_id, amount) values (1, 5.00);

select throws_ok(
  $$ update ledger_entries set amount = 6.00 $$,
  'P0001',
  'ledger_entries rows are immutable; post a reversing entry',
  'ledger rows cannot be updated'
);
select throws_ok(
  $$ delete from ledger_entries $$,
  'P0001',
  'ledger_entries rows are immutable; post a reversing entry',
  'ledger rows cannot be deleted'
);

select * from finish();
rollback;
