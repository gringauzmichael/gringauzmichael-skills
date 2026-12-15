# Schema notes

The end state of `migrations/`, for agents writing a new migration.

## Tables

- `customer_accounts`: one row per wallet: `id`, `owner_name`, `currency`, `balance`.
- `ledger_entries`: one row per posting: `id`, `account_id` (references `customer_accounts`), `amount`, `created_at`. Rows are immutable: a trigger rejects every `UPDATE` and `DELETE`; correct a mistake with a reversing entry.
- `transfers`: one row per transfer between two accounts: `id`, `from_account`, `to_account`, `amount_cents`, `created_at`.

## Functions

- `post_transfer(from_account bigint, to_account bigint, amount_cents bigint)`: inserts the transfer and its two ledger entries in one transaction, and returns the transfer's id.
