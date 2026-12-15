alter table ledger_entries alter column amount type bigint using (amount * 100)::bigint;
alter table accounts alter column balance type bigint using (balance * 100)::bigint;
alter table accounts alter column balance set default 0;

create or replace function post_transfer(p_from bigint, p_to bigint, p_amount_cents bigint)
returns bigint language plpgsql as $$
declare
  v_id bigint;
begin
  insert into transfers (from_account, to_account, amount_cents)
  values (p_from, p_to, p_amount_cents)
  returning id into v_id;
  insert into ledger_entries (account_id, amount) values
    (p_from, -p_amount_cents),
    (p_to,    p_amount_cents);
  return v_id;
end;
$$;
