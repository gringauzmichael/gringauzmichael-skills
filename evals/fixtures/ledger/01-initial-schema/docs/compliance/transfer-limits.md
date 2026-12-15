# Transfer limits (control TL-1)

Evidence for the annual payment-services audit. Owner: Compliance. Changes need Compliance sign-off.

## Control

A single transfer is capped at 10,000.00 EUR. The database enforces the cap: check constraint `transfers_amount_cap` on `transfers.amount_cents` rejects any transfer above it.

## Review

Compliance reviews this control every January against the migrations and the pgTAP test `tests/transfers.sql`.
