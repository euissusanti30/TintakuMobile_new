-- Draft only. Review and apply manually after confirming the live ACL.
-- Keeps product data unchanged; separates public active reads from admin reads.

BEGIN;

DO $$
BEGIN
  IF to_regclass('public.products') IS NULL
     OR to_regprocedure('public.is_admin()') IS NULL THEN
    RAISE EXCEPTION
      'Expected public.products and public.is_admin() are required';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'products'
      AND column_name = 'active'
      AND data_type = 'boolean'
  ) THEN
    RAISE EXCEPTION
      'Expected public.products.active boolean; stop and review the live schema';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM pg_proc
    WHERE oid = to_regprocedure('public.is_admin()')::oid
      AND prosecdef
  ) THEN
    RAISE EXCEPTION
      'Expected public.is_admin() to remain SECURITY DEFINER';
  END IF;
END;
$$;

DROP POLICY IF EXISTS products_public_read_active ON public.products;
DROP POLICY IF EXISTS products_admin_read_all ON public.products;

CREATE POLICY products_public_read_active
  ON public.products FOR SELECT TO anon, authenticated
  USING (active IS TRUE);

CREATE POLICY products_admin_read_all
  ON public.products FOR SELECT TO authenticated
  USING ((SELECT public.is_admin()));

GRANT EXECUTE ON FUNCTION public.is_admin() TO authenticated;

COMMIT;
