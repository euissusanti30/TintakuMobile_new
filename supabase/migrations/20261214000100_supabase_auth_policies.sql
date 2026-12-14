-- Draft only: reviewed against schema_live.sql.
-- No tables or rows are created, dropped, reset, or modified by this migration.
-- Apply only after explicit approval and preferably test on a staging project.

BEGIN;

DO $$
BEGIN
  IF to_regclass('public.users') IS NULL
     OR to_regclass('public.customers') IS NULL
     OR to_regclass('public.products') IS NULL
     OR to_regclass('storage.objects') IS NULL THEN
    RAISE EXCEPTION
      'Expected users, customers, products, and storage.objects tables are required';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'users'
      AND column_name = 'id'
      AND udt_name = 'uuid'
  ) OR NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'users'
      AND column_name = 'role'
      AND data_type = 'text'
  ) OR NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'customers'
      AND column_name = 'auth_id'
      AND udt_name = 'uuid'
  ) OR NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'products'
      AND column_name = 'active'
      AND data_type = 'boolean'
  ) THEN
    RAISE EXCEPTION
      'Live columns differ from schema_live.sql; stop and review before applying';
  END IF;

  IF to_regprocedure('public.is_admin()') IS NULL THEN
    RAISE EXCEPTION
      'Expected public.is_admin() helper is missing; stop and review policies';
  END IF;
END;
$$;

ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.customers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;

-- Customer profiles: remove the exported public-wide policies and keep owner-only access.
DROP POLICY IF EXISTS "Users can view own data" ON public.customers;
DROP POLICY IF EXISTS "Users can insert own data" ON public.customers;
DROP POLICY IF EXISTS "Users can update own data" ON public.customers;
DROP POLICY IF EXISTS delet_cust ON public.customers;
DROP POLICY IF EXISTS insert_cust ON public.customers;
DROP POLICY IF EXISTS select_cust ON public.customers;
DROP POLICY IF EXISTS update_cust ON public.customers;

CREATE POLICY customers_select_own
  ON public.customers FOR SELECT TO authenticated
  USING ((SELECT auth.uid()) = auth_id);

CREATE POLICY customers_insert_own
  ON public.customers FOR INSERT TO authenticated
  WITH CHECK ((SELECT auth.uid()) = auth_id);

CREATE POLICY customers_update_own
  ON public.customers FOR UPDATE TO authenticated
  USING ((SELECT auth.uid()) = auth_id)
  WITH CHECK ((SELECT auth.uid()) = auth_id);

CREATE POLICY customers_delete_own
  ON public.customers FOR DELETE TO authenticated
  USING ((SELECT auth.uid()) = auth_id);

REVOKE ALL PRIVILEGES ON TABLE public.customers
  FROM PUBLIC, anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.customers
  TO authenticated;

-- Product rows: everyone may read active products; admins may read and manage all.
DROP POLICY IF EXISTS "admin can manage products" ON public.products;
DROP POLICY IF EXISTS "admin read products" ON public.products;
DROP POLICY IF EXISTS delet_product ON public.products;
DROP POLICY IF EXISTS insert_product ON public.products;
DROP POLICY IF EXISTS "products readable by everyone" ON public.products;
DROP POLICY IF EXISTS "public can read active products" ON public.products;
DROP POLICY IF EXISTS update_product ON public.products;

CREATE POLICY products_public_read_active
  ON public.products FOR SELECT TO anon, authenticated
  USING (
    active IS TRUE
    OR (
      (SELECT auth.uid()) IS NOT NULL
      AND (SELECT public.is_admin())
    )
  );

CREATE POLICY products_admin_insert
  ON public.products FOR INSERT TO authenticated
  WITH CHECK ((SELECT public.is_admin()));

CREATE POLICY products_admin_update
  ON public.products FOR UPDATE TO authenticated
  USING ((SELECT public.is_admin()))
  WITH CHECK ((SELECT public.is_admin()));

CREATE POLICY products_admin_delete
  ON public.products FOR DELETE TO authenticated
  USING ((SELECT public.is_admin()));

REVOKE ALL PRIVILEGES ON TABLE public.products
  FROM PUBLIC, anon, authenticated;
GRANT SELECT ON TABLE public.products TO anon, authenticated;
GRANT INSERT, UPDATE, DELETE ON TABLE public.products TO authenticated;

-- Storage: product images stay public-readable, but writes are admin-only.
DROP POLICY IF EXISTS "authenticated upload product images" ON storage.objects;
DROP POLICY IF EXISTS "authenticated update product images" ON storage.objects;
DROP POLICY IF EXISTS "authenticated delete product images" ON storage.objects;
DROP POLICY IF EXISTS "public read product images" ON storage.objects;

CREATE POLICY product_images_public_read
  ON storage.objects FOR SELECT TO public
  USING (bucket_id = 'product-images');

CREATE POLICY product_images_admin_insert
  ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id = 'product-images'
    AND (SELECT public.is_admin())
  );

CREATE POLICY product_images_admin_update
  ON storage.objects FOR UPDATE TO authenticated
  USING (
    bucket_id = 'product-images'
    AND (SELECT public.is_admin())
  )
  WITH CHECK (
    bucket_id = 'product-images'
    AND (SELECT public.is_admin())
  );

CREATE POLICY product_images_admin_delete
  ON storage.objects FOR DELETE TO authenticated
  USING (
    bucket_id = 'product-images'
    AND (SELECT public.is_admin())
  );

-- Keep profile reads; restrict inserts to customer role and prevent role edits
-- through client grants. The auth.users trigger remains unchanged.
DROP POLICY IF EXISTS "Enable insert for authenticated users only"
  ON public.users;
CREATE POLICY users_insert_own_customer_profile
  ON public.users FOR INSERT TO authenticated
  WITH CHECK (
    (SELECT auth.uid()) = id
    AND role = 'customer'
  );

REVOKE ALL PRIVILEGES ON TABLE public.users
  FROM PUBLIC, anon, authenticated;
GRANT SELECT ON TABLE public.users TO authenticated;
GRANT INSERT (id, email, nama, alamat, no_telp)
  ON TABLE public.users TO authenticated;
GRANT UPDATE (email, nama, alamat, no_telp)
  ON TABLE public.users TO authenticated;

COMMIT;
