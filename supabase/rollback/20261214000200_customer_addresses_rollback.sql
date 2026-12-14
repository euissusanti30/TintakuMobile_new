-- Non-destructive rollback for the customer-address feature.
-- This revokes client access but intentionally keeps the table, function,
-- indexes, and all address rows. No DROP TABLE or data deletion is performed.

BEGIN;

DROP POLICY IF EXISTS customer_addresses_select_own
  ON public.customer_addresses;
DROP POLICY IF EXISTS customer_addresses_insert_own
  ON public.customer_addresses;
DROP POLICY IF EXISTS customer_addresses_update_own
  ON public.customer_addresses;
DROP POLICY IF EXISTS customer_addresses_delete_own
  ON public.customer_addresses;

REVOKE ALL PRIVILEGES ON TABLE public.customer_addresses
  FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.set_default_customer_address(uuid)
  FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.delete_customer_address(uuid)
  FROM PUBLIC, anon, authenticated;

COMMIT;
