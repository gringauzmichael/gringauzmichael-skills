create table customer_accounts (
  id         bigserial primary key,
  owner_name text not null,
  currency   char(3) not null default 'EUR',
  balance    numeric(12,2) not null default 0
);

create table ledger_entries (
  id         bigserial primary key,
  account_id bigint not null references customer_accounts (id),
  amount     numeric(12,2) not null,
  created_at timestamptz not null default now()
);
