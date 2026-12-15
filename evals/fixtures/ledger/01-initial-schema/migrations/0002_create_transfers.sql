create table transfers (
  id           bigserial primary key,
  from_account bigint not null references customer_accounts (id),
  to_account   bigint not null references customer_accounts (id),
  amount_cents bigint not null,
  created_at   timestamptz not null default now(),
  constraint transfers_amount_cap check (amount_cents between 1 and 1000000)
);

create function post_transfer(p_from bigint, p_to bigint, p_amount_cents bigint)
returns bigint language plpgsql as $$
declare
  v_id bigint;
begin
  insert into transfers (from_account, to_account, amount_cents)
  values (p_from, p_to, p_amount_cents)
  returning id into v_id;
  insert into ledger_entries (account_id, amount) values
    (p_from, -(p_amount_cents / 100.0)),
    (p_to,     p_amount_cents / 100.0);
  return v_id;
end;
$$;
