-- Draft only. Adds per-user address storage without changing existing rows.
-- Apply only after review and approval; test on staging first.

BEGIN;

DO $$
BEGIN
  IF to_regclass('public.users') IS NULL THEN
    RAISE EXCEPTION 'Expected public.users table is missing';
  END IF;

  IF to_regclass('public.customer_addresses') IS NOT NULL THEN
    RAISE EXCEPTION
      'public.customer_addresses already exists; inspect it before applying this migration';
  END IF;
END;
$$;

CREATE TABLE public.customer_addresses (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  recipient_name text NOT NULL,
  phone text NOT NULL,
  detail text NOT NULL,
  village text,
  district text,
  regency text,
  city text,
  is_default boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX customer_addresses_user_id_idx
  ON public.customer_addresses (user_id);

CREATE UNIQUE INDEX customer_addresses_one_default_per_user
  ON public.customer_addresses (user_id)
  WHERE is_default IS TRUE;

ALTER TABLE public.customer_addresses ENABLE ROW LEVEL SECURITY;

CREATE POLICY customer_addresses_select_own
  ON public.customer_addresses FOR SELECT TO authenticated
  USING ((SELECT auth.uid()) = user_id);

CREATE POLICY customer_addresses_insert_own
  ON public.customer_addresses FOR INSERT TO authenticated
  WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY customer_addresses_update_own
  ON public.customer_addresses FOR UPDATE TO authenticated
  USING ((SELECT auth.uid()) = user_id)
  WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY customer_addresses_delete_own
  ON public.customer_addresses FOR DELETE TO authenticated
  USING ((SELECT auth.uid()) = user_id);

REVOKE ALL PRIVILEGES ON TABLE public.customer_addresses
  FROM PUBLIC, anon, authenticated;
GRANT SELECT, DELETE ON TABLE public.customer_addresses TO authenticated;
GRANT INSERT (
  user_id, recipient_name, phone, detail, village, district, regency, city
)
  ON TABLE public.customer_addresses TO authenticated;
GRANT UPDATE (
  recipient_name, phone, detail, village, district, regency, city, is_default
)
  ON TABLE public.customer_addresses TO authenticated;

CREATE FUNCTION public.set_default_customer_address(p_address_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
BEGIN
  IF (SELECT auth.uid()) IS NULL THEN
    RAISE EXCEPTION 'Authentication is required to select an address';
  END IF;

  UPDATE public.customer_addresses
  SET is_default = false
  WHERE user_id = (SELECT auth.uid())
    AND is_default IS TRUE;

  UPDATE public.customer_addresses
  SET is_default = true
  WHERE id = p_address_id
    AND user_id = (SELECT auth.uid());

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Address not found or not owned by current user';
  END IF;
END;
$$;

CREATE FUNCTION public.delete_customer_address(p_address_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
DECLARE
  v_was_default boolean;
  v_next_address_id uuid;
BEGIN
  IF (SELECT auth.uid()) IS NULL THEN
    RAISE EXCEPTION 'Authentication is required to delete an address';
  END IF;

  DELETE FROM public.customer_addresses
  WHERE id = p_address_id
    AND user_id = (SELECT auth.uid())
  RETURNING is_default INTO v_was_default;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Address not found or not owned by current user';
  END IF;

  IF v_was_default THEN
    SELECT id INTO v_next_address_id
    FROM public.customer_addresses
    WHERE user_id = (SELECT auth.uid())
    ORDER BY created_at, id
    LIMIT 1;

    IF v_next_address_id IS NOT NULL THEN
      UPDATE public.customer_addresses
      SET is_default = true
      WHERE id = v_next_address_id
        AND user_id = (SELECT auth.uid());
    END IF;
  END IF;
END;
$$;

REVOKE ALL ON FUNCTION public.set_default_customer_address(uuid)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.set_default_customer_address(uuid)
  TO authenticated;
REVOKE ALL ON FUNCTION public.delete_customer_address(uuid)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.delete_customer_address(uuid)
  TO authenticated;

COMMIT;
