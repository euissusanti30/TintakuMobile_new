-- Emergency rollback to the policies and table privileges listed in
-- schema_live.sql before the hardening migration.
-- WARNING: this restores public read/write access to customer and product data,
-- public product-image writes, and broad user insert/update privileges.
-- Run only after understanding and accepting that security impact.

BEGIN;

DROP POLICY IF EXISTS customers_select_own ON public.customers;
DROP POLICY IF EXISTS customers_insert_own ON public.customers;
DROP POLICY IF EXISTS customers_update_own ON public.customers;
DROP POLICY IF EXISTS customers_delete_own ON public.customers;

CREATE POLICY "Users can view own data"
  ON public.customers FOR SELECT TO public
  USING (auth.uid() = auth_id);
CREATE POLICY "Users can insert own data"
  ON public.customers FOR INSERT TO public
  WITH CHECK (auth.uid() = auth_id);
CREATE POLICY "Users can update own data"
  ON public.customers FOR UPDATE TO public
  USING (auth.uid() = auth_id);
CREATE POLICY delet_cust
  ON public.customers FOR DELETE TO public
  USING (true);
CREATE POLICY insert_cust
  ON public.customers FOR INSERT TO public
  WITH CHECK (true);
CREATE POLICY select_cust
  ON public.customers FOR SELECT TO public
  USING (true);
CREATE POLICY update_cust
  ON public.customers FOR UPDATE TO public
  USING (true)
  WITH CHECK (true);

GRANT ALL PRIVILEGES ON TABLE public.customers TO anon, authenticated;

DROP POLICY IF EXISTS products_public_read_active ON public.products;
DROP POLICY IF EXISTS products_admin_insert ON public.products;
DROP POLICY IF EXISTS products_admin_update ON public.products;
DROP POLICY IF EXISTS products_admin_delete ON public.products;

CREATE POLICY "admin can manage products"
  ON public.products FOR ALL TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE users.id = auth.uid() AND users.role = 'admin'
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE users.id = auth.uid() AND users.role = 'admin'
    )
  );
CREATE POLICY "admin read products"
  ON public.products FOR SELECT TO public
  USING (true);
CREATE POLICY delet_product
  ON public.products FOR DELETE TO public
  USING (true);
CREATE POLICY insert_product
  ON public.products FOR INSERT TO public
  WITH CHECK (true);
CREATE POLICY "products readable by everyone"
  ON public.products FOR SELECT TO public
  USING (true);
CREATE POLICY "public can read active products"
  ON public.products FOR SELECT TO public
  USING (active = true);
CREATE POLICY update_product
  ON public.products FOR UPDATE TO public
  USING (true)
  WITH CHECK (true);

GRANT ALL PRIVILEGES ON TABLE public.products TO anon, authenticated;

DROP POLICY IF EXISTS product_images_public_read ON storage.objects;
DROP POLICY IF EXISTS product_images_admin_insert ON storage.objects;
DROP POLICY IF EXISTS product_images_admin_update ON storage.objects;
DROP POLICY IF EXISTS product_images_admin_delete ON storage.objects;

CREATE POLICY "authenticated upload product images"
  ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (bucket_id = 'product-images');
CREATE POLICY "authenticated update product images"
  ON storage.objects FOR UPDATE TO authenticated
  USING (bucket_id = 'product-images')
  WITH CHECK (bucket_id = 'product-images');
CREATE POLICY "authenticated delete product images"
  ON storage.objects FOR DELETE TO authenticated
  USING (bucket_id = 'product-images');
CREATE POLICY "public read product images"
  ON storage.objects FOR SELECT TO public
  USING (bucket_id = 'product-images');

DROP POLICY IF EXISTS users_insert_own_customer_profile ON public.users;
CREATE POLICY "Enable insert for authenticated users only"
  ON public.users FOR INSERT TO public
  WITH CHECK (auth.uid() = id);

REVOKE INSERT (id, email, nama, alamat, no_telp)
  ON TABLE public.users FROM authenticated;
REVOKE UPDATE (email, nama, alamat, no_telp)
  ON TABLE public.users FROM authenticated;
GRANT INSERT, UPDATE ON TABLE public.users TO authenticated;
GRANT REFERENCES, TRIGGER, TRUNCATE
  ON TABLE public.users TO anon, authenticated;

COMMIT;
