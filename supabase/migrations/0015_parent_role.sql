-- On its own: Postgres cannot use a new enum value in the transaction that adds it.
alter type public.app_role add value 'parent';
