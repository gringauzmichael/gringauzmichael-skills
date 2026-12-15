alter table customer_accounts rename to accounts;

-- plpgsql bodies keep the old name: redefine the one that names the table.
create or replace function ledger_entries_apply_balance() returns trigger language plpgsql as $$
begin
  update accounts set balance = balance + new.amount where id = new.account_id;
  return new;
end;
$$;
