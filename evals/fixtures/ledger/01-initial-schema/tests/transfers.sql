begin;
select plan(3);

select has_function('post_transfer', array['bigint', 'bigint', 'bigint']);

insert into customer_accounts (id, owner_name) values (1, 'a'), (2, 'b');

select lives_ok(
  $$ select post_transfer(1, 2, 1000000) $$,
  'a transfer at the cap is accepted'
);
select throws_ok(
  $$ select post_transfer(1, 2, 1000001) $$,
  '23514',
  null,
  'a transfer above the cap is rejected'
);

select * from finish();
rollback;
