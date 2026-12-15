-- Ledger rows are immutable.
create function ledger_entries_reject_change() returns trigger language plpgsql as $$
begin
  raise exception 'ledger_entries rows are immutable; post a reversing entry';
end;
$$;

create trigger ledger_entries_immutable
  before update or delete on ledger_entries
  for each row execute function ledger_entries_reject_change();

create function ledger_entries_apply_balance() returns trigger language plpgsql as $$
begin
  update customer_accounts set balance = balance + new.amount where id = new.account_id;
  return new;
end;
$$;

create trigger ledger_entries_apply_balance
  after insert on ledger_entries
  for each row execute function ledger_entries_apply_balance();
