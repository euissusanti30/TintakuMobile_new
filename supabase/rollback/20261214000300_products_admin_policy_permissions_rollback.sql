-- Roll back only if authenticated did not have EXECUTE on public.is_admin()
-- before applying the matching draft migration.

BEGIN;

DROP POLICY IF EXISTS products_admin_read_all ON public.products;
DROP POLICY IF EXISTS products_public_read_active ON public.products;

CREATE POLICY products_public_read_active
  ON public.products FOR SELECT TO anon, authenticated
  USING (
    active IS TRUE
    OR (
      (SELECT auth.uid()) IS NOT NULL
      AND (SELECT public.is_admin())
    )
  );

REVOKE EXECUTE ON FUNCTION public.is_admin() FROM authenticated;

COMMIT;
